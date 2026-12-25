import 'dart:async';
import 'dart:io';

import 'package:android_package_installer_manager/android_package_installer_manager.dart';
import 'package:app/data/models/models.dart';
import 'package:app/data/repositories/background_apk_downloader.dart';
import 'package:app/data/repositories/build_repository.dart';
import 'package:app/data/repositories/package_install_repository.dart';
import 'package:app/data/repositories/package_manager_repository.dart';

/// Real Android implementation of [PackageInstallRepository] combining
/// persistent background APK downloads via `background_downloader`
/// ([BackgroundApkDownloader]) with native JNI package queries, installation,
/// uninstallation, and launching via `android_package_installer_manager`.
class AndroidPackageInstallRepository implements PackageInstallRepository {
  new({
    required this._buildRepository,
    required this._packageManagerRepository,
    this._packageInstaller = .instance,
    ApkDownloadEngine? downloadEngine,
    this._installTimeout = const Duration(minutes: 3),
  }) : _downloadEngine = downloadEngine ?? BackgroundApkDownloader() {
    _downloadSubscription = _downloadEngine.updates.listen(_onDownloadUpdate);
  }

  final BuildRepository _buildRepository;
  final PackageManagerRepository _packageManagerRepository;
  final AndroidPackageInstaller _packageInstaller;
  final ApkDownloadEngine _downloadEngine;
  final Duration _installTimeout;

  final Map<String, AppInstallStatus> _statuses = {};
  final Map<String, AppInstalled> _lastKnownInstalled = {};
  final Map<String, ({String taskId, String buildId, File file, int? versionCode})>
  _downloadedApks = {};
  final Map<String, ({String taskId, String buildId, int? versionCode})>
  _activeDownloads = {};
  final Map<String, ({String buildId, int versionCode, int generation})>
  _activeInstalls = {};
  final Map<String, int> _downloadGenerations = {};
  final Map<String, int> _installGenerations = {};
  final Set<String> _canceledTaskIds = {};
  final Set<String> _activeInstallOrUninstall = {};

  final StreamController<Map<String, AppInstallStatus>> _controller =
      StreamController<Map<String, AppInstallStatus>>.broadcast();
  late final StreamSubscription<ApkDownloadUpdate> _downloadSubscription;

  Future<void>? _initFuture;
  bool _disposed = false;

  static final RegExp _unsafePathChars = RegExp(r"[^A-Za-z0-9._-]");
  static const _missingInstallPermissionMessage =
      "Нет разрешения на установку неизвестных приложений. "
      "Разрешите установку для ITMO.Market в настройках Android.";

  @override
  Map<String, AppInstallStatus> get currentStatuses =>
      Map.unmodifiable(_statuses);

  @override
  Stream<Map<String, AppInstallStatus>> watchStatuses() => _controller.stream;

  @override
  Future<void> initialize() {
    if (_disposed) return Future.value();
    return _initFuture ??= _doInitialize();
  }

  Future<void> _doInitialize() async {
    final snapshots = await _downloadEngine.initialize();
    if (_disposed || snapshots.isEmpty) return;

    var changed = false;
    for (final snapshot in snapshots) {
      final packageName = snapshot.packageName;
      if (_activeInstallOrUninstall.contains(packageName)) continue;

      switch (snapshot) {
        case ApkDownloadActiveSnapshot(
          :final taskId,
          :final buildId,
          :final progress,
          :final versionCode,
        ):
          _activeDownloads[packageName] = (
            taskId: taskId,
            buildId: buildId,
            versionCode: versionCode,
          );
          _rememberInstalledState(packageName);
          final next = AppDownloading(buildId: buildId, progress: progress);
          if (_statuses[packageName] != next) {
            _statuses[packageName] = next;
            changed = true;
          }
        case ApkDownloadCompletedSnapshot(
          :final taskId,
          :final buildId,
          :final file,
          :final versionCode,
        ):
          _activeDownloads.remove(packageName);
          // If this version (or a newer one) is already installed on the
          // device, discard the stale cached APK and DB record immediately.
          if (_isVersionAlreadyInstalled(packageName, versionCode)) {
            await _deleteFileQuietly(file);
            await _downloadEngine.removeRecord(taskId);
            final idle = _resolveIdleStatus(packageName);
            if (_statuses[packageName] != idle) {
              _statuses[packageName] = idle;
              changed = true;
            }
            continue;
          }
          _rememberInstalledState(packageName);
          _downloadedApks[packageName] = (
            taskId: taskId,
            buildId: buildId,
            file: file,
            versionCode: versionCode,
          );
          final next = AppDownloaded(buildId: buildId, apkUri: file.uri);
          if (_statuses[packageName] != next) {
            _statuses[packageName] = next;
            changed = true;
          }
      }
    }

    if (changed && !_disposed) {
      _controller.add(Map.unmodifiable(_statuses));
    }
  }

  @override
  AppInstallStatus statusOf(String packageName) =>
      _statuses[packageName] ?? const .notInstalled();

  @override
  Future<void> syncInstalledPackages(Iterable<String> packageNames) async {
    if (_disposed || !_packageManagerRepository.isSupported) return;

    var changed = false;
    final seen = <String>{};
    for (final rawName in packageNames) {
      final packageName = rawName.trim();
      if (packageName.isEmpty || !seen.add(packageName)) continue;

      final current = statusOf(packageName);
      final info = _packageManagerRepository.getPackageInfo(packageName);

      // Reconcile an in-flight install if PackageManager already reports the
      // target version installed (e.g. if Android's installer callback was
      // missed when returning from the system install prompt).
      if (current is AppInstalling) {
        final activeInstall = _activeInstalls[packageName];
        final installedCode = info?.effectiveVersionCode;
        if (info != null &&
            activeInstall != null &&
            installedCode != null &&
            installedCode >= activeInstall.versionCode) {
          _nextInstallGeneration(packageName);
          _activeInstalls.remove(packageName);
          _activeInstallOrUninstall.remove(packageName);
          final tracked = _downloadedApks.remove(packageName);
          if (tracked != null) {
            await _deleteFileQuietly(tracked.file);
            await _downloadEngine.removeRecord(tracked.taskId);
          }
          final installed = AppInstalled(
            installedVersionName: info.versionName,
            installedVersionCode: info.effectiveVersionCode,
          );
          _lastKnownInstalled[packageName] = installed;
          if (_statuses[packageName] != installed) {
            _statuses[packageName] = installed;
            changed = true;
          }
        }
        continue;
      }

      // Reconcile an in-flight uninstall if the package is already removed.
      if (current is AppUninstalling) {
        if (info == null) {
          _nextInstallGeneration(packageName);
          _activeInstallOrUninstall.remove(packageName);
          _lastKnownInstalled.remove(packageName);
          final cached = _downloadedApks.remove(packageName);
          if (cached != null) {
            await _deleteFileQuietly(cached.file);
            await _downloadEngine.removeRecord(cached.taskId);
          }
          if (_statuses.remove(packageName) != null) {
            changed = true;
          }
        }
        continue;
      }

      // Reconcile a cached downloaded APK if the file disappeared or the
      // target version is already installed.
      if (current is AppDownloaded) {
        final tracked = _downloadedApks[packageName];
        final installedCode = info?.effectiveVersionCode;
        final targetCode = tracked?.versionCode;
        final alreadyInstalled =
            installedCode != null &&
            targetCode != null &&
            installedCode >= targetCode;
        final missingFile = tracked != null
            ? !tracked.file.existsSync()
            : (current.apkUri.scheme == "file" &&
                  !File.fromUri(current.apkUri).existsSync());
        if (alreadyInstalled || missingFile) {
          _downloadedApks.remove(packageName);
          if (tracked != null) {
            await _deleteFileQuietly(tracked.file);
            await _downloadEngine.removeRecord(tracked.taskId);
          }
          final idle = _resolveIdleStatus(packageName);
          if (idle is AppNotInstalled) {
            if (_statuses.remove(packageName) != null) {
              changed = true;
            }
          } else if (_statuses[packageName] != idle) {
            _statuses[packageName] = idle;
            changed = true;
          }
        }
        continue;
      }

      if (current.isBusy) continue;

      if (info != null) {
        final next = AppInstalled(
          installedVersionName: info.versionName,
          installedVersionCode: info.effectiveVersionCode,
        );
        _lastKnownInstalled[packageName] = next;
        if (_statuses[packageName] != next) {
          _statuses[packageName] = next;
          changed = true;
        }
      } else {
        _lastKnownInstalled.remove(packageName);
        if (current is! AppInstallFailed &&
            _statuses.remove(packageName) != null) {
          changed = true;
        }
      }
    }

    if (changed && !_disposed) {
      _controller.add(Map.unmodifiable(_statuses));
    }
  }

  @override
  Future<void> startDownload({
    required AppInfo app,
    required AppBuild build,
  }) async {
    if (_disposed) return;
    final packageName = app.packageName;
    if (_activeInstallOrUninstall.contains(packageName)) return;

    final taskId = taskIdFor(packageName, build.id);
    final fileName = apkFileNameFor(packageName, build.id);

    // Avoid duplicate enqueues when the exact same build is already downloading.
    final currentActive = _activeDownloads[packageName];
    if (currentActive != null && currentActive.taskId == taskId) {
      return;
    }

    final generation = _nextDownloadGeneration(packageName);
    _canceledTaskIds.remove(taskId);

    await initialize();
    if (_isDownloadStale(packageName, generation)) return;

    _rememberInstalledState(packageName);

    // Cancel any previous download for a different build of the same package.
    final previousActive = _activeDownloads[packageName];
    if (previousActive != null) {
      _activeDownloads.remove(packageName);
      _canceledTaskIds.add(previousActive.taskId);
      await _downloadEngine.cancel(previousActive.taskId);
      if (_isDownloadStale(packageName, generation)) return;
    }

    // Reuse an already-downloaded valid APK file on disk if present.
    final existingFile = await _findExistingApk(
      packageName: packageName,
      build: build,
      fileName: fileName,
    );
    if (_isDownloadStale(packageName, generation)) return;
    if (existingFile != null) {
      _downloadedApks[packageName] = (
        taskId: taskId,
        buildId: build.id,
        file: existingFile,
        versionCode: build.versionCode,
      );
      _setStatus(
        packageName,
        .downloaded(buildId: build.id, apkUri: existingFile.uri),
      );
      return;
    }

    _activeDownloads[packageName] = (
      taskId: taskId,
      buildId: build.id,
      versionCode: build.versionCode,
    );
    _setStatus(packageName, .downloading(buildId: build.id, progress: 0.0));

    final enqueued = await _downloadEngine.enqueue(
      ApkDownloadRequest(
        taskId: taskId,
        packageName: packageName,
        appId: app.id,
        appName: app.name,
        buildId: build.id,
        versionName: build.versionName,
        versionCode: build.versionCode,
        downloadUri: _buildRepository.getDownloadUri(build.id),
        fileName: fileName,
        expectedSizeBytes: build.sizeInBytes,
      ),
    );
    if (_isDownloadStale(packageName, generation)) {
      if (enqueued) {
        _canceledTaskIds.add(taskId);
        await _downloadEngine.cancel(taskId);
      }
      return;
    }

    if (!enqueued) {
      if (_activeDownloads[packageName]?.taskId == taskId) {
        _activeDownloads.remove(packageName);
      }
      _setStatus(
        packageName,
        const .failed(
          message: "Не удалось поставить фоновое скачивание в очередь.",
        ),
      );
    }
  }

  @override
  Future<void> cancelDownload({required String packageName}) async {
    if (_disposed) return;
    _nextDownloadGeneration(packageName);
    final active = _activeDownloads.remove(packageName);
    if (active != null) {
      _canceledTaskIds.add(active.taskId);
      await _downloadEngine.cancel(active.taskId);
    }
    final cached = _downloadedApks.remove(packageName);
    if (cached != null) {
      await _deleteFileQuietly(cached.file);
      await _downloadEngine.removeRecord(cached.taskId);
    }
    if (_disposed || _activeInstallOrUninstall.contains(packageName)) return;

    _setStatus(packageName, _resolveIdleStatus(packageName));
  }

  @override
  Future<void> install({required AppInfo app, required AppBuild build}) async {
    if (_disposed) return;
    final packageName = app.packageName;
    if (_activeInstallOrUninstall.contains(packageName)) return;

    if (!_packageManagerRepository.isSupported) {
      _setStatus(
        packageName,
        const .failed(
          message: "Установка приложений поддерживается только на Android.",
        ),
      );
      return;
    }

    _rememberInstalledState(packageName);

    if (!_packageManagerRepository.canRequestPackageInstalls()) {
      await _downloadEngine.removeRecord(taskIdFor(packageName, build.id));
      if (!_disposed) {
        _setStatus(
          packageName,
          const .failed(message: _missingInstallPermissionMessage),
        );
      }
      return;
    }

    final apkFile = await _resolveApkFileForInstall(packageName, build);
    if (_disposed) return;
    if (apkFile == null) {
      _setStatus(
        packageName,
        .failed(message: "Скачанный APK-файл для ${app.name} не найден."),
      );
      return;
    }

    final installGeneration = _nextInstallGeneration(packageName);
    _activeInstallOrUninstall.add(packageName);
    _activeInstalls[packageName] = (
      buildId: build.id,
      versionCode: build.versionCode,
      generation: installGeneration,
    );
    _setStatus(packageName, .installing(buildId: build.id, progress: null));

    try {
      final status = await _packageInstaller
          .installApk(
            apkFilePath: apkFile.path,
            options: InstallOptions(appPackageName: packageName),
          )
          .timeout(
            _installTimeout,
            onTimeout: () =>
                _isVersionAlreadyInstalled(packageName, build.versionCode)
                ? .success
                : .failureTimeout,
          );
      if (_disposed || _installGenerations[packageName] != installGeneration) {
        return;
      }

      final trackedTaskId =
          _downloadedApks[packageName]?.taskId ??
          taskIdFor(packageName, build.id);

      switch (status) {
        case .success:
          _downloadedApks.remove(packageName);
          await _deleteFileQuietly(apkFile);
          await _downloadEngine.removeRecord(trackedTaskId);
          final installed = _queryInstalledStatus(
            packageName,
            fallbackVersionName: build.versionName,
            fallbackVersionCode: build.versionCode,
          );
          _lastKnownInstalled[packageName] = installed;
          _setStatus(packageName, installed);
        case .failureAborted:
          // Clear the persistent downloader record so relaunching the store
          // never rehydrates a user-aborted install as a stuck state.
          await _downloadEngine.removeRecord(trackedTaskId);
          _setStatus(packageName, _resolveIdleStatus(packageName));
        case .failureInvalid:
          _downloadedApks.remove(packageName);
          await _deleteFileQuietly(apkFile);
          await _downloadEngine.removeRecord(trackedTaskId);
          _setStatus(
            packageName,
            .failed(message: _describeInstallFailure(status)),
          );
        case .failure ||
            .failureBlocked ||
            .failureConflict ||
            .failureStorage ||
            .failureIncompatible ||
            .failureTimeout ||
            .unknown:
          // Clear persistent downloader record so failed installs don't leave
          // stale `AppDownloaded` records across app restarts.
          await _downloadEngine.removeRecord(trackedTaskId);
          _setStatus(
            packageName,
            .failed(message: _describeInstallFailure(status)),
          );
      }
    } on AndroidPackageException catch (error) {
      if (!_disposed && _installGenerations[packageName] == installGeneration) {
        await _downloadEngine.removeRecord(taskIdFor(packageName, build.id));
        _setStatus(packageName, .failed(message: error.message));
      }
    } on Object catch (error) {
      if (!_disposed && _installGenerations[packageName] == installGeneration) {
        await _downloadEngine.removeRecord(taskIdFor(packageName, build.id));
        _setStatus(packageName, .failed(message: "Ошибка установки: $error"));
      }
    } finally {
      if (_installGenerations[packageName] == installGeneration) {
        _activeInstalls.remove(packageName);
        _activeInstallOrUninstall.remove(packageName);
      }
    }
  }

  @override
  Future<void> uninstall({required String packageName}) async {
    if (_disposed) return;
    if (_activeInstallOrUninstall.contains(packageName)) return;

    if (!_packageManagerRepository.isSupported) {
      _setStatus(
        packageName,
        const .failed(
          message: "Удаление приложений поддерживается только на Android.",
        ),
      );
      return;
    }

    _rememberInstalledState(packageName);
    _nextDownloadGeneration(packageName);
    final active = _activeDownloads.remove(packageName);
    if (active != null) {
      _canceledTaskIds.add(active.taskId);
      await _downloadEngine.cancel(active.taskId);
    }
    if (_disposed) return;

    final uninstallGeneration = _nextInstallGeneration(packageName);
    _activeInstallOrUninstall.add(packageName);
    _setStatus(packageName, const .uninstalling());

    try {
      final status = await _packageInstaller
          .uninstallPackage(packageName: packageName)
          .timeout(
            _installTimeout,
            onTimeout: () =>
                _packageManagerRepository.getPackageInfo(packageName) == null
                ? .success
                : .failureTimeout,
          );
      if (_disposed ||
          _installGenerations[packageName] != uninstallGeneration) {
        return;
      }

      switch (status) {
        case .success:
          _lastKnownInstalled.remove(packageName);
          final cached = _downloadedApks.remove(packageName);
          if (cached != null) {
            await _deleteFileQuietly(cached.file);
            await _downloadEngine.removeRecord(cached.taskId);
          }
          _setStatus(packageName, const .notInstalled());
        case .failureAborted:
          _setStatus(packageName, _resolveIdleStatus(packageName));
        case .failure ||
            .failureBlocked ||
            .failureInvalid ||
            .failureConflict ||
            .failureStorage ||
            .failureIncompatible ||
            .failureTimeout ||
            .unknown:
          final stillInstalled = _packageManagerRepository.getPackageInfo(
            packageName,
          );
          if (stillInstalled == null) {
            _lastKnownInstalled.remove(packageName);
            _setStatus(packageName, const .notInstalled());
          } else {
            _setStatus(
              packageName,
              .failed(message: _describeUninstallFailure(status)),
            );
          }
      }
    } on AndroidPackageException catch (error) {
      if (!_disposed &&
          _installGenerations[packageName] == uninstallGeneration) {
        _setStatus(packageName, .failed(message: error.message));
      }
    } on Object catch (error) {
      if (!_disposed &&
          _installGenerations[packageName] == uninstallGeneration) {
        _setStatus(packageName, .failed(message: "Ошибка удаления: $error"));
      }
    } finally {
      if (_installGenerations[packageName] == uninstallGeneration) {
        _activeInstallOrUninstall.remove(packageName);
      }
    }
  }

  @override
  Future<bool> openApp({required String packageName}) async {
    if (_disposed || !_packageManagerRepository.isSupported) return false;
    return _packageManagerRepository.openApp(packageName);
  }

  @override
  Future<bool> hasNotificationPermission() =>
      _downloadEngine.hasNotificationPermission();

  @override
  Future<bool> requestNotificationPermission() =>
      _downloadEngine.requestNotificationPermission();

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _downloadSubscription.cancel();
    await _downloadEngine.dispose();
    await _controller.close();
  }

  void _onDownloadUpdate(ApkDownloadUpdate update) {
    if (_disposed) return;
    final packageName = update.packageName;
    if (_activeInstallOrUninstall.contains(packageName)) return;

    // Ignore late updates for downloads that were already canceled.
    if (_canceledTaskIds.contains(update.taskId)) {
      switch (update) {
        case ApkDownloadCompleted(:final taskId, :final file):
          unawaited(_deleteFileQuietly(file));
          unawaited(_downloadEngine.removeRecord(taskId));
          _canceledTaskIds.remove(taskId);
        case ApkDownloadCanceled(:final taskId) ||
            ApkDownloadFailed(:final taskId):
          _canceledTaskIds.remove(taskId);
        case ApkDownloadProgress():
          break;
      }
      return;
    }

    // Ignore stale updates from a superseded download task for the same package.
    final active = _activeDownloads[packageName];
    if (active != null && active.taskId != update.taskId) {
      return;
    }

    switch (update) {
      case ApkDownloadProgress(:final taskId, :final buildId, :final progress):
        _activeDownloads[packageName] = (
          taskId: taskId,
          buildId: buildId,
          versionCode: active?.versionCode,
        );
        final current = _statuses[packageName];
        final effectiveProgress =
            progress ??
            (current is AppDownloading && current.buildId == buildId
                ? current.progress
                : null);
        _setStatus(
          packageName,
          .downloading(buildId: buildId, progress: effectiveProgress),
        );
      case ApkDownloadCompleted(
        :final taskId,
        :final buildId,
        :final file,
        :final versionCode,
      ):
        final completedActive = _activeDownloads.remove(packageName);
        final previousCached = _downloadedApks[packageName];
        if (previousCached != null && previousCached.file.path != file.path) {
          unawaited(_deleteFileQuietly(previousCached.file));
          unawaited(_downloadEngine.removeRecord(previousCached.taskId));
        }
        _downloadedApks[packageName] = (
          taskId: taskId,
          buildId: buildId,
          file: file,
          versionCode: versionCode ?? completedActive?.versionCode,
        );
        _setStatus(packageName, .downloaded(buildId: buildId, apkUri: file.uri));
      case ApkDownloadCanceled():
        _activeDownloads.remove(packageName);
        _setStatus(packageName, _resolveIdleStatus(packageName));
      case ApkDownloadFailed(:final message):
        _activeDownloads.remove(packageName);
        _setStatus(packageName, .failed(message: message));
    }
  }

  Future<File?> _findExistingApk({
    required String packageName,
    required AppBuild build,
    required String fileName,
  }) async {
    final tracked = _downloadedApks[packageName];
    if (tracked != null &&
        tracked.buildId == build.id &&
        _isValidApkFile(tracked.file, expectedSizeBytes: build.sizeInBytes)) {
      return tracked.file;
    }

    final resolved = await _downloadEngine.resolveApkFile(fileName);
    if (resolved != null &&
        _isValidApkFile(resolved, expectedSizeBytes: build.sizeInBytes)) {
      return resolved;
    }
    return null;
  }

  Future<File?> _resolveApkFileForInstall(
    String packageName,
    AppBuild build,
  ) async {
    final tracked = _downloadedApks[packageName];
    if (tracked != null &&
        tracked.buildId == build.id &&
        tracked.file.existsSync()) {
      return tracked.file;
    }

    if (statusOf(packageName) case AppDownloaded(:final apkUri)) {
      if (apkUri.scheme == "file") {
        final file = File.fromUri(apkUri);
        if (file.existsSync()) return file;
      }
    }

    final resolved = await _downloadEngine.resolveApkFile(
      apkFileNameFor(packageName, build.id),
    );
    if (resolved != null && resolved.existsSync()) {
      return resolved;
    }
    return null;
  }

  /// Deterministic task identifier for `(packageName, buildId)`.
  static String taskIdFor(String packageName, String buildId) {
    final safePackage = packageName.replaceAll(_unsafePathChars, "_");
    final safeBuild = buildId.replaceAll(_unsafePathChars, "_");
    return "apk_${safePackage}_$safeBuild";
  }

  /// Deterministic sanitized APK file name for `(packageName, buildId)`.
  static String apkFileNameFor(String packageName, String buildId) {
    final safePackage = packageName.replaceAll(_unsafePathChars, "_");
    final safeBuild = buildId.replaceAll(_unsafePathChars, "_");
    return "${safePackage}_$safeBuild.apk";
  }

  static bool _isValidApkFile(File file, {required int expectedSizeBytes}) {
    try {
      if (!file.existsSync()) return false;
      final length = file.lengthSync();
      if (length <= 0) return false;
      if (expectedSizeBytes > 0 && length != expectedSizeBytes) return false;
      return true;
    } on FileSystemException {
      return false;
    }
  }

  void _rememberInstalledState(String packageName) {
    if (_statuses[packageName] case final AppInstalled installed) {
      _lastKnownInstalled[packageName] = installed;
      return;
    }
    if (_packageManagerRepository.isSupported) {
      final info = _packageManagerRepository.getPackageInfo(packageName);
      if (info != null) {
        _lastKnownInstalled[packageName] = AppInstalled(
          installedVersionName: info.versionName,
          installedVersionCode: info.effectiveVersionCode,
        );
      }
    }
  }

  AppInstalled _queryInstalledStatus(
    String packageName, {
    required String fallbackVersionName,
    required int fallbackVersionCode,
  }) {
    final info = _packageManagerRepository.getPackageInfo(packageName);
    return AppInstalled(
      installedVersionName: info?.versionName ?? fallbackVersionName,
      installedVersionCode: info?.effectiveVersionCode ?? fallbackVersionCode,
    );
  }

  AppInstallStatus _resolveIdleStatus(String packageName) {
    if (_packageManagerRepository.isSupported) {
      final info = _packageManagerRepository.getPackageInfo(packageName);
      if (info != null) {
        final installed = AppInstalled(
          installedVersionName: info.versionName,
          installedVersionCode: info.effectiveVersionCode,
        );
        _lastKnownInstalled[packageName] = installed;
        return installed;
      }
      _lastKnownInstalled.remove(packageName);
      return const .notInstalled();
    }
    return _lastKnownInstalled[packageName] ?? const .notInstalled();
  }

  String _describeInstallFailure(
    PackageInstallerStatus status,
  ) => switch (status) {
    .failureBlocked =>
      !_packageManagerRepository.canRequestPackageInstalls()
          ? _missingInstallPermissionMessage
          : "Установка заблокирована политикой устройства.",
    .failureConflict => "Конфликт пакета с уже установленным приложением.",
    .failureInvalid => "Скачанный APK-файл повреждён или некорректен.",
    .failureStorage => "Недостаточно места в памяти для установки приложения.",
    .failureIncompatible => "Эта сборка APK несовместима с вашим устройством.",
    .failureTimeout => "Превышено время ожидания установки. Попробуйте снова.",
    .failure ||
    .unknown ||
    .success ||
    .failureAborted => "Ошибка установки (${status.name}).",
  };

  static String _describeUninstallFailure(PackageInstallerStatus status) =>
      switch (status) {
        .failureBlocked => "Удаление заблокировано политикой устройства.",
        .failureConflict => "Конфликт удаления с другим пакетом.",
        .failureInvalid => "Пакет для удаления не найден.",
        .failureTimeout =>
          "Превышено время ожидания удаления. Попробуйте снова.",
        _ => "Ошибка удаления (${status.name}).",
      };

  static Future<void> _deleteFileQuietly(File file) async {
    try {
      if (file.existsSync()) {
        await file.delete();
      }
    } on FileSystemException {
      // Ignore cleanup failures for temporary files.
    }
  }

  int _nextDownloadGeneration(String packageName) {
    final next = (_downloadGenerations[packageName] ?? 0) + 1;
    _downloadGenerations[packageName] = next;
    return next;
  }

  int _nextInstallGeneration(String packageName) {
    final next = (_installGenerations[packageName] ?? 0) + 1;
    _installGenerations[packageName] = next;
    return next;
  }

  bool _isVersionAlreadyInstalled(String packageName, int? versionCode) {
    if (!_packageManagerRepository.isSupported || versionCode == null) {
      return false;
    }
    final installedCode = _packageManagerRepository
        .getPackageInfo(packageName)
        ?.effectiveVersionCode;
    return installedCode != null && installedCode >= versionCode;
  }

  bool _isDownloadStale(String packageName, int generation) =>
      _disposed ||
      _activeInstallOrUninstall.contains(packageName) ||
      _downloadGenerations[packageName] != generation;

  void _setStatus(String packageName, AppInstallStatus status) {
    if (_disposed) return;
    final previous = _statuses[packageName];
    if (status is AppNotInstalled) {
      if (_statuses.remove(packageName) == null) return;
    } else {
      if (previous == status) return;
      _statuses[packageName] = status;
    }
    _controller.add(Map.unmodifiable(_statuses));
  }
}
