import 'package:flutter/foundation.dart';

/// Terminal result status reported by Android's `PackageInstaller`.
enum PackageInstallerStatus {
  /// Installation succeeded (`PackageInstaller.STATUS_SUCCESS`).
  success(0),

  /// Generic installation failure (`PackageInstaller.STATUS_FAILURE`).
  failure(1),

  /// Installation blocked by device policy or user restriction
  /// (`PackageInstaller.STATUS_FAILURE_BLOCKED`).
  failureBlocked(2),

  /// Installation aborted by the user or system
  /// (`PackageInstaller.STATUS_FAILURE_ABORTED`).
  failureAborted(3),

  /// One or more APK files are invalid or corrupt
  /// (`PackageInstaller.STATUS_FAILURE_INVALID`).
  failureInvalid(4),

  /// Installation conflicted with an existing package
  /// (`PackageInstaller.STATUS_FAILURE_CONFLICT`).
  failureConflict(5),

  /// Insufficient storage space (`PackageInstaller.STATUS_FAILURE_STORAGE`).
  failureStorage(6),

  /// APK is incompatible with this device
  /// (`PackageInstaller.STATUS_FAILURE_INCOMPATIBLE`).
  failureIncompatible(7),

  /// Installation timed out on Android 14+
  /// (`PackageInstaller.STATUS_FAILURE_TIMEOUT`).
  failureTimeout(8),

  /// Unknown or unmapped status code.
  unknown(-2);

  new(this.code);

  /// Raw Android `PackageInstaller.EXTRA_STATUS` integer code.
  final int code;

  /// Whether installation succeeded.
  bool get isSuccess => this == .success;

  /// Resolves an Android `PackageInstaller` status [code] to its enum value.
  static PackageInstallerStatus fromCode(int code) => switch (code) {
    0 => .success,
    1 => .failure,
    2 => .failureBlocked,
    3 => .failureAborted,
    4 => .failureInvalid,
    5 => .failureConflict,
    6 => .failureStorage,
    7 => .failureIncompatible,
    8 => .failureTimeout,
    _ => .unknown,
  };
}

/// Installation mode for `PackageInstaller.SessionParams`.
enum InstallSessionMode {
  /// Full replacement install (`MODE_FULL_INSTALL`).
  fullInstall(0),

  /// Inherit existing splits and data (`MODE_INHERIT_EXISTING`).
  inheritExisting(1);

  new(this.code);

  /// Wire code passed across JNI.
  final int code;
}

/// Install reason recorded on Android 8.0+ (API 26+).
enum InstallReason {
  /// Reason is unknown (`INSTALL_REASON_UNKNOWN`).
  unknown(0),

  /// Installed by enterprise policy (`INSTALL_REASON_POLICY`).
  policy(1),

  /// Restored as part of device restore (`INSTALL_REASON_DEVICE_RESTORE`).
  deviceRestore(2),

  /// Installed during initial device setup (`INSTALL_REASON_DEVICE_SETUP`).
  deviceSetup(3),

  /// Installed at user request (`INSTALL_REASON_USER`).
  user(4);

  new(this.code);

  /// Wire code passed across JNI.
  final int code;
}

/// Source attribution recorded on Android 13+ (API 33+).
enum PackageSource {
  /// Unspecified package source (`PACKAGE_SOURCE_UNSPECIFIED`).
  unspecified(0),

  /// Installed from another source (`PACKAGE_SOURCE_OTHER`).
  other(1),

  /// Installed from an app store (`PACKAGE_SOURCE_STORE`).
  store(2),

  /// Installed from a local file (`PACKAGE_SOURCE_LOCAL_FILE`).
  localFile(3),

  /// Installed from a downloaded file (`PACKAGE_SOURCE_DOWNLOADED_FILE`).
  downloadedFile(4);

  new(this.code);

  /// Wire code passed across JNI.
  final int code;

  /// Resolves an Android `PackageInstaller.PACKAGE_SOURCE_*` integer [code].
  static PackageSource fromCode(int code) => switch (code) {
    0 => .unspecified,
    1 => .other,
    2 => .store,
    3 => .localFile,
    4 => .downloadedFile,
    _ => .unspecified,
  };
}

/// Configuration options for `PackageInstaller.SessionParams`.
///
/// Defaults match `ImranR98/android_package_installer` (`fullInstall`,
/// `InstallReason.user`, `requireUserAction: false`, `PackageSource.store`,
/// `requestUpdateOwnership: true`).
@immutable
final class InstallOptions {
  /// Creates an [InstallOptions] configuration.
  const new({
    this.installMode = .fullInstall,
    this.installReason = .user,
    this.requireUserAction = false,
    this.packageSource = .store,
    this.requestUpdateOwnership = true,
    this.appPackageName,
    this.dontKillApp = false,
  });

  /// Default installation options.
  static const InstallOptions defaults = InstallOptions();

  /// Session mode (`MODE_FULL_INSTALL` or `MODE_INHERIT_EXISTING`).
  final InstallSessionMode installMode;

  /// Install reason on Android 8.0+ (API 26+).
  final InstallReason installReason;

  /// Whether user confirmation is explicitly required on Android 12+ (API 31+).
  ///
  /// Defaults to `false` (`USER_ACTION_NOT_REQUIRED`) so eligible updates may
  /// proceed silently when permitted by the system.
  final bool requireUserAction;

  /// Package source attribution on Android 13+ (API 33+).
  final PackageSource packageSource;

  /// Whether to request update ownership on Android 14+ (API 34+).
  final bool requestUpdateOwnership;

  /// Optional expected package name passed to `setAppPackageName`.
  final String? appPackageName;

  /// Whether to request `setDontKillApp(true)` on Android 14+ (API 34+).
  final bool dontKillApp;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InstallOptions &&
          installMode == other.installMode &&
          installReason == other.installReason &&
          requireUserAction == other.requireUserAction &&
          packageSource == other.packageSource &&
          requestUpdateOwnership == other.requestUpdateOwnership &&
          appPackageName == other.appPackageName &&
          dontKillApp == other.dontKillApp;

  @override
  int get hashCode => Object.hash(
    installMode,
    installReason,
    requireUserAction,
    packageSource,
    requestUpdateOwnership,
    appPackageName,
    dontKillApp,
  );

  @override
  String toString() =>
      "InstallOptions("
      "installMode: $installMode, "
      "installReason: $installReason, "
      "requireUserAction: $requireUserAction, "
      "packageSource: $packageSource, "
      "requestUpdateOwnership: $requestUpdateOwnership, "
      "appPackageName: $appPackageName, "
      "dontKillApp: $dontKillApp"
      ")";
}
