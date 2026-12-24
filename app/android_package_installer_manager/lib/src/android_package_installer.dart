import 'package:flutter/foundation.dart';

import 'android_package_installer_manager_platform.dart';
import 'models/installer_models.dart';

/// Consumer-facing facade for installing single or split APK files via
/// Android's `PackageInstaller` session API.
///
/// Session writes run on a native background I/O thread, and install status
/// updates are delivered asynchronously through a plugin-internal explicit
/// `BroadcastReceiver` (`$async: true` JNI callback) so Android's main Looper
/// and Flutter's UI thread never block.
@immutable
final class AndroidPackageInstaller {
  /// Creates an [AndroidPackageInstaller] handle.
  const new();

  /// Shared default instance.
  static const AndroidPackageInstaller instance = AndroidPackageInstaller();

  static AndroidPackageInstallerManagerPlatform get _platform =>
      AndroidPackageInstallerManagerPlatform.instance;

  /// Installs a single APK file at [apkFilePath].
  ///
  /// Returns the terminal [PackageInstallerStatus] reported by Android.
  Future<PackageInstallerStatus> installApk({
    required String apkFilePath,
    InstallOptions options = .defaults,
  }) => installApks(apkFilePaths: [apkFilePath], options: options);

  /// Installs one or more APK files (for example, base + split APKs) in a
  /// single atomic `PackageInstaller` session.
  ///
  /// Returns [PackageInstallerStatus.failureInvalid] immediately if
  /// [apkFilePaths] is empty or contains blank entries.
  Future<PackageInstallerStatus> installApks({
    required List<String> apkFilePaths,
    InstallOptions options = .defaults,
  }) {
    final normalized = [
      for (final path in apkFilePaths)
        if (path.trim().isNotEmpty) path.trim(),
    ];
    if (normalized.isEmpty) {
      return Future.value(.failureInvalid);
    }
    return _platform.installApks(normalized, options: options);
  }

  /// Uninstalls the package identified by [packageName] using Android's
  /// `PackageInstaller.uninstall` API.
  ///
  /// Requires `android.permission.REQUEST_DELETE_PACKAGES` on Android 9+
  /// (API 28+).
  Future<PackageInstallerStatus> uninstallPackage({
    required String packageName,
  }) {
    final trimmed = packageName.trim();
    if (trimmed.isEmpty) {
      return Future.value(.failureInvalid);
    }
    return _platform.uninstallPackage(trimmed);
  }
}
