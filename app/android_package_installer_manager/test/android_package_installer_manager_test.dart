import 'dart:convert';
import 'dart:typed_data';

import 'package:android_package_installer_manager/android_package_installer_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _InvalidPlatform implements AndroidPackageInstallerManagerPlatform {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakePlatform extends AndroidPackageInstallerManagerPlatform
    with MockPlatformInterfaceMixin {
  List<String>? lastInstallPaths;
  InstallOptions? lastInstallOptions;
  String? lastUninstalledPackage;
  PackageInstallerStatus nextInstallStatus = .success;
  PackageInstallerStatus nextUninstallStatus = .success;
  String cacheDirectoryPath = "/data/user/0/ru.liskov.vending/cache";
  List<String> supportedAbis = const ["arm64-v8a", "armeabi-v7a"];
  bool nextOpenSettingsResult = true;

  String? lastPackageName;
  PackageInfoFlags? lastPackageFlags;
  ComponentName? lastComponentName;
  BitmapCompressFormat? lastCompressFormat;
  int? lastQuality;
  String? lastOpenedPackage;
  String? lastLeanbackPackage;
  bool nextOpenResult = true;
  bool nextCanRequestInstalls = true;

  PackageInfo? nextPackageInfo;
  Uint8List? nextDrawableBytes;
  List<ApkChecksum> nextChecksums = const <ApkChecksum>[];

  @override
  Future<PackageInstallerStatus> installApks(
    List<String> apkFilePaths, {
    InstallOptions options = .defaults,
  }) async {
    lastInstallPaths = apkFilePaths;
    lastInstallOptions = options;
    return nextInstallStatus;
  }

  @override
  Future<PackageInstallerStatus> uninstallPackage(String packageName) async {
    lastUninstalledPackage = packageName;
    return nextUninstallStatus;
  }

  @override
  String getCacheDirectoryPath() => cacheDirectoryPath;

  @override
  List<String> getSupportedAbis() => supportedAbis;

  @override
  bool openInstallUnknownAppsSettings() => nextOpenSettingsResult;

  @override
  PackageInfo? getPackageInfo({
    required String packageName,
    PackageInfoFlags? flags,
  }) {
    lastPackageName = packageName;
    lastPackageFlags = flags;
    return nextPackageInfo;
  }

  @override
  Uint8List? getActivityIcon({
    required ComponentName componentName,
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) {
    lastComponentName = componentName;
    lastCompressFormat = format;
    lastQuality = quality;
    return nextDrawableBytes;
  }

  @override
  Uint8List? getActivityLogo({
    required ComponentName componentName,
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) {
    lastComponentName = componentName;
    lastCompressFormat = format;
    lastQuality = quality;
    return nextDrawableBytes;
  }

  @override
  Uint8List? getActivityBanner({
    required ComponentName componentName,
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) {
    lastComponentName = componentName;
    lastCompressFormat = format;
    lastQuality = quality;
    return nextDrawableBytes;
  }

  @override
  bool canRequestPackageInstalls() => nextCanRequestInstalls;

  @override
  Future<List<ApkChecksum>> requestChecksums({
    required String packageName,
    bool includeSplits = false,
    Set<ChecksumType> required = const <ChecksumType>{},
    List<Uint8List> trustedInstallerCerts = const <Uint8List>[],
    bool trustAll = false,
  }) async {
    lastPackageName = packageName;
    return nextChecksums;
  }

  @override
  bool openApp(String packageName) {
    lastOpenedPackage = packageName;
    return nextOpenResult;
  }

  @override
  bool launchLeanback(String packageName) {
    lastLeanbackPackage = packageName;
    return nextOpenResult;
  }
}

void main() {
  final initialPlatform = AndroidPackageInstallerManagerPlatform.instance;

  tearDown(() {
    AndroidPackageInstallerManagerPlatform.instance = initialPlatform;
  });

  group("PlatformInterface & default fallback", () {
    test("defaults to AndroidPackageInstallerManagerDefault", () {
      expect(
        AndroidPackageInstallerManagerPlatform.instance,
        isA<AndroidPackageInstallerManagerDefault>(),
      );
    });

    test("default implementation throws UnimplementedError", () {
      final platform = AndroidPackageInstallerManagerDefault();
      const component = ComponentName("com.example", "com.example.Main");
      final bytes = Uint8List.fromList([1, 2, 3]);
      final wlFlags = WhitelistFlags(const {.installer});

      expect(() => platform.installApks(["/a.apk"]), throwsUnimplementedError);
      expect(
        () => platform.uninstallPackage("com.example"),
        throwsUnimplementedError,
      );
      expect(platform.getCacheDirectoryPath, throwsUnimplementedError);
      expect(platform.getSupportedAbis, throwsUnimplementedError);
      expect(platform.openInstallUnknownAppsSettings, throwsUnimplementedError);
      expect(
        () => platform.getPackageInfo(packageName: "com.example"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.getPackageArchiveInfo(archiveFilePath: "/a.apk"),
        throwsUnimplementedError,
      );
      expect(platform.getInstalledPackages, throwsUnimplementedError);
      expect(
        () => platform.getApplicationInfo(packageName: "com.example"),
        throwsUnimplementedError,
      );
      expect(platform.getInstalledApplications, throwsUnimplementedError);
      expect(
        () => platform.getApplicationLabel(packageName: "com.example"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.getApplicationIcon(packageName: "com.example"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.getApplicationBanner(packageName: "com.example"),
        throwsUnimplementedError,
      );
      expect(platform.getDefaultActivityIcon, throwsUnimplementedError);
      expect(
        () => platform.getActivityIcon(componentName: component),
        throwsUnimplementedError,
      );
      expect(
        () => platform.getActivityLogo(componentName: component),
        throwsUnimplementedError,
      );
      expect(
        () => platform.getActivityBanner(componentName: component),
        throwsUnimplementedError,
      );
      expect(
        () => platform.isDefaultApplicationIcon(bytes),
        throwsUnimplementedError,
      );
      expect(platform.canRequestPackageInstalls, throwsUnimplementedError);
      expect(
        () => platform.canPackageQuery(
          sourcePackageName: "a",
          targetPackageName: "b",
        ),
        throwsUnimplementedError,
      );
      expect(
        () => platform.getInstallSourceInfo(packageName: "com.example"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.getInstallerPackageName(packageName: "com.example"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.setInstallerPackageName(targetPackage: "com.example"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.checkPermission(packageName: "a", permName: "p"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.checkSignatures(packageName1: "a", packageName2: "b"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.hasSigningCertificate(
          packageName: "a",
          certificateBytes: bytes,
        ),
        throwsUnimplementedError,
      );
      expect(
        () => platform.hasSigningCertificateByUid(
          uid: 1000,
          certificateBytes: bytes,
        ),
        throwsUnimplementedError,
      );
      expect(
        () => platform.getPackagesHoldingPermissions(permissions: const {"p"}),
        throwsUnimplementedError,
      );
      expect(platform.getAllPermissionGroups, throwsUnimplementedError);
      expect(
        () => platform.getPermissionGroupInfo(groupName: "g"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.getPermissionInfo(permName: "p"),
        throwsUnimplementedError,
      );
      expect(platform.queryPermissionsByGroup, throwsUnimplementedError);
      expect(() => platform.removePermission("p"), throwsUnimplementedError);
      expect(
        () => platform.isPermissionRevokedByPolicy(
          packageName: "a",
          permName: "p",
        ),
        throwsUnimplementedError,
      );
      expect(
        platform.getBackgroundPermissionOptionLabel,
        throwsUnimplementedError,
      );
      expect(
        () => platform.getWhitelistedRestrictedPermissions(
          packageName: "a",
          flags: wlFlags,
        ),
        throwsUnimplementedError,
      );
      expect(
        () => platform.addWhitelistedRestrictedPermission(
          packageName: "a",
          permName: "p",
          flags: wlFlags,
        ),
        throwsUnimplementedError,
      );
      expect(
        () => platform.removeWhitelistedRestrictedPermission(
          packageName: "a",
          permName: "p",
          flags: wlFlags,
        ),
        throwsUnimplementedError,
      );
      expect(
        () => platform.requestChecksums(packageName: "a"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.canonicalToCurrentPackageNames(const ["a"]),
        throwsUnimplementedError,
      );
      expect(
        () => platform.currentToCanonicalPackageNames(const ["a"]),
        throwsUnimplementedError,
      );
      expect(() => platform.getNameForUid(1000), throwsUnimplementedError);
      expect(() => platform.getPackagesForUid(1000), throwsUnimplementedError);
      expect(
        () => platform.getPackageUid(packageName: "a"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.getPackageGids(packageName: "a"),
        throwsUnimplementedError,
      );
      expect(() => platform.getTargetSdkVersion("a"), throwsUnimplementedError);
      expect(
        () => platform.getActivityInfo(componentName: component),
        throwsUnimplementedError,
      );
      expect(
        () => platform.getReceiverInfo(componentName: component),
        throwsUnimplementedError,
      );
      expect(
        () => platform.getServiceInfo(componentName: component),
        throwsUnimplementedError,
      );
      expect(
        () => platform.getProviderInfo(componentName: component),
        throwsUnimplementedError,
      );
      expect(
        () => platform.queryContentProviders(uid: 1000),
        throwsUnimplementedError,
      );
      expect(
        () => platform.resolveContentProvider(authority: "auth"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.getInstrumentationInfo(componentName: component),
        throwsUnimplementedError,
      );
      expect(
        () => platform.queryInstrumentation(targetPackage: "a"),
        throwsUnimplementedError,
      );
      expect(platform.getSystemAvailableFeatures, throwsUnimplementedError);
      expect(platform.getSystemSharedLibraryNames, throwsUnimplementedError);
      expect(
        () => platform.hasSystemFeature(featureName: "f"),
        throwsUnimplementedError,
      );
      expect(platform.isSafeMode, throwsUnimplementedError);
      expect(platform.isDeviceUpgrading, throwsUnimplementedError);
      expect(platform.isInstantApp, throwsUnimplementedError);
      expect(platform.isPackageSuspended, throwsUnimplementedError);
      expect(platform.isAutoRevokeWhitelisted, throwsUnimplementedError);
      expect(
        () => platform.setAutoRevokeWhitelisted(
          packageName: "a",
          whitelisted: true,
        ),
        throwsUnimplementedError,
      );
      expect(() => platform.getChangedPackages(0), throwsUnimplementedError);
      expect(platform.getInstalledModules, throwsUnimplementedError);
      expect(
        () => platform.getModuleInfo(packageName: "a"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.getProperty(propertyName: "p", packageName: "a"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.queryActivityProperty("p"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.queryApplicationProperty("p"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.queryProviderProperty("p"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.queryReceiverProperty("p"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.queryServiceProperty("p"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.getSyntheticAppDetailsActivityEnabled("a"),
        throwsUnimplementedError,
      );
      expect(() => platform.getMimeGroup("m"), throwsUnimplementedError);
      expect(
        () => platform.setMimeGroup(mimeGroup: "m", mimeTypes: const {}),
        throwsUnimplementedError,
      );
      expect(platform.getInstantAppCookie, throwsUnimplementedError);
      expect(platform.getInstantAppCookieMaxBytes, throwsUnimplementedError);
      expect(platform.clearInstantAppCookie, throwsUnimplementedError);
      expect(
        () => platform.updateInstantAppCookie(null),
        throwsUnimplementedError,
      );
      expect(platform.getSuspendedPackageAppExtras, throwsUnimplementedError);
      expect(
        () => platform.getApplicationEnabledSetting("a"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.setApplicationEnabledSetting(
          packageName: "a",
          newState: .stateEnabled,
        ),
        throwsUnimplementedError,
      );
      expect(
        () => platform.getComponentEnabledSetting(component),
        throwsUnimplementedError,
      );
      expect(
        () => platform.setComponentEnabledSetting(
          componentName: component,
          newState: .stateDisabled,
        ),
        throwsUnimplementedError,
      );
      expect(
        () => platform.setApplicationCategoryHint(
          packageName: "a",
          categoryHint: 0,
        ),
        throwsUnimplementedError,
      );
      expect(
        () => platform.verifyPendingInstall(id: 1, verificationCode: .allow),
        throwsUnimplementedError,
      );
      expect(() => platform.openApp("a"), throwsUnimplementedError);
      expect(() => platform.launchLeanback("a"), throwsUnimplementedError);
    });

    test("verifies PlatformInterface token", () {
      expect(
        () => AndroidPackageInstallerManagerPlatform.instance =
            _InvalidPlatform(),
        throwsA(isA<AssertionError>()),
      );

      final fake = _FakePlatform();
      AndroidPackageInstallerManagerPlatform.instance = fake;
      expect(AndroidPackageInstallerManagerPlatform.instance, same(fake));
    });
  });

  group("AndroidPackageInstaller facade", () {
    late _FakePlatform fake;

    setUp(() {
      fake = _FakePlatform();
      AndroidPackageInstallerManagerPlatform.instance = fake;
    });

    test(
      "installApk delegates single trimmed path with upstream defaults",
      () async {
        fake.nextInstallStatus = .success;
        final status = await AndroidPackageInstaller.instance.installApk(
          apkFilePath: "  /data/local/app.apk  ",
        );

        expect(status, PackageInstallerStatus.success);
        expect(status.isSuccess, isTrue);
        expect(fake.lastInstallPaths, ["/data/local/app.apk"]);
        expect(fake.lastInstallOptions, InstallOptions.defaults);
        expect(
          fake.lastInstallOptions!.installMode,
          InstallSessionMode.fullInstall,
        );
        expect(fake.lastInstallOptions!.installReason, InstallReason.user);
        expect(fake.lastInstallOptions!.requireUserAction, isFalse);
        expect(fake.lastInstallOptions!.packageSource, PackageSource.store);
        expect(fake.lastInstallOptions!.requestUpdateOwnership, isTrue);
      },
    );

    test(
      "installApks forwards split APK list and rejects empty lists",
      () async {
        final invalid = await AndroidPackageInstaller.instance.installApks(
          apkFilePaths: const ["", "   "],
        );
        expect(invalid, PackageInstallerStatus.failureInvalid);
        expect(fake.lastInstallPaths, isNull);

        fake.nextInstallStatus = .failureAborted;
        const customOptions = InstallOptions(
          installMode: .inheritExisting,
          requireUserAction: true,
          packageSource: .downloadedFile,
          requestUpdateOwnership: false,
          appPackageName: "com.example.split",
          dontKillApp: true,
        );
        final status = await AndroidPackageInstaller.instance.installApks(
          apkFilePaths: const ["/base.apk", "/split_arm64.apk"],
          options: customOptions,
        );
        expect(status, PackageInstallerStatus.failureAborted);
        expect(fake.lastInstallPaths, ["/base.apk", "/split_arm64.apk"]);
        expect(fake.lastInstallOptions, customOptions);

        expect(
          await AndroidPackageInstaller.instance.uninstallPackage(
            packageName: "   ",
          ),
          PackageInstallerStatus.failureInvalid,
        );
        expect(fake.lastUninstalledPackage, isNull);

        fake.nextUninstallStatus = .success;
        expect(
          await AndroidPackageInstaller.instance.uninstallPackage(
            packageName: " com.example.split ",
          ),
          PackageInstallerStatus.success,
        );
        expect(fake.lastUninstalledPackage, "com.example.split");
      },
    );

    test("PackageInstallerStatus.fromCode maps all Android codes including timeout", () {
      expect(
        PackageInstallerStatus.fromCode(0),
        PackageInstallerStatus.success,
      );
      expect(
        PackageInstallerStatus.fromCode(1),
        PackageInstallerStatus.failure,
      );
      expect(
        PackageInstallerStatus.fromCode(2),
        PackageInstallerStatus.failureBlocked,
      );
      expect(
        PackageInstallerStatus.fromCode(3),
        PackageInstallerStatus.failureAborted,
      );
      expect(
        PackageInstallerStatus.fromCode(4),
        PackageInstallerStatus.failureInvalid,
      );
      expect(
        PackageInstallerStatus.fromCode(5),
        PackageInstallerStatus.failureConflict,
      );
      expect(
        PackageInstallerStatus.fromCode(6),
        PackageInstallerStatus.failureStorage,
      );
      expect(
        PackageInstallerStatus.fromCode(7),
        PackageInstallerStatus.failureIncompatible,
      );
      expect(
        PackageInstallerStatus.fromCode(8),
        PackageInstallerStatus.failureTimeout,
      );
      expect(
        PackageInstallerStatus.fromCode(-2),
        PackageInstallerStatus.unknown,
      );
      expect(
        PackageInstallerStatus.fromCode(99),
        PackageInstallerStatus.unknown,
      );
    });
  });

  group("AndroidPackageManager facade & flags", () {
    late _FakePlatform fake;

    setUp(() {
      fake = _FakePlatform();
      AndroidPackageInstallerManagerPlatform.instance = fake;
    });

    test(
      "preserves unsigned 32-bit flag 0x80000000 for 64-bit JNI transfer",
      () {
        final flags = PackageInfoFlags(const {
          .getActivities,
          .getSigningCertificates,
          .getAttributions,
          .doNotKillApp, // filtered out because not valid for PackageInfoFlags
        });
        expect(flags.flagSet.contains(PMFlag.doNotKillApp), isFalse);
        expect(flags.flags, 0x00000001 | 0x08000000 | 0x80000000);
        expect(flags.flags > 0, isTrue);
      },
    );

    test("delegates PackageManager calls synchronously", () async {
      const pm = AndroidPackageManager.instance;
      const expected = PackageInfo(
        packageName: "ru.liskov.vending",
        versionName: "1.0.0",
        versionCode: 10,
        longVersionCode: 10,
        installLocation: .auto,
      );
      fake.nextPackageInfo = expected;

      final info = pm.getPackageInfo(
        packageName: "ru.liskov.vending",
        flags: PackageInfoFlags(const {.getPermissions}),
      );
      expect(info, same(expected));
      expect(fake.lastPackageName, "ru.liskov.vending");
      expect(fake.lastPackageFlags?.flags, 0x00001000);

      expect(pm.canRequestPackageInstalls(), isTrue);
      expect(
        pm.getCacheDirectoryPath(),
        "/data/user/0/ru.liskov.vending/cache",
      );
      expect(pm.getSupportedAbis(), const ["arm64-v8a", "armeabi-v7a"]);
      expect(pm.openInstallUnknownAppsSettings(), isTrue);
      expect(pm.openApp("ru.liskov.vending"), isTrue);
      expect(fake.lastOpenedPackage, "ru.liskov.vending");
      expect(pm.launchLeanback("ru.liskov.vending"), isTrue);
      expect(fake.lastLeanbackPackage, "ru.liskov.vending");

      const comp = ComponentName("ru.liskov.vending", ".MainActivity");
      fake.nextDrawableBytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]);
      final icon = pm.getActivityDrawableResource(
        componentName: comp,
        type: .icon,
        format: .webpLossless,
        quality: 85,
      );
      expect(icon, fake.nextDrawableBytes);
      expect(fake.lastComponentName, comp);
      expect(fake.lastCompressFormat, BitmapCompressFormat.webpLossless);
      expect(fake.lastQuality, 85);

      fake.nextChecksums = [
        ApkChecksum(
          typeCode: ChecksumType.wholeSha256.bit,
          checksumType: .wholeSha256,
          value: Uint8List.fromList([1, 2, 3, 4]),
        ),
      ];
      final checksums = await pm.requestChecksums(
        packageName: "ru.liskov.vending",
        required: const {.wholeSha256},
      );
      expect(checksums, hasLength(1));
      expect(checksums.first.checksumType, ChecksumType.wholeSha256);
    });
  });

  group("DTO JSON deserialization & upstream bug fixes", () {
    test("PackageInfo parses longVersionCode, installLocation, splitRevisionCodes, SigningInfo & attributions", () {
      final certBytes = Uint8List.fromList([10, 20, 30, 40]);
      final info = PackageInfo.fromJson(<String, Object?>{
        "packageName": "com.example.store",
        "versionName": "2.4.1",
        "versionCode": 42,
        "longVersionCode": 4200000042,
        "installLocation": 2,
        "baseRevisionCode": 3,
        "splitNames": const ["config.arm64_v8a"],
        "splitRevisionCodes": const [5],
        "requestedPermissions": const ["android.permission.INTERNET"],
        "requestedPermissionsFlags": const [3],
        "isApex": false,
        "signingInfo": <String, Object?>{
          "apkContentsSigners": [base64Encode(certBytes)],
          "signingCertificateHistory": [base64Encode(certBytes)],
          "hasPastSigningCertificates": true,
          "hasMultipleSigners": false,
        },
        "attributions": const [
          <String, Object?>{"tag": "analytics", "label": 12345},
        ],
      });

      expect(info.packageName, "com.example.store");
      expect(info.longVersionCode, 4200000042);
      expect(info.effectiveVersionCode, 4200000042);
      expect(info.installLocation, AndroidInstallLocation.preferExternal);
      expect(info.splitRevisionCodes, [5]);
      expect(info.signingInfo?.apkContentsSigners?.single, certBytes);
      expect(info.signingInfo?.hasPastSigningCertificates, isTrue);
      expect(info.attributions, const [
        PackageAttribution(tag: "analytics", label: 12345),
      ]);
    });

    test("ConfigurationInfo fixes containsBit (& instead of ^) and reqTouchScreen offset", () {
      final config = ConfigurationInfo.fromJson(const <String, Object?>{
        "glEsVersion": "3.2",
        "reqGlEsVersion": 0x00030002,
        "reqInputFeatures": 0x00000001 | 0x00000002,
        "reqKeyboardType": 2,
        "reqNavigation": 3,
        "reqTouchScreen": 3,
      });

      expect(config.glEsVersion, "3.2");
      expect(config.reqInputFeatures, const {
        ConfigInputFeatures.hardKeyboard,
        ConfigInputFeatures.fiveWayNav,
      });
      expect(config.reqKeyboardType, PreferredKeyboardType.qwerty);
      expect(config.reqNavigation, NavigationAvailability.trackball);
      expect(config.reqTouchScreen, ConfigTouchScreen.finger);
    });

    test(
      "ActivityInfo masks softInputMode state bits and parses WindowLayout",
      () {
        final activity = ActivityInfo.fromJson(const <String, Object?>{
          "packageName": "com.example.app",
          "name": ".MainActivity",
          "launchMode": 1,
          "documentLaunchMode": 2,
          "persistableMode": 2,
          "colorMode": 1,
          "flags": 0x20,
          "screenOrientation": 1,
          "configChanges": 0x0080,
          "softInputMode": 0x10 | 4, // adjustResize + stateVisible
          "enabled": true,
          "exported": true,
          "isEnabled": true,
          "windowLayout": <String, Object?>{
            "width": 600,
            "widthFraction": 0.5,
            "height": 800,
            "heightFraction": 0.75,
            "gravity": 17,
            "minWidth": 320,
            "minHeight": 480,
          },
        });

        expect(activity.launchMode, LaunchMode.singleTop);
        expect(activity.documentLaunchMode, DocumentLaunchMode.always);
        expect(activity.persistableMode, PersistableMode.acrossReboots);
        expect(activity.colorMode, ColorMode.wideColorGamut);
        expect(activity.screenOrientation, ScreenOrientation.portrait);
        expect(activity.softInputMode, SoftInputState.visible);
        expect(activity.softInputModeFlags, 0x14);
        expect(activity.windowLayout?.width, 600);
        expect(activity.windowLayout?.heightFraction, 0.75);
      },
    );

    test("InstallSourceInfo, ChangedPackages, ModuleInfo, PackageProperty & ApkChecksum parse accurately", () {
      final source = InstallSourceInfo.fromJson(const <String, Object?>{
        "initiatingPackageName": "ru.liskov.vending",
        "installingPackageName": "ru.liskov.vending",
        "originatingPackageName": "ru.liskov.vending",
        "packageSource": 2,
        "updateOwnerPackageName": "ru.liskov.vending",
      });
      expect(source.packageSource, PackageSource.store);
      expect(source.updateOwnerPackageName, "ru.liskov.vending");

      final changed = ChangedPackages.fromJson(const <String, Object?>{
        "sequenceNumber": 7,
        "packageNames": ["a", "b"],
      });
      expect(changed.sequenceNumber, 7);
      expect(changed.packageNames, ["a", "b"]);

      final module = ModuleInfo.fromJson(const <String, Object?>{
        "isHidden": true,
        "name": "MediaProvider",
        "packageName": "com.google.android.mediaprovider",
      });
      expect(module.isHidden, isTrue);
      expect(module.name, "MediaProvider");

      final prop = PackageProperty.fromJson(const <String, Object?>{
        "name": "android.app.PROPERTY_SPECIAL",
        "packageName": "com.example",
        "valueType": "integer",
        "value": 99,
      });
      expect(prop.valueType, PackagePropertyType.integer);
      expect(prop.integerValue, 99);
      expect(prop.stringValue, isNull);

      final digest = Uint8List.fromList([0xde, 0xad, 0xbe, 0xef]);
      final checksum = ApkChecksum.fromJson(<String, Object?>{
        "type": ChecksumType.wholeMerkleRoot4kSha256.bit,
        "value": base64Encode(digest),
        "splitName": null,
        "installerPackageName": "ru.liskov.vending",
        "installerCertificate": <String, Object?>{
          "type": "X.509",
          "encoded": base64Encode(Uint8List.fromList([1, 2, 3])),
          "publicKey": <String, Object?>{
            "algorithm": "RSA",
            "format": "X.509",
            "encoded": base64Encode(Uint8List.fromList([4, 5])),
          },
        },
      });
      expect(checksum.checksumType, ChecksumType.wholeMerkleRoot4kSha256);
      expect(checksum.value, digest);
      expect(checksum.installerCertificate?.publicKey?.algorithm, "RSA");
    });

    test("ComponentEnabledState, CheckPermissionStatus, and SignatureCheckResult decode cleanly", () {
      expect(
        ComponentEnabledState.fromCode(0),
        ComponentEnabledState.stateDefault,
      );
      expect(
        ComponentEnabledState.fromCode(1),
        ComponentEnabledState.stateEnabled,
      );
      expect(
        ComponentEnabledState.fromCode(2),
        ComponentEnabledState.stateDisabled,
      );
      expect(
        ComponentEnabledState.fromCode(3),
        ComponentEnabledState.stateDisabledUser,
      );
      expect(
        ComponentEnabledState.fromCode(4),
        ComponentEnabledState.stateDisabledUntilUsed,
      );
      expect(ComponentEnabledState.fromCode(-1), isNull);

      expect(CheckPermissionStatus.fromCode(0), CheckPermissionStatus.granted);
      expect(CheckPermissionStatus.fromCode(-1), CheckPermissionStatus.denied);

      expect(SignatureCheckResult.fromCode(0), SignatureCheckResult.match);
      expect(
        SignatureCheckResult.fromCode(1),
        SignatureCheckResult.neitherSigned,
      );
      expect(
        SignatureCheckResult.fromCode(-1),
        SignatureCheckResult.firstNotSigned,
      );
      expect(
        SignatureCheckResult.fromCode(-2),
        SignatureCheckResult.secondNotSigned,
      );
      expect(SignatureCheckResult.fromCode(-3), SignatureCheckResult.noMatch);
      expect(
        SignatureCheckResult.fromCode(-4),
        SignatureCheckResult.unknownPackage,
      );
    });
  });
}
