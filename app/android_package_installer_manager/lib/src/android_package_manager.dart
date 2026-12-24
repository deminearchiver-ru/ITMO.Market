import 'package:flutter/foundation.dart';

import 'android_package_installer_manager_platform.dart';
import 'models/activity_info.dart';
import 'models/application_info.dart';
import 'models/component_name.dart';
import 'models/enums.dart';
import 'models/extra_info.dart';
import 'models/feature_info.dart';
import 'models/flags.dart';
import 'models/instrumentation_info.dart';
import 'models/package_info.dart';
import 'models/permission_info.dart';
import 'models/provider_info.dart';
import 'models/service_info.dart';
import 'models/signing_info.dart';

/// Consumer-facing synchronous facade for Android's `PackageManager` API.
///
/// Almost all methods execute synchronously over JNI via
/// `androidApplicationContext` (without blocking on a `MethodChannel`), with
/// the sole exception of [requestChecksums], which is asynchronous in Android's
/// SDK.
///
/// For expensive bulk queries (such as [getInstalledPackages] or batch icon
/// encoding), callers can invoke [AndroidPackageManager] inside a background
/// Dart isolate (`Isolate.run`) after calling
/// `AndroidPackageInstallerManagerAndroid.registerWith()` once in that isolate.
@immutable
final class AndroidPackageManager {
  /// Creates an [AndroidPackageManager] handle.
  const new();

  /// Shared default instance.
  static const AndroidPackageManager instance = AndroidPackageManager();

  static AndroidPackageInstallerManagerPlatform get _platform =>
      AndroidPackageInstallerManagerPlatform.instance;

  // --- Package & Application queries ---

  /// Retrieves [PackageInfo] for an installed package, or `null` if not found.
  PackageInfo? getPackageInfo({
    required String packageName,
    PackageInfoFlags? flags,
  }) => _platform.getPackageInfo(packageName: packageName, flags: flags);

  /// Retrieves [PackageInfo] from an uninstalled APK file at
  /// [archiveFilePath], or `null` if the archive cannot be parsed.
  PackageInfo? getPackageArchiveInfo({
    required String archiveFilePath,
    PackageInfoFlags? flags,
  }) => _platform.getPackageArchiveInfo(
    archiveFilePath: archiveFilePath,
    flags: flags,
  );

  /// Returns all installed packages visible to this application.
  ///
  /// On Android 11+ (API 30+), visibility is restricted unless the host app
  /// declares `<queries>` entries or `QUERY_ALL_PACKAGES`.
  List<PackageInfo> getInstalledPackages({PackageInfoFlags? flags}) =>
      _platform.getInstalledPackages(flags: flags);

  /// Retrieves [ApplicationInfo] for an installed package, or `null` if not
  /// found.
  ApplicationInfo? getApplicationInfo({
    required String packageName,
    ApplicationInfoFlags? flags,
  }) => _platform.getApplicationInfo(packageName: packageName, flags: flags);

  /// Returns all installed applications visible to this application.
  List<ApplicationInfo> getInstalledApplications({
    ApplicationInfoFlags? flags,
  }) => _platform.getInstalledApplications(flags: flags);

  /// Returns the localized user-visible label for [packageName], or `null` if
  /// not found.
  String? getApplicationLabel({
    required String packageName,
    ApplicationInfoFlags? flags,
  }) => _platform.getApplicationLabel(packageName: packageName, flags: flags);

  // --- Drawables ---

  /// Encodes the application icon for [packageName] in [format], or returns
  /// `null` if not found.
  Uint8List? getApplicationIcon({
    required String packageName,
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) => _platform.getApplicationIcon(
    packageName: packageName,
    format: format,
    quality: quality,
  );

  /// Encodes the TV application banner for [packageName], or returns `null` if
  /// none exists or the package is not found.
  Uint8List? getApplicationBanner({
    required String packageName,
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) => _platform.getApplicationBanner(
    packageName: packageName,
    format: format,
    quality: quality,
  );

  /// Encodes Android's default activity icon.
  Uint8List? getDefaultActivityIcon({
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) => _platform.getDefaultActivityIcon(format: format, quality: quality);

  /// Encodes the icon for a specific activity [componentName], or `null` if not
  /// found.
  Uint8List? getActivityIcon({
    required ComponentName componentName,
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) => _platform.getActivityIcon(
    componentName: componentName,
    format: format,
    quality: quality,
  );

  /// Encodes the logo for a specific activity [componentName], or `null` if
  /// absent or not found.
  Uint8List? getActivityLogo({
    required ComponentName componentName,
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) => _platform.getActivityLogo(
    componentName: componentName,
    format: format,
    quality: quality,
  );

  /// Encodes the banner for a specific activity [componentName], or `null` if
  /// absent or not found.
  Uint8List? getActivityBanner({
    required ComponentName componentName,
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) => _platform.getActivityBanner(
    componentName: componentName,
    format: format,
    quality: quality,
  );

  /// Convenience selector retrieving an activity's banner, icon, or logo.
  Uint8List? getActivityDrawableResource({
    required ComponentName componentName,
    required ActivityResourceType type,
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) => switch (type) {
    .banner => getActivityBanner(
      componentName: componentName,
      format: format,
      quality: quality,
    ),
    .icon => getActivityIcon(
      componentName: componentName,
      format: format,
      quality: quality,
    ),
    .logo => getActivityLogo(
      componentName: componentName,
      format: format,
      quality: quality,
    ),
  };

  /// Checks whether [drawableBytes] matches Android's default application icon
  /// (Android 11+ / API 30+), returning `null` on older APIs or invalid input.
  bool? isDefaultApplicationIcon(Uint8List drawableBytes) =>
      _platform.isDefaultApplicationIcon(drawableBytes);

  // --- Install source, permissions & signing ---

  /// Whether the calling app is permitted to request package installations.
  bool canRequestPackageInstalls() => _platform.canRequestPackageInstalls();

  /// Returns the app's writable private Android cache directory path
  /// (`Context.getCacheDir().getAbsolutePath()`).
  String getCacheDirectoryPath() => _platform.getCacheDirectoryPath();

  /// Returns the device's supported ABIs in preference order
  /// (`Build.SUPPORTED_ABIS`).
  List<String> getSupportedAbis() => _platform.getSupportedAbis();

  /// Opens Android's system Settings screen to grant "Install unknown apps"
  /// permission for this application.
  bool openInstallUnknownAppsSettings() =>
      _platform.openInstallUnknownAppsSettings();

  /// Whether [sourcePackageName] can query [targetPackageName] (Android 13+ /
  /// API 33+, returns `false` on older APIs).
  bool canPackageQuery({
    required String sourcePackageName,
    required String targetPackageName,
  }) => _platform.canPackageQuery(
    sourcePackageName: sourcePackageName,
    targetPackageName: targetPackageName,
  );

  /// Returns [InstallSourceInfo] for [packageName] (Android 11+ / API 30+), or
  /// `null` on older APIs or if not found.
  InstallSourceInfo? getInstallSourceInfo({required String packageName}) =>
      _platform.getInstallSourceInfo(packageName: packageName);

  /// Returns the installing package name for [packageName], or `null` if
  /// unavailable.
  ///
  /// Uses `getInstallSourceInfo().installingPackageName` on Android 11+
  /// (API 30+) and `getInstallerPackageName` on API 24–29.
  String? getInstallerPackageName({required String packageName}) =>
      _platform.getInstallerPackageName(packageName: packageName);

  /// Sets the installer package name for [targetPackage] (requires caller
  /// privilege).
  void setInstallerPackageName({
    required String targetPackage,
    String? installerPackageName,
  }) => _platform.setInstallerPackageName(
    targetPackage: targetPackage,
    installerPackageName: installerPackageName,
  );

  /// Checks whether [packageName] holds [permName].
  CheckPermissionStatus checkPermission({
    required String packageName,
    required String permName,
  }) => _platform.checkPermission(packageName: packageName, permName: permName);

  /// Compares the signing certificates of [packageName1] and [packageName2].
  SignatureCheckResult checkSignatures({
    required String packageName1,
    required String packageName2,
  }) => _platform.checkSignatures(
    packageName1: packageName1,
    packageName2: packageName2,
  );

  /// Checks whether [packageName] is signed by [certificateBytes] (Android 9+ /
  /// API 28+, returns `false` on older APIs).
  bool hasSigningCertificate({
    required String packageName,
    required Uint8List certificateBytes,
    CertificateType type = .rawX509,
  }) => _platform.hasSigningCertificate(
    packageName: packageName,
    certificateBytes: certificateBytes,
    type: type,
  );

  /// Checks whether [uid] is signed by [certificateBytes] (Android 9+ /
  /// API 28+, returns `false` on older APIs).
  bool hasSigningCertificateByUid({
    required int uid,
    required Uint8List certificateBytes,
    CertificateType type = .rawX509,
  }) => _platform.hasSigningCertificateByUid(
    uid: uid,
    certificateBytes: certificateBytes,
    type: type,
  );

  /// Returns installed packages holding any of [permissions].
  List<PackageInfo> getPackagesHoldingPermissions({
    required Set<String> permissions,
    PackageInfoFlags? flags,
  }) => _platform.getPackagesHoldingPermissions(
    permissions: permissions,
    flags: flags,
  );

  /// Returns all known permission groups.
  List<PermissionGroupInfo> getAllPermissionGroups({
    PermissionGroupInfoFlags? flags,
  }) => _platform.getAllPermissionGroups(flags: flags);

  /// Retrieves [PermissionGroupInfo] for [groupName], or `null` if not found.
  PermissionGroupInfo? getPermissionGroupInfo({
    required String groupName,
    PermissionGroupInfoFlags? flags,
  }) => _platform.getPermissionGroupInfo(groupName: groupName, flags: flags);

  /// Retrieves [PermissionInfo] for [permName], or `null` if not found.
  PermissionInfo? getPermissionInfo({
    required String permName,
    PermissionInfoFlags? flags,
  }) => _platform.getPermissionInfo(permName: permName, flags: flags);

  /// Queries all permissions belonging to [permissionGroup] (or ungrouped
  /// permissions when `null`).
  List<PermissionInfo> queryPermissionsByGroup({
    String? permissionGroup,
    PermissionInfoFlags? flags,
  }) => _platform.queryPermissionsByGroup(
    permissionGroup: permissionGroup,
    flags: flags,
  );

  /// Removes a dynamically added permission.
  void removePermission(String permName) =>
      _platform.removePermission(permName);

  /// Whether [permName] is revoked by policy for [packageName].
  bool isPermissionRevokedByPolicy({
    required String packageName,
    required String permName,
  }) => _platform.isPermissionRevokedByPolicy(
    packageName: packageName,
    permName: permName,
  );

  /// Returns the localized background permission option label (Android 11+ /
  /// API 30+), or `null` on older APIs.
  String? getBackgroundPermissionOptionLabel() =>
      _platform.getBackgroundPermissionOptionLabel();

  /// Returns whitelisted restricted permissions for [packageName] (Android 10+ /
  /// API 29+), or `null` on older APIs or if not found.
  List<String>? getWhitelistedRestrictedPermissions({
    required String packageName,
    required WhitelistFlags flags,
  }) => _platform.getWhitelistedRestrictedPermissions(
    packageName: packageName,
    flags: flags,
  );

  /// Adds [permName] to the restricted permission whitelist for [packageName]
  /// (Android 10+ / API 29+).
  bool addWhitelistedRestrictedPermission({
    required String packageName,
    required String permName,
    required WhitelistFlags flags,
  }) => _platform.addWhitelistedRestrictedPermission(
    packageName: packageName,
    permName: permName,
    flags: flags,
  );

  /// Removes [permName] from the restricted permission whitelist for
  /// [packageName] (Android 10+ / API 29+).
  bool removeWhitelistedRestrictedPermission({
    required String packageName,
    required String permName,
    required WhitelistFlags flags,
  }) => _platform.removeWhitelistedRestrictedPermission(
    packageName: packageName,
    permName: permName,
    flags: flags,
  );

  /// Requests APK checksums asynchronously (Android 12+ / API 31+).
  Future<List<ApkChecksum>> requestChecksums({
    required String packageName,
    bool includeSplits = false,
    Set<ChecksumType> required = const <ChecksumType>{},
    List<Uint8List> trustedInstallerCerts = const <Uint8List>[],
    bool trustAll = false,
  }) => _platform.requestChecksums(
    packageName: packageName,
    includeSplits: includeSplits,
    required: required,
    trustedInstallerCerts: trustedInstallerCerts,
    trustAll: trustAll,
  );

  // --- Components, UIDs, features, modules & properties ---

  List<String> canonicalToCurrentPackageNames(List<String> packageNames) =>
      _platform.canonicalToCurrentPackageNames(packageNames);

  List<String> currentToCanonicalPackageNames(List<String> packageNames) =>
      _platform.currentToCanonicalPackageNames(packageNames);

  String? getNameForUid(int uid) => _platform.getNameForUid(uid);

  List<String>? getPackagesForUid(int uid) => _platform.getPackagesForUid(uid);

  int? getPackageUid({required String packageName, PackageInfoFlags? flags}) =>
      _platform.getPackageUid(packageName: packageName, flags: flags);

  List<int>? getPackageGids({
    required String packageName,
    PackageInfoFlags? flags,
  }) => _platform.getPackageGids(packageName: packageName, flags: flags);

  int? getTargetSdkVersion(String packageName) =>
      _platform.getTargetSdkVersion(packageName);

  ActivityInfo? getActivityInfo({
    required ComponentName componentName,
    ComponentInfoFlags? flags,
  }) => _platform.getActivityInfo(componentName: componentName, flags: flags);

  ActivityInfo? getReceiverInfo({
    required ComponentName componentName,
    ComponentInfoFlags? flags,
  }) => _platform.getReceiverInfo(componentName: componentName, flags: flags);

  ServiceInfo? getServiceInfo({
    required ComponentName componentName,
    ComponentInfoFlags? flags,
  }) => _platform.getServiceInfo(componentName: componentName, flags: flags);

  ProviderInfo? getProviderInfo({
    required ComponentName componentName,
    ComponentInfoFlags? flags,
  }) => _platform.getProviderInfo(componentName: componentName, flags: flags);

  List<ProviderInfo> queryContentProviders({
    required int uid,
    String? processName,
    ComponentInfoFlags? flags,
  }) => _platform.queryContentProviders(
    uid: uid,
    processName: processName,
    flags: flags,
  );

  ProviderInfo? resolveContentProvider({
    required String authority,
    ComponentInfoFlags? flags,
  }) => _platform.resolveContentProvider(authority: authority, flags: flags);

  InstrumentationInfo? getInstrumentationInfo({
    required ComponentName componentName,
    InstrumentationInfoFlags? flags,
  }) => _platform.getInstrumentationInfo(
    componentName: componentName,
    flags: flags,
  );

  List<InstrumentationInfo> queryInstrumentation({
    required String targetPackage,
    InstrumentationInfoFlags? flags,
  }) => _platform.queryInstrumentation(
    targetPackage: targetPackage,
    flags: flags,
  );

  List<FeatureInfo> getSystemAvailableFeatures() =>
      _platform.getSystemAvailableFeatures();

  List<String> getSystemSharedLibraryNames() =>
      _platform.getSystemSharedLibraryNames();

  bool hasSystemFeature({required String featureName, int? version}) =>
      _platform.hasSystemFeature(featureName: featureName, version: version);

  bool isSafeMode() => _platform.isSafeMode();

  bool? isDeviceUpgrading() => _platform.isDeviceUpgrading();

  bool? isInstantApp({String? packageName}) =>
      _platform.isInstantApp(packageName: packageName);

  bool? isPackageSuspended({String? packageName}) =>
      _platform.isPackageSuspended(packageName: packageName);

  bool? isAutoRevokeWhitelisted({String? packageName}) =>
      _platform.isAutoRevokeWhitelisted(packageName: packageName);

  bool? setAutoRevokeWhitelisted({
    required String packageName,
    required bool whitelisted,
  }) => _platform.setAutoRevokeWhitelisted(
    packageName: packageName,
    whitelisted: whitelisted,
  );

  ChangedPackages? getChangedPackages(int sequenceNumber) =>
      _platform.getChangedPackages(sequenceNumber);

  List<ModuleInfo>? getInstalledModules({InstalledModulesFlags? flags}) =>
      _platform.getInstalledModules(flags: flags);

  ModuleInfo? getModuleInfo({
    required String packageName,
    ModuleInfoFlags? flags,
  }) => _platform.getModuleInfo(packageName: packageName, flags: flags);

  PackageProperty? getProperty({
    required String propertyName,
    required String packageName,
  }) => _platform.getProperty(
    propertyName: propertyName,
    packageName: packageName,
  );

  List<PackageProperty>? queryActivityProperty(String propertyName) =>
      _platform.queryActivityProperty(propertyName);

  List<PackageProperty>? queryApplicationProperty(String propertyName) =>
      _platform.queryApplicationProperty(propertyName);

  List<PackageProperty>? queryProviderProperty(String propertyName) =>
      _platform.queryProviderProperty(propertyName);

  List<PackageProperty>? queryReceiverProperty(String propertyName) =>
      _platform.queryReceiverProperty(propertyName);

  List<PackageProperty>? queryServiceProperty(String propertyName) =>
      _platform.queryServiceProperty(propertyName);

  bool? getSyntheticAppDetailsActivityEnabled(String packageName) =>
      _platform.getSyntheticAppDetailsActivityEnabled(packageName);

  List<String>? getMimeGroup(String mimeGroup) =>
      _platform.getMimeGroup(mimeGroup);

  void setMimeGroup({
    required String mimeGroup,
    required Set<String> mimeTypes,
  }) => _platform.setMimeGroup(mimeGroup: mimeGroup, mimeTypes: mimeTypes);

  Uint8List? getInstantAppCookie() => _platform.getInstantAppCookie();

  int? getInstantAppCookieMaxBytes() => _platform.getInstantAppCookieMaxBytes();

  void clearInstantAppCookie() => _platform.clearInstantAppCookie();

  void updateInstantAppCookie(Uint8List? cookie) =>
      _platform.updateInstantAppCookie(cookie);

  Map<String, Object?>? getSuspendedPackageAppExtras() =>
      _platform.getSuspendedPackageAppExtras();

  // --- Enabled settings, launching & verification ---

  ComponentEnabledState? getApplicationEnabledSetting(String packageName) =>
      _platform.getApplicationEnabledSetting(packageName);

  void setApplicationEnabledSetting({
    required String packageName,
    required ComponentEnabledState newState,
    EnabledFlags? flags,
  }) => _platform.setApplicationEnabledSetting(
    packageName: packageName,
    newState: newState,
    flags: flags,
  );

  ComponentEnabledState? getComponentEnabledSetting(
    ComponentName componentName,
  ) => _platform.getComponentEnabledSetting(componentName);

  void setComponentEnabledSetting({
    required ComponentName componentName,
    required ComponentEnabledState newState,
    EnabledFlags? flags,
  }) => _platform.setComponentEnabledSetting(
    componentName: componentName,
    newState: newState,
    flags: flags,
  );

  void setApplicationCategoryHint({
    required String packageName,
    required int categoryHint,
  }) => _platform.setApplicationCategoryHint(
    packageName: packageName,
    categoryHint: categoryHint,
  );

  void verifyPendingInstall({
    required int id,
    required VerificationCode verificationCode,
  }) => _platform.verifyPendingInstall(
    id: id,
    verificationCode: verificationCode,
  );

  /// Launches the main launcher activity for [packageName].
  ///
  /// Returns `true` if a launch intent existed and was started, or `false` if
  /// the package has no launchable activity.
  bool openApp(String packageName) => _platform.openApp(packageName);

  /// Launches the Android TV Leanback launcher activity for [packageName].
  ///
  /// Returns `true` if a Leanback launch intent existed and was started, or
  /// `false` otherwise.
  bool launchLeanback(String packageName) =>
      _platform.launchLeanback(packageName);
}
