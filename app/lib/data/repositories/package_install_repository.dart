import 'package:app/data/models/models.dart';

/// Domain repository contract for APK downloads, package installations,
/// uninstallations, and installed-package state.
abstract interface class PackageInstallRepository {
  /// Snapshot of all tracked package statuses keyed by `AppInfo.packageName`.
  Map<String, AppInstallStatus> get currentStatuses;

  /// Stream emitting an unmodifiable status map whenever any package status
  /// changes.
  Stream<Map<String, AppInstallStatus>> watchStatuses();

  /// Initializes persistent background download tracking, notifications, and
  /// rehydrates any tasks that progressed or completed while suspended.
  Future<void> initialize();

  /// Returns the current [AppInstallStatus] for [packageName], defaulting to
  /// `AppInstallStatus.notInstalled()`.
  AppInstallStatus statusOf(String packageName);

  /// Refreshes local installed status for the given [packageNames] against the
  /// host OS (for example Android `PackageManager`).
  Future<void> syncInstalledPackages(Iterable<String> packageNames);

  /// Starts downloading [build] for [app].
  Future<void> startDownload({required AppInfo app, required AppBuild build});

  /// Cancels an active download for [packageName], returning it to its idle
  /// state (`installed` if previously installed, otherwise `notInstalled`).
  Future<void> cancelDownload({required String packageName});

  /// Installs a previously downloaded [build] for [app].
  Future<void> install({required AppInfo app, required AppBuild build});

  /// Uninstalls [packageName] from the device.
  Future<void> uninstall({required String packageName});

  /// Attempts to launch the installed package [packageName].
  Future<bool> openApp({required String packageName});

  /// Checks whether notification permission for background download progress
  /// is granted (always `true` on non-Android platforms).
  Future<bool> hasNotificationPermission();

  /// Requests notification permission for background download progress.
  Future<bool> requestNotificationPermission();

  /// Releases subscriptions and Dart resources without canceling active OS
  /// background downloads.
  Future<void> dispose();
}
