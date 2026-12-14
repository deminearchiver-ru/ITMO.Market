import 'package:flutter/foundation.dart';

import 'confirmation.dart';

/// Android package uninstaller implementation backend.
enum UninstallerType {
  /// Ackpine's recommended default (`packageInstallerBased` on API 21+,
  /// `intentBased` on older versions).
  defaultType,

  /// Legacy `ACTION_UNINSTALL_PACKAGE` / `ACTION_DELETE` intent-based
  /// uninstaller.
  intentBased,

  /// Android `PackageInstaller`-based uninstaller.
  packageInstallerBased,
}

/// Fallback policy when targeting an exact version code with
/// [UninstallVersion].
enum VersionedUninstallPolicy {
  /// Throw `VersionedUninstallNotSupportedException` if the current Android
  /// API level cannot target the requested version code.
  strict,

  /// Fall back to name-only uninstall behavior if exact version targeting is
  /// unavailable on the current Android API level.
  allowNameOnly,
}

/// Version targeted by an uninstall session.
@immutable
final class UninstallVersion {
  /// Requests uninstalling an exact version [code], subject to [policy].
  ///
  /// [code] must be non-negative. Use [UninstallVersion.highest] for name-only
  /// uninstall behavior.
  const new(int code, {this.policy = .strict})
    : assert(code >= 0, "Version code must be non-negative"),
      code = code;

  const new _highest() : code = null, policy = .strict;

  /// Name-only uninstall targeting the highest installed version.
  ///
  /// Its [policy] has no effect.
  static const UninstallVersion highest = UninstallVersion._highest();

  /// Targeted non-negative version code, or `null` when targeting [highest].
  final int? code;

  /// Policy for preserving an exact version target. Ignored for [highest].
  final VersionedUninstallPolicy policy;

  /// Whether this targets the highest installed version (name-only behavior).
  bool get isHighest => code == null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UninstallVersion && code == other.code && policy == other.policy;

  @override
  int get hashCode => Object.hash(code, policy);

  @override
  String toString() => isHighest
      ? "UninstallVersion.highest"
      : "UninstallVersion(code: $code, policy: $policy)";
}

/// Parameters for creating an uninstall session (Ackpine basic flavor).
@immutable
final class UninstallParameters {
  /// Creates an [UninstallParameters] with Ackpine `0.27.0` defaults.
  const new({
    required this.packageName,
    this.uninstallerType = .defaultType,
    this.confirmation = .deferred,
    this.notificationData = .defaultData,
    this.uninstallVersion = .highest,
  });

  /// Name of the package to uninstall.
  final String packageName;

  /// Package uninstaller backend type. Defaults to
  /// [UninstallerType.defaultType].
  final UninstallerType uninstallerType;

  /// Confirmation strategy. Defaults to [Confirmation.deferred].
  final Confirmation confirmation;

  /// Notification metadata used when [confirmation] is [Confirmation.deferred].
  final NotificationData notificationData;

  /// Target version and fallback policy. Defaults to
  /// [UninstallVersion.highest].
  final UninstallVersion uninstallVersion;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UninstallParameters &&
          packageName == other.packageName &&
          uninstallerType == other.uninstallerType &&
          confirmation == other.confirmation &&
          notificationData == other.notificationData &&
          uninstallVersion == other.uninstallVersion;

  @override
  int get hashCode => Object.hash(
    packageName,
    uninstallerType,
    confirmation,
    notificationData,
    uninstallVersion,
  );

  @override
  String toString() =>
      "UninstallParameters("
      "packageName: $packageName, "
      "uninstallerType: $uninstallerType, "
      "confirmation: $confirmation, "
      "notificationData: $notificationData, "
      "uninstallVersion: $uninstallVersion"
      ")";
}
