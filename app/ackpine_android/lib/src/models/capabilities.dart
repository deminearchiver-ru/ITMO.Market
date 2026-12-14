import 'package:flutter/foundation.dart';

import 'install_parameters.dart';
import 'uninstall_parameters.dart';

/// Support status of an Ackpine capability on the current Android version and
/// installer/uninstaller backend.
enum CapabilityStatus {
  /// The capability is supported.
  supported,

  /// The capability is not supported.
  unsupported,

  /// The capability is unreliable (for example, OEM- or condition-dependent).
  unreliable;

  /// Whether this capability is explicitly [supported].
  bool get isSupported => this == .supported;

  /// Whether this capability may be usable ([supported] or [unreliable]).
  bool get isAvailable => this != .unsupported;

  /// Whether this capability is [unsupported].
  bool get isUnavailable => this == .unsupported;
}

/// Capabilities reported by Ackpine for an [InstallerType] on the current
/// Android device (basic flavor, without plugins).
@immutable
final class InstallerCapabilities {
  /// Creates an [InstallerCapabilities] snapshot.
  const new({
    required this.installerType,
    required this.skipUserAction,
    required this.preapproval,
    required this.constraints,
    required this.requestUpdateOwnership,
    required this.packageSource,
    required this.dontKillApp,
  });

  /// The resolved [InstallerType] evaluated for these capabilities.
  final InstallerType installerType;

  /// Support for `InstallParameters.requireUserAction == false`.
  final CapabilityStatus skipUserAction;

  /// Support for [InstallPreapproval].
  final CapabilityStatus preapproval;

  /// Support for [InstallConstraints].
  final CapabilityStatus constraints;

  /// Support for `InstallParameters.requestUpdateOwnership == true`.
  final CapabilityStatus requestUpdateOwnership;

  /// Support for [PackageSource].
  final CapabilityStatus packageSource;

  /// Support for `InstallModeInheritExisting.dontKillApp == true`.
  final CapabilityStatus dontKillApp;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InstallerCapabilities &&
          installerType == other.installerType &&
          skipUserAction == other.skipUserAction &&
          preapproval == other.preapproval &&
          constraints == other.constraints &&
          requestUpdateOwnership == other.requestUpdateOwnership &&
          packageSource == other.packageSource &&
          dontKillApp == other.dontKillApp;

  @override
  int get hashCode => Object.hash(
    installerType,
    skipUserAction,
    preapproval,
    constraints,
    requestUpdateOwnership,
    packageSource,
    dontKillApp,
  );

  @override
  String toString() =>
      "InstallerCapabilities("
      "installerType: $installerType, "
      "skipUserAction: $skipUserAction, "
      "preapproval: $preapproval, "
      "constraints: $constraints, "
      "requestUpdateOwnership: $requestUpdateOwnership, "
      "packageSource: $packageSource, "
      "dontKillApp: $dontKillApp"
      ")";
}

/// Capabilities reported by Ackpine for an [UninstallerType] on the current
/// Android device (basic flavor, without plugins).
@immutable
final class UninstallerCapabilities {
  /// Creates an [UninstallerCapabilities] snapshot.
  const new({required this.uninstallerType, required this.uninstallVersion});

  /// The resolved [UninstallerType] evaluated for these capabilities.
  final UninstallerType uninstallerType;

  /// Support for targeting an exact [UninstallVersion].
  final CapabilityStatus uninstallVersion;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UninstallerCapabilities &&
          uninstallerType == other.uninstallerType &&
          uninstallVersion == other.uninstallVersion;

  @override
  int get hashCode => Object.hash(uninstallerType, uninstallVersion);

  @override
  String toString() =>
      "UninstallerCapabilities("
      "uninstallerType: $uninstallerType, "
      "uninstallVersion: $uninstallVersion"
      ")";
}
