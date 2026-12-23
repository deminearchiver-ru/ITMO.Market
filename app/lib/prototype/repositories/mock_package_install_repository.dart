import 'dart:async';

import 'package:app/prototype/models/models.dart';
import 'package:app/prototype/repositories/package_install_repository.dart';

/// In-memory mock implementation of [PackageInstallRepository] for developing
/// and testing the UI and BLoC layer before wiring `background_downloader` and
/// `ackpine_android`.
class MockPackageInstallRepository implements PackageInstallRepository {
  new({
    this.downloadStepDuration = const Duration(milliseconds: 500),
    this.downloadSteps = 4,
    this.installDuration = const Duration(milliseconds: 600),
    this.uninstallDuration = const Duration(milliseconds: 400),
    Map<String, AppInstallStatus> initialStatuses = const {},
  }) : assert(downloadSteps > 0, "downloadSteps must be positive"),
       _statuses = Map<String, AppInstallStatus>.of(initialStatuses);

  /// Delay per simulated download progress step.
  final Duration downloadStepDuration;

  /// Number of simulated download progress ticks before reaching `downloaded`.
  final int downloadSteps;

  /// Simulated duration of an install session.
  final Duration installDuration;

  /// Simulated duration of an uninstall session.
  final Duration uninstallDuration;

  final Map<String, AppInstallStatus> _statuses;
  final Map<String, Timer> _timers = {};
  final StreamController<Map<String, AppInstallStatus>> _controller =
      StreamController<Map<String, AppInstallStatus>>.broadcast();
  bool _disposed = false;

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
    // Mock repository keeps status purely in memory.
  }

  @override
  Future<void> startDownload({
    required AppInfo app,
    required AppBuild build,
  }) async {
    if (_disposed) return;
    final packageName = app.packageName;
    _cancelTimer(packageName);

    var step = 0;
    _setStatus(packageName, .downloading(buildId: build.id, progress: 0.0));

    void scheduleNextTick() {
      _timers[packageName] = Timer(downloadStepDuration, () {
        if (_disposed) return;
        step += 1;
        if (step < downloadSteps) {
          _setStatus(
            packageName,
            .downloading(buildId: build.id, progress: step / downloadSteps),
          );
          scheduleNextTick();
        } else {
          _timers.remove(packageName);
          _setStatus(
            packageName,
            .downloaded(
              buildId: build.id,
              apkUri: Uri.file("/mock/downloads/${build.fileName}"),
            ),
          );
        }
      });
    }

    scheduleNextTick();
  }

  @override
  Future<void> cancelDownload({required String packageName}) async {
    if (_disposed) return;
    _cancelTimer(packageName);
    _setStatus(packageName, const .notInstalled());
  }

  @override
  Future<void> install({required AppInfo app, required AppBuild build}) async {
    if (_disposed) return;
    final packageName = app.packageName;
    _cancelTimer(packageName);
    _setStatus(packageName, .installing(buildId: build.id, progress: 0.0));

    _timers[packageName] = Timer(installDuration, () {
      if (_disposed) return;
      _timers.remove(packageName);
      _setStatus(
        packageName,
        .installed(
          installedVersionName: build.versionName,
          installedVersionCode: build.versionCode,
        ),
      );
    });
  }

  @override
  Future<void> uninstall({required String packageName}) async {
    if (_disposed) return;
    _cancelTimer(packageName);
    _setStatus(packageName, const .uninstalling());

    _timers[packageName] = Timer(uninstallDuration, () {
      if (_disposed) return;
      _timers.remove(packageName);
      _setStatus(packageName, const .notInstalled());
    });
  }

  @override
  Future<bool> openApp({required String packageName}) async =>
      statusOf(packageName) is AppInstalled;

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    await _controller.close();
  }

  void _cancelTimer(String packageName) {
    _timers.remove(packageName)?.cancel();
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
