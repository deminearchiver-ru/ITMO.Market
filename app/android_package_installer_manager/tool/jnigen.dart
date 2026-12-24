import 'dart:io';

import 'package:jnigen/jnigen.dart';

const _packagePrefix =
    "ru.deminearchiver.itmo_market.android_package_installer_manager";

const _pluginClass = "$_packagePrefix.AndroidPackagePlugin";
const _installResultCallbackClass = "$_packagePrefix.InstallResultCallback";
const _checksumsCallbackClass = "$_packagePrefix.ChecksumsCallback";

const _allowedClasses = <String>{
  _pluginClass,
  _installResultCallbackClass,
  _checksumsCallbackClass,
};

const _allowedMethods = <String>{
  // PackageInstaller
  "installApks",
  "uninstallPackage",
  // Device environment & settings
  "getCacheDirectoryPath",
  "getSupportedAbis",
  "openInstallUnknownAppsSettings",
  // PackageManager: queries
  "getPackageInfoJson",
  "getPackageArchiveInfoJson",
  "getInstalledPackagesJson",
  "getApplicationInfoJson",
  "getInstalledApplicationsJson",
  "getApplicationLabel",
  // PackageManager: drawables
  "getApplicationIcon",
  "getApplicationBanner",
  "getDefaultActivityIcon",
  "getActivityIcon",
  "getActivityLogo",
  "getActivityBanner",
  "isDefaultApplicationIcon",
  // PackageManager: install source, permissions & signing
  "canRequestPackageInstalls",
  "canPackageQuery",
  "getInstallSourceInfoJson",
  "getInstallerPackageName",
  "setInstallerPackageName",
  "checkPermission",
  "checkSignatures",
  "hasSigningCertificate",
  "hasSigningCertificateByUid",
  "getPackagesHoldingPermissionsJson",
  "getAllPermissionGroupsJson",
  "getPermissionGroupInfoJson",
  "getPermissionInfoJson",
  "queryPermissionsByGroupJson",
  "removePermission",
  "isPermissionRevokedByPolicy",
  "getBackgroundPermissionOptionLabel",
  "getWhitelistedRestrictedPermissions",
  "addWhitelistedRestrictedPermission",
  "removeWhitelistedRestrictedPermission",
  "requestChecksums",
  // PackageManager: components, UIDs, features, modules & properties
  "canonicalToCurrentPackageNames",
  "currentToCanonicalPackageNames",
  "getNameForUid",
  "getPackagesForUid",
  "getPackageUid",
  "getPackageGids",
  "getTargetSdkVersion",
  "getActivityInfoJson",
  "getReceiverInfoJson",
  "getServiceInfoJson",
  "getProviderInfoJson",
  "queryContentProvidersJson",
  "resolveContentProviderJson",
  "getInstrumentationInfoJson",
  "queryInstrumentationJson",
  "getSystemAvailableFeaturesJson",
  "getSystemSharedLibraryNames",
  "hasSystemFeature",
  "isSafeMode",
  "isDeviceUpgrading",
  "isInstantApp",
  "isPackageSuspended",
  "isAutoRevokeWhitelisted",
  "setAutoRevokeWhitelisted",
  "getChangedPackagesJson",
  "getInstalledModulesJson",
  "getModuleInfoJson",
  "getPropertyJson",
  "queryActivityPropertyJson",
  "queryApplicationPropertyJson",
  "queryProviderPropertyJson",
  "queryReceiverPropertyJson",
  "queryServicePropertyJson",
  "getSyntheticAppDetailsActivityEnabled",
  "getMimeGroup",
  "setMimeGroup",
  "getInstantAppCookie",
  "getInstantAppCookieMaxBytes",
  "clearInstantAppCookie",
  "updateInstantAppCookie",
  "getSuspendedPackageAppExtrasJson",
  // PackageManager: enabled state, launching & verification
  "getApplicationEnabledSetting",
  "setApplicationEnabledSetting",
  "getComponentEnabledSetting",
  "setComponentEnabledSetting",
  "setApplicationCategoryHint",
  "verifyPendingInstall",
  "openApp",
  "launchLeanback",
  // InstallResultCallback
  "onResult",
  // ChecksumsCallback
  "onSuccess",
  "onError",
};

Future<void> main(List<String> args) async {
  final packageRoot = Platform.script.resolve("../");
  Directory.current = packageRoot.toFilePath();

  await JniGenerator(
    input: Input(
      classes: _allowedClasses.toList(growable: false),
      backend: SummarizerBackend.asm,
      androidSdk: AndroidSdk(
        addGradleDeps: true,
        androidExample: packageRoot.resolve("example/"),
      ),
    ),
    output: Output(
      dart: DartOutput(
        path: packageRoot.resolve(
          "lib/src/android_package_installer_manager_bindings.g.dart",
        ),
        structure: OutputStructure.singleFile,
      ),
      preamble: "// coverage:ignore-file\n// ignore_for_file: type=lint",
      generateStubs: false,
    ),
    visitors: [
      Visitor(
        classDecl: (node) {
          if (!_allowedClasses.contains(node.binaryName)) {
            node.isIncluded = false;
          }
        },
        method: (node) {
          if (!_allowedMethods.contains(node.originalName)) {
            node.isIncluded = false;
          }
        },
        field: (node) {
          node.isIncluded = false;
        },
      ),
    ],
  ).generate();
}
