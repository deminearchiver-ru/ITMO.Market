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
  }) : _downloadEngine = downloadEngine ?? BackgroundApkDownloader() {
    _downloadSubscription = _downloadEngine.updates.listen(_onDownloadUpdate);
  }

  final BuildRepository _buildRepository;
  final PackageManagerRepository _packageManagerRepository;
  final AndroidPackageInstaller _packageInstaller;
  final ApkDownloadEngine _downloadEngine;

  final Map<String, AppInstallStatus> _statuses = {};
  final Map<String, AppInstalled> _lastKnownInstalled = {};
  final Map<String, ({String taskId, String buildId, File file})>
  _downloadedApks = {};
  final Map<String, ({String taskId, String buildId})> _activeDownloads = {};
  final Map<String, int> _downloadGenerations = {};
  final Set<String> _canceledTaskIds = {};
  final Set<String> _activeInstallOrUninstall = {};

  final StreamController<Map<String, AppInstallStatus>> _controller =
      StreamController<Map<String, AppInstallStatus>>.broadcast();
  late final StreamSubscription<ApkDownloadUpdate> _downloadSubscription;

  Future<void>? _initFuture;
  bool _disposed = false;

  static final RegExp _unsafePathChars = RegExp(r"[^A-Za-z0-9._-]");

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
        case ApkDownloadActiveSnapshot(:final taskId, :final buildId, :final progress):
          _activeDownloads[packageName] = (taskId: taskId, buildId: buildId);
          _rememberInstalledState(packageName);
          final next = AppDownloading(buildId: buildId, progress: progress);
          if (_statuses[packageName] != next) {
            _statuses[packageName] = next;
            changed = true;
          }
        case ApkDownloadCompletedSnapshot(:final taskId, :final buildId, :final file):
          _activeDownloads.remove(packageName);
          _downloadedApks[packageName] = (
            taskId: taskId,
            buildId: buildId,
            file: file,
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
      if (current.isBusy || current is AppDownloaded) continue;

      final info = _packageManagerRepository.getPackageInfo(packageName);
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
      );
      _setStatus(
        packageName,
        .downloaded(buildId: build.id, apkUri: existingFile.uri),
      );
      return;
    }

    _activeDownloads[packageName] = (taskId: taskId, buildId: build.id);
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

    final apkFile = await _resolveApkFileForInstall(packageName, build);
    if (_disposed) return;
    if (apkFile == null) {
      _setStatus(
        packageName,
        .failed(message: "Скачанный APK-файл для ${app.name} не найден."),
      );
      return;
    }

    _activeInstallOrUninstall.add(packageName);
    _setStatus(packageName, .installing(buildId: build.id, progress: null));

    try {
      final status = await _packageInstaller.installApk(
        apkFilePath: apkFile.path,
        options: InstallOptions(appPackageName: packageName),
      );
      if (_disposed) return;

      switch (status) {
        case .success:
          final tracked = _downloadedApks.remove(packageName);
          await _deleteFileQuietly(apkFile);
          await _downloadEngine.removeRecord(
            tracked?.taskId ?? taskIdFor(packageName, build.id),
          );
          final installed = _queryInstalledStatus(
            packageName,
            fallbackVersionName: build.versionName,
            fallbackVersionCode: build.versionCode,
          );
          _lastKnownInstalled[packageName] = installed;
          _setStatus(packageName, installed);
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
          _setStatus(
            packageName,
            .failed(message: _describeInstallFailure(status)),
          );
      }
    } on AndroidPackageException catch (error) {
      if (!_disposed) {
        _setStatus(packageName, .failed(message: error.message));
      }
    } on Object catch (error) {
      if (!_disposed) {
        _setStatus(packageName, .failed(message: "Ошибка установки: $error"));
      }
    } finally {
      _activeInstallOrUninstall.remove(packageName);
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

    _activeInstallOrUninstall.add(packageName);
    _setStatus(packageName, const .uninstalling());

    try {
      final status = await _packageInstaller.uninstallPackage(
        packageName: packageName,
      );
      if (_disposed) return;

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
      if (!_disposed) {
        _setStatus(packageName, .failed(message: error.message));
      }
    } on Object catch (error) {
      if (!_disposed) {
        _setStatus(packageName, .failed(message: "Ошибка удаления: $error"));
      }
    } finally {
      _activeInstallOrUninstall.remove(packageName);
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
        _activeDownloads[packageName] = (taskId: taskId, buildId: buildId);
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
      case ApkDownloadCompleted(:final taskId, :final buildId, :final file):
        _activeDownloads.remove(packageName);
        final previousCached = _downloadedApks[packageName];
        if (previousCached != null && previousCached.file.path != file.path) {
          unawaited(_deleteFileQuietly(previousCached.file));
          unawaited(_downloadEngine.removeRecord(previousCached.taskId));
        }
        _downloadedApks[packageName] = (
          taskId: taskId,
          buildId: buildId,
          file: file,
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
          ? "Разрешите установку неизвестных приложений для ITMO.Market в настройках Android."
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
