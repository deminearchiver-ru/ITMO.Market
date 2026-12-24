import 'dart:typed_data';

import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'android_package_installer_manager_default.dart';
import 'models/activity_info.dart';
import 'models/application_info.dart';
import 'models/component_name.dart';
import 'models/enums.dart';
import 'models/extra_info.dart';
import 'models/feature_info.dart';
import 'models/flags.dart';
import 'models/installer_models.dart';
import 'models/instrumentation_info.dart';
import 'models/package_info.dart';
import 'models/permission_info.dart';
import 'models/provider_info.dart';
import 'models/service_info.dart';
import 'models/signing_info.dart';

/// Platform interface combining Android `PackageManager` and `PackageInstaller`
/// operations.
///
/// Platform-specific implementations should extend this class rather than
/// implement it, as new methods may be added in future versions.
abstract class AndroidPackageInstallerManagerPlatform
    extends PlatformInterface {
  /// Constructs an [AndroidPackageInstallerManagerPlatform].
  new() : super(token: _token);

  static final Object _token = Object();

  static AndroidPackageInstallerManagerPlatform _instance =
      AndroidPackageInstallerManagerDefault();

  /// The default instance of [AndroidPackageInstallerManagerPlatform] to use.
  ///
  /// Defaults to [AndroidPackageInstallerManagerDefault] on non-Android
  /// platforms and unregistered isolates, throwing [UnimplementedError] for all
  /// operations. On Android, Flutter automatically calls
  /// `AndroidPackageInstallerManagerAndroid.registerWith` on the root isolate.
  static AndroidPackageInstallerManagerPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends
  /// [AndroidPackageInstallerManagerPlatform] when they register themselves.
  static set instance(AndroidPackageInstallerManagerPlatform instance) {
    PlatformInterface.verify(instance, _token);
    _instance = instance;
  }

  // --- PackageInstaller API ---

  /// Installs one or more APK files (single APK or split APKs) in a single
  /// Android `PackageInstaller` session.
  Future<PackageInstallerStatus> installApks(
    List<String> apkFilePaths, {
    InstallOptions options = .defaults,
  }) {
    throw UnimplementedError("installApks() has not been implemented.");
  }

  /// Uninstalls the package identified by [packageName] using Android's
  /// `PackageInstaller.uninstall` API.
  Future<PackageInstallerStatus> uninstallPackage(String packageName) {
    throw UnimplementedError("uninstallPackage() has not been implemented.");
  }

  /// Returns the application's writable private cache directory path on Android
  /// (`Context.getCacheDir().getAbsolutePath()`).
  String getCacheDirectoryPath() {
    throw UnimplementedError(
      "getCacheDirectoryPath() has not been implemented.",
    );
  }

  /// Returns the device's supported ABIs in preference order
  /// (`Build.SUPPORTED_ABIS`).
  List<String> getSupportedAbis() {
    throw UnimplementedError("getSupportedAbis() has not been implemented.");
  }

  /// Opens Android's system Settings screen allowing the user to grant
  /// "Install unknown apps" permission to this application.
  bool openInstallUnknownAppsSettings() {
    throw UnimplementedError(
      "openInstallUnknownAppsSettings() has not been implemented.",
    );
  }

  // --- PackageManager: Package & Application queries ---

  PackageInfo? getPackageInfo({
    required String packageName,
    PackageInfoFlags? flags,
  }) {
    throw UnimplementedError("getPackageInfo() has not been implemented.");
  }

  PackageInfo? getPackageArchiveInfo({
    required String archiveFilePath,
    PackageInfoFlags? flags,
  }) {
    throw UnimplementedError(
      "getPackageArchiveInfo() has not been implemented.",
    );
  }

  List<PackageInfo> getInstalledPackages({PackageInfoFlags? flags}) {
    throw UnimplementedError(
      "getInstalledPackages() has not been implemented.",
    );
  }

  ApplicationInfo? getApplicationInfo({
    required String packageName,
    ApplicationInfoFlags? flags,
  }) {
    throw UnimplementedError("getApplicationInfo() has not been implemented.");
  }

  List<ApplicationInfo> getInstalledApplications({
    ApplicationInfoFlags? flags,
  }) {
    throw UnimplementedError(
      "getInstalledApplications() has not been implemented.",
    );
  }

  String? getApplicationLabel({
    required String packageName,
    ApplicationInfoFlags? flags,
  }) {
    throw UnimplementedError("getApplicationLabel() has not been implemented.");
  }

  // --- PackageManager: Drawables ---

  Uint8List? getApplicationIcon({
    required String packageName,
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) {
    throw UnimplementedError("getApplicationIcon() has not been implemented.");
  }

  Uint8List? getApplicationBanner({
    required String packageName,
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) {
    throw UnimplementedError(
      "getApplicationBanner() has not been implemented.",
    );
  }

  Uint8List? getDefaultActivityIcon({
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) {
    throw UnimplementedError(
      "getDefaultActivityIcon() has not been implemented.",
    );
  }

  Uint8List? getActivityIcon({
    required ComponentName componentName,
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) {
    throw UnimplementedError("getActivityIcon() has not been implemented.");
  }

  Uint8List? getActivityLogo({
    required ComponentName componentName,
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) {
    throw UnimplementedError("getActivityLogo() has not been implemented.");
  }

  Uint8List? getActivityBanner({
    required ComponentName componentName,
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) {
    throw UnimplementedError("getActivityBanner() has not been implemented.");
  }

  bool? isDefaultApplicationIcon(Uint8List drawableBytes) {
    throw UnimplementedError(
      "isDefaultApplicationIcon() has not been implemented.",
    );
  }

  // --- PackageManager: Install source, permissions & signing ---

  bool canRequestPackageInstalls() {
    throw UnimplementedError(
      "canRequestPackageInstalls() has not been implemented.",
    );
  }

  bool canPackageQuery({
    required String sourcePackageName,
    required String targetPackageName,
  }) {
    throw UnimplementedError("canPackageQuery() has not been implemented.");
  }

  InstallSourceInfo? getInstallSourceInfo({required String packageName}) {
    throw UnimplementedError(
      "getInstallSourceInfo() has not been implemented.",
    );
  }

  String? getInstallerPackageName({required String packageName}) {
    throw UnimplementedError(
      "getInstallerPackageName() has not been implemented.",
    );
  }

  void setInstallerPackageName({
    required String targetPackage,
    String? installerPackageName,
  }) {
    throw UnimplementedError(
      "setInstallerPackageName() has not been implemented.",
    );
  }

  CheckPermissionStatus checkPermission({
    required String packageName,
    required String permName,
  }) {
    throw UnimplementedError("checkPermission() has not been implemented.");
  }

  SignatureCheckResult checkSignatures({
    required String packageName1,
    required String packageName2,
  }) {
    throw UnimplementedError("checkSignatures() has not been implemented.");
  }

  bool hasSigningCertificate({
    required String packageName,
    required Uint8List certificateBytes,
    CertificateType type = .rawX509,
  }) {
    throw UnimplementedError(
      "hasSigningCertificate() has not been implemented.",
    );
  }

  bool hasSigningCertificateByUid({
    required int uid,
    required Uint8List certificateBytes,
    CertificateType type = .rawX509,
  }) {
    throw UnimplementedError(
      "hasSigningCertificateByUid() has not been implemented.",
    );
  }

  List<PackageInfo> getPackagesHoldingPermissions({
    required Set<String> permissions,
    PackageInfoFlags? flags,
  }) {
    throw UnimplementedError(
      "getPackagesHoldingPermissions() has not been implemented.",
    );
  }

  List<PermissionGroupInfo> getAllPermissionGroups({
    PermissionGroupInfoFlags? flags,
  }) {
    throw UnimplementedError(
      "getAllPermissionGroups() has not been implemented.",
    );
  }

  PermissionGroupInfo? getPermissionGroupInfo({
    required String groupName,
    PermissionGroupInfoFlags? flags,
  }) {
    throw UnimplementedError(
      "getPermissionGroupInfo() has not been implemented.",
    );
  }

  PermissionInfo? getPermissionInfo({
    required String permName,
    PermissionInfoFlags? flags,
  }) {
    throw UnimplementedError("getPermissionInfo() has not been implemented.");
  }

  List<PermissionInfo> queryPermissionsByGroup({
    String? permissionGroup,
    PermissionInfoFlags? flags,
  }) {
    throw UnimplementedError(
      "queryPermissionsByGroup() has not been implemented.",
    );
  }

  void removePermission(String permName) {
    throw UnimplementedError("removePermission() has not been implemented.");
  }

  bool isPermissionRevokedByPolicy({
    required String packageName,
    required String permName,
  }) {
    throw UnimplementedError(
      "isPermissionRevokedByPolicy() has not been implemented.",
    );
  }

  String? getBackgroundPermissionOptionLabel() {
    throw UnimplementedError(
      "getBackgroundPermissionOptionLabel() has not been implemented.",
    );
  }

  List<String>? getWhitelistedRestrictedPermissions({
    required String packageName,
    required WhitelistFlags flags,
  }) {
    throw UnimplementedError(
      "getWhitelistedRestrictedPermissions() has not been implemented.",
    );
  }

  bool addWhitelistedRestrictedPermission({
    required String packageName,
    required String permName,
    required WhitelistFlags flags,
  }) {
    throw UnimplementedError(
      "addWhitelistedRestrictedPermission() has not been implemented.",
    );
  }

  bool removeWhitelistedRestrictedPermission({
    required String packageName,
    required String permName,
    required WhitelistFlags flags,
  }) {
    throw UnimplementedError(
      "removeWhitelistedRestrictedPermission() has not been implemented.",
    );
  }

  Future<List<ApkChecksum>> requestChecksums({
    required String packageName,
    bool includeSplits = false,
    Set<ChecksumType> required = const <ChecksumType>{},
    List<Uint8List> trustedInstallerCerts = const <Uint8List>[],
    bool trustAll = false,
  }) {
    throw UnimplementedError("requestChecksums() has not been implemented.");
  }

  // --- PackageManager: Components, UIDs, features, modules & properties ---

  List<String> canonicalToCurrentPackageNames(List<String> packageNames) {
    throw UnimplementedError(
      "canonicalToCurrentPackageNames() has not been implemented.",
    );
  }

  List<String> currentToCanonicalPackageNames(List<String> packageNames) {
    throw UnimplementedError(
      "currentToCanonicalPackageNames() has not been implemented.",
    );
  }

  String? getNameForUid(int uid) {
    throw UnimplementedError("getNameForUid() has not been implemented.");
  }

  List<String>? getPackagesForUid(int uid) {
    throw UnimplementedError("getPackagesForUid() has not been implemented.");
  }

  int? getPackageUid({required String packageName, PackageInfoFlags? flags}) {
    throw UnimplementedError("getPackageUid() has not been implemented.");
  }

  List<int>? getPackageGids({
    required String packageName,
    PackageInfoFlags? flags,
  }) {
    throw UnimplementedError("getPackageGids() has not been implemented.");
  }

  int? getTargetSdkVersion(String packageName) {
    throw UnimplementedError("getTargetSdkVersion() has not been implemented.");
  }

  ActivityInfo? getActivityInfo({
    required ComponentName componentName,
    ComponentInfoFlags? flags,
  }) {
    throw UnimplementedError("getActivityInfo() has not been implemented.");
  }

  ActivityInfo? getReceiverInfo({
    required ComponentName componentName,
    ComponentInfoFlags? flags,
  }) {
    throw UnimplementedError("getReceiverInfo() has not been implemented.");
  }

  ServiceInfo? getServiceInfo({
    required ComponentName componentName,
    ComponentInfoFlags? flags,
  }) {
    throw UnimplementedError("getServiceInfo() has not been implemented.");
  }

  ProviderInfo? getProviderInfo({
    required ComponentName componentName,
    ComponentInfoFlags? flags,
  }) {
    throw UnimplementedError("getProviderInfo() has not been implemented.");
  }

  List<ProviderInfo> queryContentProviders({
    required int uid,
    String? processName,
    ComponentInfoFlags? flags,
  }) {
    throw UnimplementedError(
      "queryContentProviders() has not been implemented.",
    );
  }

  ProviderInfo? resolveContentProvider({
    required String authority,
    ComponentInfoFlags? flags,
  }) {
    throw UnimplementedError(
      "resolveContentProvider() has not been implemented.",
    );
  }

  InstrumentationInfo? getInstrumentationInfo({
    required ComponentName componentName,
    InstrumentationInfoFlags? flags,
  }) {
    throw UnimplementedError(
      "getInstrumentationInfo() has not been implemented.",
    );
  }

  List<InstrumentationInfo> queryInstrumentation({
    required String targetPackage,
    InstrumentationInfoFlags? flags,
  }) {
    throw UnimplementedError(
      "queryInstrumentation() has not been implemented.",
    );
  }

  List<FeatureInfo> getSystemAvailableFeatures() {
    throw UnimplementedError(
      "getSystemAvailableFeatures() has not been implemented.",
    );
  }

  List<String> getSystemSharedLibraryNames() {
    throw UnimplementedError(
      "getSystemSharedLibraryNames() has not been implemented.",
    );
  }

  bool hasSystemFeature({required String featureName, int? version}) {
    throw UnimplementedError("hasSystemFeature() has not been implemented.");
  }

  bool isSafeMode() {
    throw UnimplementedError("isSafeMode() has not been implemented.");
  }

  bool? isDeviceUpgrading() {
    throw UnimplementedError("isDeviceUpgrading() has not been implemented.");
  }

  bool? isInstantApp({String? packageName}) {
    throw UnimplementedError("isInstantApp() has not been implemented.");
  }

  bool? isPackageSuspended({String? packageName}) {
    throw UnimplementedError("isPackageSuspended() has not been implemented.");
  }

  bool? isAutoRevokeWhitelisted({String? packageName}) {
    throw UnimplementedError(
      "isAutoRevokeWhitelisted() has not been implemented.",
    );
  }

  bool? setAutoRevokeWhitelisted({
    required String packageName,
    required bool whitelisted,
  }) {
    throw UnimplementedError(
      "setAutoRevokeWhitelisted() has not been implemented.",
    );
  }

  ChangedPackages? getChangedPackages(int sequenceNumber) {
    throw UnimplementedError("getChangedPackages() has not been implemented.");
  }

  List<ModuleInfo>? getInstalledModules({InstalledModulesFlags? flags}) {
    throw UnimplementedError("getInstalledModules() has not been implemented.");
  }

  ModuleInfo? getModuleInfo({
    required String packageName,
    ModuleInfoFlags? flags,
  }) {
    throw UnimplementedError("getModuleInfo() has not been implemented.");
  }

  PackageProperty? getProperty({
    required String propertyName,
    required String packageName,
  }) {
    throw UnimplementedError("getProperty() has not been implemented.");
  }

  List<PackageProperty>? queryActivityProperty(String propertyName) {
    throw UnimplementedError(
      "queryActivityProperty() has not been implemented.",
    );
  }

  List<PackageProperty>? queryApplicationProperty(String propertyName) {
    throw UnimplementedError(
      "queryApplicationProperty() has not been implemented.",
    );
  }

  List<PackageProperty>? queryProviderProperty(String propertyName) {
    throw UnimplementedError(
      "queryProviderProperty() has not been implemented.",
    );
  }

  List<PackageProperty>? queryReceiverProperty(String propertyName) {
    throw UnimplementedError(
      "queryReceiverProperty() has not been implemented.",
    );
  }

  List<PackageProperty>? queryServiceProperty(String propertyName) {
    throw UnimplementedError(
      "queryServiceProperty() has not been implemented.",
    );
  }

  bool? getSyntheticAppDetailsActivityEnabled(String packageName) {
    throw UnimplementedError(
      "getSyntheticAppDetailsActivityEnabled() has not been implemented.",
    );
  }

  List<String>? getMimeGroup(String mimeGroup) {
    throw UnimplementedError("getMimeGroup() has not been implemented.");
  }

  void setMimeGroup({
    required String mimeGroup,
    required Set<String> mimeTypes,
  }) {
    throw UnimplementedError("setMimeGroup() has not been implemented.");
  }

  Uint8List? getInstantAppCookie() {
    throw UnimplementedError("getInstantAppCookie() has not been implemented.");
  }

  int? getInstantAppCookieMaxBytes() {
    throw UnimplementedError(
      "getInstantAppCookieMaxBytes() has not been implemented.",
    );
  }

  void clearInstantAppCookie() {
    throw UnimplementedError(
      "clearInstantAppCookie() has not been implemented.",
    );
  }

  void updateInstantAppCookie(Uint8List? cookie) {
    throw UnimplementedError(
      "updateInstantAppCookie() has not been implemented.",
    );
  }

  Map<String, Object?>? getSuspendedPackageAppExtras() {
    throw UnimplementedError(
      "getSuspendedPackageAppExtras() has not been implemented.",
    );
  }

  // --- PackageManager: Enabled settings, launching & verification ---

  ComponentEnabledState? getApplicationEnabledSetting(String packageName) {
    throw UnimplementedError(
      "getApplicationEnabledSetting() has not been implemented.",
    );
  }

  void setApplicationEnabledSetting({
    required String packageName,
    required ComponentEnabledState newState,
    EnabledFlags? flags,
  }) {
    throw UnimplementedError(
      "setApplicationEnabledSetting() has not been implemented.",
    );
  }

  ComponentEnabledState? getComponentEnabledSetting(
    ComponentName componentName,
  ) {
    throw UnimplementedError(
      "getComponentEnabledSetting() has not been implemented.",
    );
  }

  void setComponentEnabledSetting({
    required ComponentName componentName,
    required ComponentEnabledState newState,
    EnabledFlags? flags,
  }) {
    throw UnimplementedError(
      "setComponentEnabledSetting() has not been implemented.",
    );
  }

  void setApplicationCategoryHint({
    required String packageName,
    required int categoryHint,
  }) {
    throw UnimplementedError(
      "setApplicationCategoryHint() has not been implemented.",
    );
  }

  void verifyPendingInstall({
    required int id,
    required VerificationCode verificationCode,
  }) {
    throw UnimplementedError(
      "verifyPendingInstall() has not been implemented.",
    );
  }

  bool openApp(String packageName) {
    throw UnimplementedError("openApp() has not been implemented.");
  }

  bool launchLeanback(String packageName) {
    throw UnimplementedError("launchLeanback() has not been implemented.");
  }
}
