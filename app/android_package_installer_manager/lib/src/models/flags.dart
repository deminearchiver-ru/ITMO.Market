import 'package:flutter/foundation.dart';

import 'enums.dart';

/// Individual `PackageManager` query and modifier bitmask flags.
enum PMFlag {
  getActivities,
  getReceivers,
  getServices,
  getProviders,
  getInstrumentation,
  getResolvedFilter,
  getMetaData,
  getGids,
  getSharedLibraryFiles,
  getUriPermissionPatterns,
  getPermissions,
  getConfigurations,
  getSigningCertificates,
  getAttributions,

  matchUninstalledPackages,
  matchDisabledComponents,
  matchDisabledUntilUsedComponents,
  matchDefaultOnly,
  matchAll,
  matchDirectBootUnaware,
  matchDirectBootAware,
  matchSystemOnly,
  matchFactoryOnly,
  matchAnyUser,
  matchKnownPackages,
  matchInstant,
  matchVisibleToInstantAppOnly,
  matchExplicitlyVisibleOnly,
  matchStaticSharedLibraries,
  matchDirectBootAuto,
  matchHiddenUntilInstalledComponents,
  matchApex,

  skipCurrentProfile,
  onlyIfNoMatchFound,
  moduleApexName,

  // Enabled flags
  doNotKillApp,
  synchronous,
}

const Map<PMFlag, int> _flagBits = <PMFlag, int>{
  .getActivities: 0x00000001,
  .getReceivers: 0x00000002,
  .getServices: 0x00000004,
  .getProviders: 0x00000008,
  .getInstrumentation: 0x00000010,
  .getResolvedFilter: 0x00000040,
  .getMetaData: 0x00000080,
  .getGids: 0x00000100,
  .matchDisabledComponents: 0x00000200,
  .getSharedLibraryFiles: 0x00000400,
  .getUriPermissionPatterns: 0x00000800,
  .getPermissions: 0x00001000,
  .matchUninstalledPackages: 0x00002000,
  .getConfigurations: 0x00004000,
  .matchDisabledUntilUsedComponents: 0x00008000,
  .matchDefaultOnly: 0x00010000,
  .matchAll: 0x00020000,
  .matchDirectBootUnaware: 0x00040000,
  .matchDirectBootAware: 0x00080000,
  .matchSystemOnly: 0x00100000,
  .matchFactoryOnly: 0x00200000,
  .matchAnyUser: 0x00400000,
  .matchKnownPackages: 0x00002000 | 0x00400000,
  .matchInstant: 0x00800000,
  .matchVisibleToInstantAppOnly: 0x01000000,
  .matchExplicitlyVisibleOnly: 0x02000000,
  .matchStaticSharedLibraries: 0x04000000,
  .getSigningCertificates: 0x08000000,
  .matchDirectBootAuto: 0x10000000,
  .matchHiddenUntilInstalledComponents: 0x20000000,
  .matchApex: 0x40000000,
  // Unsigned 32-bit bit 31 (2147483648). Passed as 64-bit jlong across JNI so
  // API 33+ PackageManager.*Flags.of(Long) never suffers 32-bit sign extension.
  .getAttributions: 0x80000000,

  .skipCurrentProfile: 0x00000002,
  .onlyIfNoMatchFound: 0x00000004,
  .moduleApexName: 0x00000001,

  .doNotKillApp: 0x00000001,
  .synchronous: 0x00000002,
};

@immutable
abstract base class FlagsProvider {
  new _(Set<PMFlag> flagSet) : flagSet = Set.unmodifiable(flagSet);

  /// The validated set of active [PMFlag] values.
  final Set<PMFlag> flagSet;

  /// Combined 64-bit bitmask representation of [flagSet].
  int get flags => flagSet.fold(0, (acc, flag) {
    final bit = _flagBits[flag];
    return bit != null ? acc | bit : acc;
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other.runtimeType == runtimeType &&
          other is FlagsProvider &&
          setEquals(flagSet, other.flagSet);

  @override
  int get hashCode =>
      Object.hash(runtimeType, Object.hashAllUnordered(flagSet));

  @override
  String toString() => "$runtimeType($flagSet)";
}

/// Flags accepted by `getPackageInfo`, `getInstalledPackages`,
/// `getPackageArchiveInfo`, `getPackageUid`, `getPackageGids`, and
/// `getPackagesHoldingPermissions`.
final class PackageInfoFlags extends FlagsProvider {
  new(Set<PMFlag> flags) : super._(flags.intersection(_availableFlags));

  static const Set<PMFlag> _availableFlags = <PMFlag>{
    .getActivities,
    .getConfigurations,
    .getGids,
    .getInstrumentation,
    .getMetaData,
    .getPermissions,
    .getProviders,
    .getReceivers,
    .getServices,
    .getSharedLibraryFiles,
    .getSigningCertificates,
    .getUriPermissionPatterns,
    .matchUninstalledPackages,
    .matchDisabledComponents,
    .matchDisabledUntilUsedComponents,
    .matchSystemOnly,
    .matchFactoryOnly,
    .matchDirectBootAuto,
    .matchInstant,
    .matchApex,
    .matchHiddenUntilInstalledComponents,
    .getAttributions,
  };
}

/// Flags accepted by `getApplicationInfo`, `getInstalledApplications`, and
/// `getApplicationLabel`.
final class ApplicationInfoFlags extends FlagsProvider {
  new(Set<PMFlag> flags) : super._(flags.intersection(_availableFlags));

  static const Set<PMFlag> _availableFlags = <PMFlag>{
    .getMetaData,
    .getSharedLibraryFiles,
    .matchAll,
    .matchDirectBootAuto,
    .matchDisabledComponents,
    .matchDisabledUntilUsedComponents,
    .matchInstant,
    .matchStaticSharedLibraries,
    .matchHiddenUntilInstalledComponents,
    .matchApex,
    .matchUninstalledPackages,
    .matchSystemOnly,
    .matchFactoryOnly,
  };
}

/// Flags accepted by `getActivityInfo`, `getReceiverInfo`, `getServiceInfo`,
/// `getProviderInfo`, `queryContentProviders`, and `resolveContentProvider`.
final class ComponentInfoFlags extends FlagsProvider {
  new(Set<PMFlag> flags) : super._(flags.intersection(_availableFlags));

  static const Set<PMFlag> _availableFlags = <PMFlag>{
    .getMetaData,
    .getSharedLibraryFiles,
    .matchAll,
    .matchDirectBootAuto,
    .matchDefaultOnly,
    .matchDisabledComponents,
    .matchDisabledUntilUsedComponents,
    .matchDirectBootAware,
    .matchDirectBootUnaware,
    .matchSystemOnly,
    .matchUninstalledPackages,
    .matchInstant,
    .matchStaticSharedLibraries,
  };
}

/// Flags accepted by `getInstalledModules`.
final class InstalledModulesFlags extends FlagsProvider {
  new({bool matchAll = true}) : super._({if (matchAll) .matchAll});
}

/// Flags accepted by `getPermissionInfo` and `queryPermissionsByGroup`.
final class PermissionInfoFlags extends FlagsProvider {
  new({bool provideMetaData = true})
    : super._({if (provideMetaData) .getMetaData});
}

/// Flags accepted by `getAllPermissionGroups` and `getPermissionGroupInfo`.
final class PermissionGroupInfoFlags extends FlagsProvider {
  new({bool provideMetaData = true})
    : super._({if (provideMetaData) .getMetaData});
}

/// Flags accepted by `getInstrumentationInfo` and `queryInstrumentation`.
final class InstrumentationInfoFlags extends FlagsProvider {
  new({bool provideMetaData = true})
    : super._({if (provideMetaData) .getMetaData});
}

/// Flags accepted by `getModuleInfo`.
final class ModuleInfoFlags extends FlagsProvider {
  new({bool provideApexName = false})
    : super._({if (provideApexName) .moduleApexName});
}

/// Flags accepted by `setApplicationEnabledSetting` and
/// `setComponentEnabledSetting`.
final class EnabledFlags extends FlagsProvider {
  new(Set<PMFlag> flags) : super._(flags.intersection(_availableFlags));

  static const Set<PMFlag> _availableFlags = <PMFlag>{
    .doNotKillApp,
    .synchronous,
  };
}

/// Bitmask helper for restricted-permission whitelist flags.
@immutable
final class WhitelistFlags {
  new(Set<PermissionWhitelistFlag> flagSet)
    : flagSet = Set.unmodifiable(flagSet);

  /// Active restricted-permission whitelist flags.
  final Set<PermissionWhitelistFlag> flagSet;

  /// Combined integer bitmask.
  int get flags => flagSet.fold(0, (acc, flag) => acc | flag.bit);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WhitelistFlags && setEquals(flagSet, other.flagSet);

  @override
  int get hashCode => Object.hashAllUnordered(flagSet);

  @override
  String toString() => "WhitelistFlags($flagSet)";
}
