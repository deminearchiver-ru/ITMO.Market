import 'package:app/prototype/models/models.dart';

/// Domain repository contract for APK downloads, package installations,
/// uninstallations, and installed-package state.
///
/// Provide an implementation via `RepositoryProvider<PackageInstallRepository>`.
/// Currently backed by `MockPackageInstallRepository`; later backed by a real
/// implementation composing `background_downloader` and `ackpine_android`.
abstract interface class PackageInstallRepository {
  /// Snapshot of all tracked package statuses keyed by `AppInfo.packageName`.
  Map<String, AppInstallStatus> get currentStatuses;

  /// Stream emitting an unmodifiable status map whenever any package status
  /// changes.
  Stream<Map<String, AppInstallStatus>> watchStatuses();

  /// Returns the current [AppInstallStatus] for [packageName], defaulting to
  /// `AppInstallStatus.notInstalled()`.
  AppInstallStatus statusOf(String packageName);

  /// Refreshes local installed status for the given [packageNames] against the
  /// host OS (for example Android `PackageManager`).
  Future<void> syncInstalledPackages(Iterable<String> packageNames);

  /// Starts downloading [build] for [app].
  Future<void> startDownload({required AppInfo app, required AppBuild build});

  /// Cancels an active download for [packageName], returning it to
  /// `notInstalled`.
  Future<void> cancelDownload({required String packageName});

  /// Installs a previously downloaded [build] for [app].
  Future<void> install({required AppInfo app, required AppBuild build});

  /// Uninstalls [packageName] from the device.
  Future<void> uninstall({required String packageName});

  /// Attempts to launch the installed package [packageName].
  ///
  /// Returns `true` if the application was launched, or `false` if it is not
  /// installed or has no launchable activity.
  Future<bool> openApp({required String packageName});

  /// Releases timers, subscriptions, and native resources held by this
  /// repository.
  Future<void> dispose();
}
