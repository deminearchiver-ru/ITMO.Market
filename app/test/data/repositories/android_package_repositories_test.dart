import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:android_package_installer_manager/android_package_installer_manager.dart';
import 'package:app/data/data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _FakeAndroidPackagePlatform
    extends AndroidPackageInstallerManagerPlatform {
  new({required this.cacheDirPath});

  final String cacheDirPath;
  List<String> supportedAbis = const ["arm64-v8a", "armeabi-v7a"];
  bool canInstallPackages = true;
  bool openSettingsResult = true;
  final Map<String, PackageInfo> installedPackages = {};
  final Set<String> launchablePackages = {};
  final List<({List<String> paths, InstallOptions options})> installCalls = [];
  final List<String> uninstallCalls = [];

  Future<PackageInstallerStatus> Function(
    List<String> paths,
    InstallOptions options,
  )?
  onInstall;
  Future<PackageInstallerStatus> Function(String packageName)? onUninstall;

  bool throwOnGetPackageInfo = false;

  @override
  String getCacheDirectoryPath() => cacheDirPath;

  @override
  List<String> getSupportedAbis() => supportedAbis;

  @override
  bool canRequestPackageInstalls() => canInstallPackages;

  @override
  bool openInstallUnknownAppsSettings() => openSettingsResult;

  @override
  PackageInfo? getPackageInfo({
    required String packageName,
    PackageInfoFlags? flags,
  }) {
    if (throwOnGetPackageInfo) {
      throw const AndroidPackageException("Simulated JNI failure");
    }
    return installedPackages[packageName];
  }

  @override
  List<PackageInfo> getInstalledPackages({PackageInfoFlags? flags}) =>
      List.unmodifiable(installedPackages.values);

  @override
  String? getApplicationLabel({
    required String packageName,
    ApplicationInfoFlags? flags,
  }) => installedPackages[packageName]?.packageName;

  @override
  Uint8List? getApplicationIcon({
    required String packageName,
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) => installedPackages.containsKey(packageName)
      ? Uint8List.fromList(const [0x89, 0x50, 0x4E, 0x47])
      : null;

  @override
  InstallSourceInfo? getInstallSourceInfo({required String packageName}) =>
      installedPackages.containsKey(packageName)
      ? const InstallSourceInfo(
          installingPackageName: "ru.liskov.vending",
          packageSource: .store,
          updateOwnerPackageName: "ru.liskov.vending",
        )
      : null;

  @override
  bool openApp(String packageName) => launchablePackages.contains(packageName);

  @override
  bool launchLeanback(String packageName) =>
      launchablePackages.contains(packageName);

  @override
  Future<PackageInstallerStatus> installApks(
    List<String> apkFilePaths, {
    InstallOptions options = .defaults,
  }) async {
    installCalls.add((paths: apkFilePaths, options: options));
    if (onInstall case final handler?) {
      return await handler(apkFilePaths, options);
    }
    return .success;
  }

  @override
  Future<PackageInstallerStatus> uninstallPackage(String packageName) async {
    uninstallCalls.add(packageName);
    if (onUninstall case final handler?) {
      return await handler(packageName);
    }
    return .success;
  }
}

void main() {
  const app = AppInfo(
    id: "11111111-1111-4111-8111-111111111111",
    name: "SuperCalc",
    shortDescription: "Short",
    fullDescription: "Full",
    ageRating: 0,
    categoryId: "22222222-2222-4222-8222-222222222222",
    developer: "ITMO",
    packageName: "ru.itmo.supercalc",
  );

  final buildV1 = AppBuild(
    id: "33333333-3333-4333-8333-333333333301",
    appId: app.id,
    versionName: "1.0.0",
    versionCode: 1,
    architecture: "arm64-v8a",
    fileName: "1.0.0-arm64-v8a.apk",
    sizeInBytes: 8,
    createdAt: DateTime.utc(2026, 12, 17, 10),
  );

  final buildV2 = AppBuild(
    id: "33333333-3333-4333-8333-333333333302",
    appId: app.id,
    versionName: "2.0.0",
    versionCode: 2,
    architecture: "arm64-v8a",
    fileName: "2.0.0-arm64-v8a.apk",
    sizeInBytes: 8,
    createdAt: DateTime.utc(2026, 12, 17, 12),
  );

  final initialPlatform = AndroidPackageInstallerManagerPlatform.instance;
  late Directory tempDir;
  late _FakeAndroidPackagePlatform fakePlatform;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp("itmo_market_pkg_test_");
    fakePlatform = _FakeAndroidPackagePlatform(cacheDirPath: tempDir.path);
    AndroidPackageInstallerManagerPlatform.instance = fakePlatform;
  });

  tearDown(() async {
    AndroidPackageInstallerManagerPlatform.instance = initialPlatform;
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  group("AndroidPackageManagerRepository", () {
    test(
      "delegates synchronously on Android and degrades safely on exceptions",
      () {
        fakePlatform.installedPackages[app.packageName] = const PackageInfo(
          packageName: "ru.itmo.supercalc",
          versionName: "1.5.0",
          versionCode: 15,
          longVersionCode: 15,
          installLocation: .auto,
        );
        fakePlatform.launchablePackages.add(app.packageName);

        final repo = AndroidPackageManagerRepository(isAndroidPlatform: true);

        expect(repo.isSupported, isTrue);
        expect(repo.supportedArchitectures, const ["arm64-v8a", "armeabi-v7a"]);
        expect(repo.canRequestPackageInstalls(), isTrue);
        expect(repo.openInstallUnknownAppsSettings(), isTrue);
        expect(repo.getCacheDirectoryPath(), tempDir.path);
        expect(repo.isPackageInstalled(app.packageName), isTrue);
        expect(repo.isPackageInstalled("ru.missing.app"), isFalse);
        expect(repo.getPackageInfo(app.packageName)?.effectiveVersionCode, 15);
        expect(repo.getInstalledPackages(), hasLength(1));
        expect(repo.getApplicationLabel(app.packageName), app.packageName);
        expect(repo.getApplicationIcon(app.packageName), isNotNull);
        expect(
          repo.getInstallSourceInfo(app.packageName)?.updateOwnerPackageName,
          "ru.liskov.vending",
        );
        expect(repo.openApp(app.packageName), isTrue);
        expect(repo.launchLeanback(app.packageName), isTrue);

        fakePlatform.throwOnGetPackageInfo = true;
        expect(repo.getPackageInfo(app.packageName), isNull);
      },
    );

    test("returns safe defaults on non-Android hosts without invoking JNI", () {
      final repo = AndroidPackageManagerRepository(isAndroidPlatform: false);
      expect(repo.isSupported, isFalse);
      expect(repo.supportedArchitectures, isEmpty);
      expect(repo.canRequestPackageInstalls(), isFalse);
      expect(repo.openInstallUnknownAppsSettings(), isFalse);
      expect(repo.getCacheDirectoryPath(), isNull);
      expect(repo.getPackageInfo(app.packageName), isNull);
      expect(repo.isPackageInstalled(app.packageName), isFalse);
      expect(repo.getInstalledPackages(), isEmpty);
      expect(repo.openApp(app.packageName), isFalse);
    });
  });

  group("AndroidPackageInstallRepository", () {
    test(
      "streams APK download to cache, installs via JNI, opens, and uninstalls",
      () async {
        var downloadRequests = 0;
        final apiClient = VendingApiClient(
          baseUri: Uri.parse("https://itmo.market"),
          httpClient: MockClient.streaming((request, _) async {
            downloadRequests += 1;
            final controller = StreamController<List<int>>();
            scheduleMicrotask(() {
              controller
                ..add(const [1, 2, 3, 4])
                ..add(const [5, 6, 7, 8]);
              unawaited(controller.close());
            });
            return http.StreamedResponse(
              controller.stream,
              200,
              contentLength: 8,
            );
          }),
        );
        addTearDown(apiClient.close);

        fakePlatform.onInstall = (paths, options) async {
          expect(paths, hasLength(1));
          expect(File(paths.single).readAsBytesSync(), const [
            1,
            2,
            3,
            4,
            5,
            6,
            7,
            8,
          ]);
          expect(options.appPackageName, app.packageName);
          fakePlatform.installedPackages[app.packageName] = const PackageInfo(
            packageName: "ru.itmo.supercalc",
            versionName: "2.0.0",
            versionCode: 2,
            longVersionCode: 2,
            installLocation: .auto,
          );
          fakePlatform.launchablePackages.add(app.packageName);
          return .success;
        };
        fakePlatform.onUninstall = (packageName) async {
          fakePlatform.installedPackages.remove(packageName);
          fakePlatform.launchablePackages.remove(packageName);
          return .success;
        };

        final pmRepo = AndroidPackageManagerRepository(isAndroidPlatform: true);
        final repo = AndroidPackageInstallRepository(
          buildRepository: BuildRepository(apiClient: apiClient),
          packageManagerRepository: pmRepo,
          progressThrottleInterval: Duration.zero,
        );
        addTearDown(repo.dispose);

        final emitted = <AppInstallStatus>[];
        final sub = repo.watchStatuses().listen(
          (map) => emitted.add(map[app.packageName] ?? const .notInstalled()),
        );
        addTearDown(sub.cancel);

        await repo.startDownload(app: app, build: buildV2);
        await repo.watchStatuses().firstWhere(
          (map) => map[app.packageName] is AppDownloaded,
        );

        final downloaded = repo.statusOf(app.packageName) as AppDownloaded;
        final apkFile = File.fromUri(downloaded.apkUri);
        expect(apkFile.existsSync(), isTrue);
        expect(downloadRequests, 1);

        // Re-downloading same build reuses the valid cached APK file.
        await repo.startDownload(app: app, build: buildV2);
        expect(downloadRequests, 1);

        // Install commits the APK via AndroidPackageInstaller and cleans cache.
        await repo.install(app: app, build: buildV2);
        expect(apkFile.existsSync(), isFalse);
        expect(
          repo.statusOf(app.packageName),
          const AppInstalled(
            installedVersionName: "2.0.0",
            installedVersionCode: 2,
          ),
        );
        expect(await repo.openApp(packageName: app.packageName), isTrue);

        // Uninstall removes package and returns to notInstalled.
        await repo.uninstall(packageName: app.packageName);
        expect(repo.statusOf(app.packageName), const AppNotInstalled());
        expect(await repo.openApp(packageName: app.packageName), isFalse);
        expect(fakePlatform.uninstallCalls, [app.packageName]);
        expect(emitted.whereType<AppDownloading>(), isNotEmpty);
      },
    );

    test("cancels streaming download cleanly, removes .part file, and restores prior installed state", () async {
      fakePlatform.installedPackages[app.packageName] = const PackageInfo(
        packageName: "ru.itmo.supercalc",
        versionName: "1.0.0",
        versionCode: 1,
        longVersionCode: 1,
        installLocation: .auto,
      );

      final streamController = StreamController<List<int>>();
      final apiClient = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient.streaming((request, _) async {
          scheduleMicrotask(() => streamController.add(const [1, 2]));
          return http.StreamedResponse(
            streamController.stream,
            200,
            contentLength: 8,
          );
        }),
      );
      addTearDown(() async {
        if (!streamController.isClosed) {
          await streamController.close();
        }
        apiClient.close();
      });

      final pmRepo = AndroidPackageManagerRepository(isAndroidPlatform: true);
      final repo = AndroidPackageInstallRepository(
        buildRepository: BuildRepository(apiClient: apiClient),
        packageManagerRepository: pmRepo,
        progressThrottleInterval: Duration.zero,
      );
      addTearDown(repo.dispose);

      await repo.syncInstalledPackages([app.packageName]);
      expect(
        repo.statusOf(app.packageName),
        const AppInstalled(
          installedVersionName: "1.0.0",
          installedVersionCode: 1,
        ),
      );

      await repo.startDownload(app: app, build: buildV2);
      await repo.watchStatuses().firstWhere(
        (map) => switch (map[app.packageName]) {
          AppDownloading(:final progress?) when progress > 0.0 => true,
          _ => false,
        },
      );

      await repo.cancelDownload(packageName: app.packageName);
      expect(
        repo.statusOf(app.packageName),
        const AppInstalled(
          installedVersionName: "1.0.0",
          installedVersionCode: 1,
        ),
      );

      final apksDir = Directory("${tempDir.path}/apks");
      final leftoverParts = apksDir.existsSync()
          ? apksDir.listSync().where((e) => e.path.endsWith(".part")).toList()
          : const <FileSystemEntity>[];
      expect(leftoverParts, isEmpty);
    });

    test("restores previous installed status on install abort and maps blocked permission error", () async {
      fakePlatform.installedPackages[app.packageName] = const PackageInfo(
        packageName: "ru.itmo.supercalc",
        versionName: "1.0.0",
        versionCode: 1,
        longVersionCode: 1,
        installLocation: .auto,
      );

      final apiClient = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient.streaming(
          (_, _) async => http.StreamedResponse(
            Stream.value(const [1, 2, 3, 4, 5, 6, 7, 8]),
            200,
            contentLength: 8,
          ),
        ),
      );
      addTearDown(apiClient.close);

      final pmRepo = AndroidPackageManagerRepository(isAndroidPlatform: true);
      final repo = AndroidPackageInstallRepository(
        buildRepository: BuildRepository(apiClient: apiClient),
        packageManagerRepository: pmRepo,
      );
      addTearDown(repo.dispose);

      await repo.syncInstalledPackages([app.packageName]);
      await repo.startDownload(app: app, build: buildV2);
      await repo.watchStatuses().firstWhere(
        (map) => map[app.packageName] is AppDownloaded,
      );

      // User cancels confirmation dialog -> restores prior v1.0.0 installed state.
      fakePlatform.onInstall = (_, _) async => .failureAborted;
      await repo.install(app: app, build: buildV2);
      expect(
        repo.statusOf(app.packageName),
        const AppInstalled(
          installedVersionName: "1.0.0",
          installedVersionCode: 1,
        ),
      );

      // Blocked install without unknown-apps permission surfaces guidance.
      fakePlatform
        ..canInstallPackages = false
        ..onInstall = (_, _) async => .failureBlocked;
      await repo.install(app: app, build: buildV2);
      expect(
        repo.statusOf(app.packageName),
        isA<AppInstallFailed>().having(
          (s) => s.message,
          "message",
          contains("Android Settings"),
        ),
      );

      // Uninstall abort keeps installed status intact.
      fakePlatform.onUninstall = (_) async => .failureAborted;
      await repo.uninstall(packageName: app.packageName);
      expect(
        repo.statusOf(app.packageName),
        const AppInstalled(
          installedVersionName: "1.0.0",
          installedVersionCode: 1,
        ),
      );
    });

    test("syncInstalledPackages does not overwrite busy packages", () async {
      final apiClient = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient.streaming(
          (_, _) async => http.StreamedResponse(
            const Stream<List<int>>.empty(),
            200,
            contentLength: 8,
          ),
        ),
      );
      addTearDown(apiClient.close);

      final pmRepo = AndroidPackageManagerRepository(isAndroidPlatform: true);
      final repo = AndroidPackageInstallRepository(
        buildRepository: BuildRepository(apiClient: apiClient),
        packageManagerRepository: pmRepo,
      );
      addTearDown(repo.dispose);

      fakePlatform.installedPackages["ru.itmo.other"] = const PackageInfo(
        packageName: "ru.itmo.other",
        versionName: "3.1.0",
        versionCode: 31,
        longVersionCode: 31,
        installLocation: .auto,
      );

      await repo.startDownload(app: app, build: buildV1);
      await repo.syncInstalledPackages([app.packageName, "ru.itmo.other"]);

      expect(
        repo.statusOf("ru.itmo.other"),
        const AppInstalled(
          installedVersionName: "3.1.0",
          installedVersionCode: 31,
        ),
      );
    });
  });
}
