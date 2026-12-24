import 'dart:async';
import 'dart:io';

import 'package:android_package_installer_manager/android_package_installer_manager.dart';
import 'package:app/data/api/vending_exception.dart';
import 'package:app/data/models/models.dart';
import 'package:app/data/repositories/build_repository.dart';
import 'package:app/data/repositories/package_install_repository.dart';
import 'package:app/data/repositories/package_manager_repository.dart';

/// Real Android implementation of [PackageInstallRepository] combining
/// streaming APK downloads via [BuildRepository] with native JNI package
/// queries, installation, uninstallation, and launching via
/// `android_package_installer_manager`.
class AndroidPackageInstallRepository implements PackageInstallRepository {
  new({
    required this._buildRepository,
    required this._packageManagerRepository,
    this._packageInstaller = .instance,
    this._downloadsDirectoryProvider,
    this._progressThrottleInterval = const Duration(milliseconds: 100),
    this._clock = DateTime.now,
  });

  final BuildRepository _buildRepository;
  final PackageManagerRepository _packageManagerRepository;
  final AndroidPackageInstaller _packageInstaller;
  final FutureOr<Directory> Function()? _downloadsDirectoryProvider;
  final Duration _progressThrottleInterval;
  final DateTime Function() _clock;

  final Map<String, AppInstallStatus> _statuses = {};
  final Map<String, AppInstalled> _lastKnownInstalled = {};
  final Map<String, ({String buildId, File file})> _downloadedApks = {};
  final Map<String, _ActiveDownload> _activeDownloads = {};
  final Set<String> _activeInstallOrUninstall = {};

  final StreamController<Map<String, AppInstallStatus>> _controller =
      StreamController<Map<String, AppInstallStatus>>.broadcast();

  Directory? _cachedDownloadsDirectory;
  bool _disposed = false;

  static final RegExp _unsafePathChars = RegExp(r"[^A-Za-z0-9._-]");

  @override
  Map<String, AppInstallStatus> get currentStatuses =>
      Map.unmodifiable(_statuses);

  @override
  Stream<Map<String, AppInstallStatus>> watchStatuses() => _controller.stream;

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

    _rememberInstalledState(packageName);
    await _abortActiveDownload(packageName);
    if (_disposed) return;

    final cachedFile = _findExistingApk(packageName, build);
    if (cachedFile != null) {
      _downloadedApks[packageName] = (buildId: build.id, file: cachedFile);
      _setStatus(
        packageName,
        .downloaded(buildId: build.id, apkUri: cachedFile.uri),
      );
      return;
    }

    final download = _ActiveDownload();
    _activeDownloads[packageName] = download;
    _setStatus(packageName, .downloading(buildId: build.id, progress: 0.0));

    unawaited(
      _runDownload(packageName: packageName, build: build, download: download),
    );
  }

  @override
  Future<void> cancelDownload({required String packageName}) async {
    if (_disposed) return;
    await _abortActiveDownload(packageName);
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
          message: "Package installation is only supported on Android.",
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
        .failed(message: "Downloaded APK file not found for ${app.name}."),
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
          _downloadedApks.remove(packageName);
          await _deleteFileQuietly(apkFile);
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
        _setStatus(
          packageName,
          .failed(message: "Installation failed: $error"),
        );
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
          message: "Package uninstallation is only supported on Android.",
        ),
      );
      return;
    }

    _rememberInstalledState(packageName);
    await _abortActiveDownload(packageName);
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
        _setStatus(
          packageName,
          .failed(message: "Uninstallation failed: $error"),
        );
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
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    final activePackages = _activeDownloads.keys.toList(growable: false);
    for (final packageName in activePackages) {
      await _abortActiveDownload(packageName);
    }
    await _controller.close();
  }

  Future<void> _runDownload({
    required String packageName,
    required AppBuild build,
    required _ActiveDownload download,
  }) async {
    try {
      final directory = await _resolveDownloadsDirectory();
      if (_isStaleDownload(packageName, download)) return;

      final targetFile = _apkFileFor(directory, packageName, build.id);
      final partFile = File("${targetFile.path}.part");
      download.partFile = partFile;

      await _deleteFileQuietly(partFile);
      if (_isStaleDownload(packageName, download)) return;

      final buildDownload = await _buildRepository.downloadBuild(build.id);
      if (_isStaleDownload(packageName, download)) {
        // Drain/cancel the HTTP response stream so the socket does not leak.
        await buildDownload.bytes.listen((_) {}).cancel();
        return;
      }

      final sink = partFile.openWrite();
      download.sink = sink;

      final totalBytes =
          buildDownload.contentLength ??
          (build.sizeInBytes > 0 ? build.sizeInBytes : null);
      var receivedBytes = 0;
      double? lastEmittedProgress = 0.0;
      var lastEmitTime = _clock();

      final completer = Completer<void>();
      final subscription = buildDownload.bytes.listen(
        (chunk) {
          if (download.cancelled || _disposed) return;
          sink.add(chunk);
          receivedBytes += chunk.length;

          final progress = totalBytes != null && totalBytes > 0
              ? (receivedBytes / totalBytes).clamp(0.0, 1.0)
              : null;
          final now = _clock();
          final shouldEmit = progress == null
              ? lastEmittedProgress != null
              : lastEmittedProgress == null ||
                    (progress - lastEmittedProgress!).abs() >= 0.01 ||
                    now.difference(lastEmitTime) >= _progressThrottleInterval;
          if (shouldEmit) {
            lastEmittedProgress = progress;
            lastEmitTime = now;
            _setStatus(
              packageName,
              .downloading(buildId: build.id, progress: progress),
            );
          }
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!completer.isCompleted) {
            completer.completeError(error, stackTrace);
          }
        },
        onDone: () {
          if (!completer.isCompleted) {
            completer.complete();
          }
        },
        cancelOnError: true,
      );
      download
        ..subscription = subscription
        ..completion = completer;

      await completer.future;
      if (_isStaleDownload(packageName, download)) {
        await _cleanupDownloadResources(download);
        return;
      }

      await sink.flush();
      await sink.close();
      download.sink = null;

      if (_isStaleDownload(packageName, download)) {
        await _deleteFileQuietly(partFile);
        return;
      }

      final previousCached = _downloadedApks[packageName];
      if (previousCached != null &&
          previousCached.file.path != targetFile.path) {
        await _deleteFileQuietly(previousCached.file);
      }
      await _deleteFileQuietly(targetFile);
      final finalFile = await partFile.rename(targetFile.path);
      download.partFile = null;

      if (_isStaleDownload(packageName, download)) return;

      _activeDownloads.remove(packageName);
      _downloadedApks[packageName] = (buildId: build.id, file: finalFile);
      _setStatus(
        packageName,
        .downloaded(buildId: build.id, apkUri: finalFile.uri),
      );
    } on Object catch (error) {
      await _cleanupDownloadResources(download);
      if (_isStaleDownload(packageName, download)) return;
      _activeDownloads.remove(packageName);
      _setStatus(
        packageName,
        .failed(message: _describeDownloadFailure(error)),
      );
    }
  }

  bool _isStaleDownload(String packageName, _ActiveDownload download) =>
      _disposed ||
      download.cancelled ||
      _activeDownloads[packageName] != download;

  Future<void> _abortActiveDownload(String packageName) async {
    final active = _activeDownloads.remove(packageName);
    if (active == null) return;
    active.cancelled = true;
    await _cleanupDownloadResources(active);
  }

  Future<void> _cleanupDownloadResources(_ActiveDownload download) async {
    final subscription = download.subscription;
    download.subscription = null;
    if (subscription != null) {
      try {
        await subscription.cancel();
      } on Object {
        // Ignore stream cancellation errors during cleanup.
      }
    }

    final completion = download.completion;
    if (completion != null && !completion.isCompleted) {
      completion.complete();
    }

    final sink = download.sink;
    download.sink = null;
    if (sink != null) {
      try {
        await sink.close();
      } on Object {
        // Ignore sink close errors during cleanup.
      }
    }

    final partFile = download.partFile;
    download.partFile = null;
    if (partFile != null) {
      await _deleteFileQuietly(partFile);
    }
  }

  Future<Directory> _resolveDownloadsDirectory() async {
    final cached = _cachedDownloadsDirectory;
    if (cached != null) return cached;

    final Directory dir;
    if (_downloadsDirectoryProvider case final provider?) {
      dir = await provider();
    } else if (_packageManagerRepository.getCacheDirectoryPath()
        case final cachePath?) {
      dir = Directory("$cachePath/apks");
    } else {
      dir = Directory("${Directory.systemTemp.path}/itmo_market_apks");
    }
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    _cachedDownloadsDirectory = dir;
    return dir;
  }

  File? _findExistingApk(String packageName, AppBuild build) {
    final tracked = _downloadedApks[packageName];
    if (tracked != null &&
        tracked.buildId == build.id &&
        _isValidApkFile(tracked.file, expectedSizeBytes: build.sizeInBytes)) {
      return tracked.file;
    }

    final dir = _cachedDownloadsDirectory;
    if (dir != null) {
      final candidate = _apkFileFor(dir, packageName, build.id);
      if (_isValidApkFile(candidate, expectedSizeBytes: build.sizeInBytes)) {
        return candidate;
      }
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

    try {
      final dir = await _resolveDownloadsDirectory();
      final candidate = _apkFileFor(dir, packageName, build.id);
      if (candidate.existsSync()) return candidate;
    } on Object {
      // Fall through to null.
    }
    return null;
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

  static File _apkFileFor(
    Directory directory,
    String packageName,
    String buildId,
  ) {
    final safePackage = packageName.replaceAll(_unsafePathChars, "_");
    final safeBuild = buildId.replaceAll(_unsafePathChars, "_");
    return File("${directory.path}/${safePackage}_$safeBuild.apk");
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

  String _describeDownloadFailure(Object error) => switch (error) {
    final VendingException e => e.message,
    final FileSystemException e =>
      "Unable to save APK file: ${e.osError?.message ?? e.message}",
    _ => "Download failed: $error",
  };

  String _describeInstallFailure(
    PackageInstallerStatus status,
  ) => switch (status) {
    .failureBlocked =>
      !_packageManagerRepository.canRequestPackageInstalls()
          ? "Allow installing unknown apps for ITMO.Market in Android Settings."
          : "Installation was blocked by device policy.",
    .failureConflict =>
      "Package conflicts with an existing installation on this device.",
    .failureInvalid => "The downloaded APK file is invalid or corrupted.",
    .failureStorage => "Not enough storage space to install this app.",
    .failureIncompatible => "This APK is incompatible with your device.",
    .failureTimeout => "Installation timed out. Please try again.",
    .failure ||
    .unknown ||
    .success ||
    .failureAborted => "Installation failed (${status.name}).",
  };

  static String _describeUninstallFailure(PackageInstallerStatus status) =>
      switch (status) {
        .failureBlocked => "Uninstallation was blocked by device policy.",
        .failureConflict => "Uninstallation conflicted with another package.",
        .failureInvalid => "Package could not be found for uninstallation.",
        .failureTimeout => "Uninstallation timed out. Please try again.",
        _ => "Uninstallation failed (${status.name}).",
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

  void _setStatus(String packageName, AppInstallStatus status) {
    if (_disposed) return;
    if (status is AppNotInstalled) {
      _statuses.remove(packageName);
    } else {
      _statuses[packageName] = status;
    }
    _controller.add(Map.unmodifiable(_statuses));
  }
}

final class _ActiveDownload {
  bool cancelled = false;
  StreamSubscription<List<int>>? subscription;
  IOSink? sink;
  File? partFile;
  Completer<void>? completion;
}
