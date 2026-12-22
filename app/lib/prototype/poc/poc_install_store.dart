import 'dart:async';

import 'package:app/flutter.dart';
import 'package:app/prototype/poc/poc_catalog.dart';
import 'package:app/prototype/poc/poc_models.dart';
import 'package:toast/toast.dart';

sealed class const InstallStatus() {
  bool get isInProgress =>
      this is InstallPending ||
      this is InstallDownloading ||
      this is InstallInstalling ||
      this is InstallUninstalling;
}

final class const InstallNotInstalled() extends InstallStatus;

final class const InstallPending({
  required final PrototypeAppBuild build,
  final InstallInstalled? previousInstalled,
}) extends InstallStatus;

final class const InstallDownloading({
  required final PrototypeAppBuild build,
  required final double progress,
  final InstallInstalled? previousInstalled,
}) extends InstallStatus;

final class const InstallInstalling({
  required final PrototypeAppBuild build,
  final InstallInstalled? previousInstalled,
}) extends InstallStatus;

final class const InstallInstalled({
  required final String versionName,
  required final int versionCode,
}) extends InstallStatus;

final class const InstallUninstalling({
  required final InstallInstalled previousInstalled,
}) extends InstallStatus;

final class const InstallFailed({
  required final String message,
  final InstallInstalled? previousInstalled,
}) extends InstallStatus;

typedef _QueuedInstall = ({
  PrototypeAppItem app,
  PrototypeAppBuild build,
  InstallInstalled? previousInstalled,
});

class InstallStore extends ChangeNotifier {
  new() {
    // Pre-seed realistic device state: one up-to-date installed app and one
    // installed app with a newer build available to update.
    _statuses["ru.itmo.campus"] = const InstallInstalled(
      versionName: "3.5.0",
      versionCode: 350,
    );
    _statuses["com.metromaps.cityroute"] = const InstallInstalled(
      versionName: "5.0.0",
      versionCode: 500,
    );
  }

  final Map<String, InstallStatus> _statuses = {};
  final List<_QueuedInstall> _queue = [];
  String? _activePackage;
  Timer? _activeTimer;
  final Map<String, Timer> _uninstallTimers = {};

  InstallStatus statusOf(String packageName) =>
      _statuses[packageName] ?? const InstallNotInstalled();

  bool hasUpdateAvailable(PrototypeAppItem app, {PrototypeAppBuild? build}) {
    final status = statusOf(app.packageName);
    if (status is! InstallInstalled) return false;
    final targetBuild = build ?? recommendedBuildForApp(app.id);
    return targetBuild != null && targetBuild.versionCode > status.versionCode;
  }

  /// Starts a unified Google Play-style install or update flow:
  /// Pending -> Downloading (0%..100%) -> Installing -> Installed.
  void install(PrototypeAppItem app, {PrototypeAppBuild? build}) {
    final packageName = app.packageName;
    final current = statusOf(packageName);
    if (current.isInProgress) return;

    final previousInstalled = _installedSnapshotOf(current);
    final targetBuild = build ?? recommendedBuildForApp(app.id);

    if (targetBuild == null) {
      _statuses[packageName] = InstallFailed(
        message: "No compatible build available for ${app.name}.",
        previousInstalled: previousInstalled,
      );
      notifyListeners();
      return;
    }

    _queue.removeWhere((item) => item.app.packageName == packageName);
    _statuses[packageName] = InstallPending(
      build: targetBuild,
      previousInstalled: previousInstalled,
    );
    _queue.add((
      app: app,
      build: targetBuild,
      previousInstalled: previousInstalled,
    ));
    notifyListeners();

    if (_activePackage == null) {
      _processQueue();
    }
  }

  /// Cancels a pending or downloading install/update. Non-cancellable once
  /// OS installation has begun.
  void cancel(String packageName) {
    final current = statusOf(packageName);
    final InstallInstalled? restore;
    switch (current) {
      case InstallPending(:final previousInstalled):
        restore = previousInstalled;
      case InstallDownloading(:final previousInstalled):
        restore = previousInstalled;
      default:
        return;
    }

    _queue.removeWhere((item) => item.app.packageName == packageName);
    final wasActive = _activePackage == packageName;
    if (wasActive) {
      _activeTimer?.cancel();
      _activeTimer = null;
      _activePackage = null;
    }

    _restoreOrClear(packageName, restore);
    notifyListeners();

    if (wasActive) {
      _processQueue();
    }
  }

  /// Uninstalls an installed app with an async uninstalling phase.
  void uninstall(String packageName) {
    final current = statusOf(packageName);
    final installed = _installedSnapshotOf(current);
    if (installed == null || current.isInProgress) return;

    _uninstallTimers.remove(packageName)?.cancel();
    _statuses[packageName] = InstallUninstalling(previousInstalled: installed);
    notifyListeners();

    _uninstallTimers[packageName] = Timer(
      const Duration(milliseconds: 600),
      () {
        _uninstallTimers.remove(packageName);
        _statuses.remove(packageName);
        notifyListeners();
      },
    );
  }

  void dismissError(String packageName) {
    final current = statusOf(packageName);
    if (current is! InstallFailed) return;
    _restoreOrClear(packageName, current.previousInstalled);
    notifyListeners();
  }

  void simulateUpdateAvailable(PrototypeAppItem app) {
    final packageName = app.packageName;
    _cancelIfActiveOrQueued(packageName);
    _uninstallTimers.remove(packageName)?.cancel();
    _statuses[packageName] = const InstallInstalled(
      versionName: "1.0.0",
      versionCode: 1,
    );
    notifyListeners();
    _processQueue();
  }

  void simulateFailure(String packageName, String message) {
    final previousInstalled = _installedSnapshotOf(statusOf(packageName));
    _cancelIfActiveOrQueued(packageName);
    _uninstallTimers.remove(packageName)?.cancel();
    _statuses[packageName] = InstallFailed(
      message: message,
      previousInstalled: previousInstalled,
    );
    notifyListeners();
    _processQueue();
  }

  void openApp(PrototypeAppItem app) {
    final installed = _installedSnapshotOf(statusOf(app.packageName));
    if (installed != null) {
      Toast.show("Opening ${app.name}...", cancelCurrent: true);
    } else {
      Toast.show("Unable to open ${app.name}.", cancelCurrent: true);
    }
  }

  void _processQueue() {
    if (_activePackage != null || _queue.isEmpty) return;

    final next = _queue.removeAt(0);
    final packageName = next.app.packageName;
    final targetBuild = next.build;
    final previousInstalled = next.previousInstalled;
    _activePackage = packageName;

    // Brief "Pending..." phase before bytes start streaming.
    _activeTimer = Timer(const Duration(milliseconds: 450), () {
      if (_activePackage != packageName) return;

      const totalSteps = 10;
      var step = 0;
      _statuses[packageName] = InstallDownloading(
        build: targetBuild,
        progress: 0.0,
        previousInstalled: previousInstalled,
      );
      notifyListeners();

      void scheduleDownloadTick() {
        _activeTimer = Timer(const Duration(milliseconds: 220), () {
          if (_activePackage != packageName) return;
          step += 1;
          if (step < totalSteps) {
            _statuses[packageName] = InstallDownloading(
              build: targetBuild,
              progress: step / totalSteps,
              previousInstalled: previousInstalled,
            );
            notifyListeners();
            scheduleDownloadTick();
          } else {
            // Seamlessly hand off to the OS package installer.
            _statuses[packageName] = InstallInstalling(
              build: targetBuild,
              previousInstalled: previousInstalled,
            );
            notifyListeners();

            _activeTimer = Timer(const Duration(milliseconds: 900), () {
              if (_activePackage != packageName) return;
              _activeTimer = null;
              _activePackage = null;
              _statuses[packageName] = InstallInstalled(
                versionName: targetBuild.versionName,
                versionCode: targetBuild.versionCode,
              );
              notifyListeners();
              _processQueue();
            });
          }
        });
      }

      scheduleDownloadTick();
    });
  }

  void _cancelIfActiveOrQueued(String packageName) {
    _queue.removeWhere((item) => item.app.packageName == packageName);
    if (_activePackage == packageName) {
      _activeTimer?.cancel();
      _activeTimer = null;
      _activePackage = null;
    }
  }

  void _restoreOrClear(String packageName, InstallInstalled? installed) {
    if (installed != null) {
      _statuses[packageName] = installed;
    } else {
      _statuses.remove(packageName);
    }
  }

  static InstallInstalled? _installedSnapshotOf(InstallStatus status) =>
      switch (status) {
        final InstallInstalled installed => installed,
        InstallPending(:final previousInstalled) ||
        InstallDownloading(:final previousInstalled) ||
        InstallInstalling(:final previousInstalled) ||
        InstallFailed(:final previousInstalled) => previousInstalled,
        InstallUninstalling(:final previousInstalled) => previousInstalled,
        InstallNotInstalled() => null,
      };

  @override
  void dispose() {
    _activeTimer?.cancel();
    _activeTimer = null;
    _activePackage = null;
    _queue.clear();
    for (final timer in _uninstallTimers.values) {
      timer.cancel();
    }
    _uninstallTimers.clear();
    super.dispose();
  }
}

class const InstallStoreScope({
  super.key,
  required super.notifier,
  required super.child,
}) extends InheritedNotifier<InstallStore> {

  static InstallStore of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<InstallStoreScope>()!
      .notifier!;
}
