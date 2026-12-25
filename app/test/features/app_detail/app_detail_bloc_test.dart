import 'dart:convert';
import 'dart:io';

import 'package:android_package_installer_manager/android_package_installer_manager.dart';
import 'package:app/data/data.dart';
import 'package:app/features/app_detail/app_detail.dart';
import 'package:app/features/install/install.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _json(Object body, {int statusCode = 200}) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  statusCode,
  headers: const {"content-type": "application/json"},
);

const _eduCategory = AppCategory(
  id: "22222222-2222-4222-8222-222222222224",
  name: "Education",
  slug: "education",
  appsCount: 3,
);

const _appId = "11111111-1111-4111-8111-111111111101";

const _appInfo = AppInfo(
  id: _appId,
  name: "my.itmo",
  shortDescription: "Official ITMO student app.",
  fullDescription: "Schedule, map, and university services.",
  ageRating: 0,
  categoryId: "22222222-2222-4222-8222-222222222224",
  developer: "ITMO University",
  packageName: "ru.itmo.myitmo",
);

final _buildUniversal = AppBuild(
  id: "33333333-3333-4333-8333-333333333302",
  appId: _appId,
  versionName: "1.9.0",
  versionCode: 19,
  architecture: "universal",
  fileName: "myitmo-1.9.0-universal.apk",
  sizeInBytes: 4,
  createdAt: DateTime.utc(2026, 12, 10, 10),
);

final _buildArm64 = AppBuild(
  id: "33333333-3333-4333-8333-333333333301",
  appId: _appId,
  versionName: "2.0.0",
  versionCode: 20,
  architecture: "arm64-v8a",
  fileName: "myitmo-2.0.0-arm64-v8a.apk",
  sizeInBytes: 4,
  createdAt: DateTime.utc(2026, 12, 17, 12),
);

class _FakePackagePlatform extends AndroidPackageInstallerManagerPlatform {
  new({required this.cacheDirPath});

  final String cacheDirPath;
  final Map<String, PackageInfo> installedPackages = {};
  final Set<String> launchablePackages = {};
  PackageInstallerStatus nextInstallStatus = .success;
  int installCallCount = 0;

  @override
  String getCacheDirectoryPath() => cacheDirPath;

  @override
  List<String> getSupportedAbis() => const ["arm64-v8a", "armeabi-v7a"];

  @override
  bool canRequestPackageInstalls() => true;

  @override
  PackageInfo? getPackageInfo({
    required String packageName,
    PackageInfoFlags? flags,
  }) => installedPackages[packageName];

  @override
  bool openApp(String packageName) => launchablePackages.contains(packageName);

  @override
  Future<PackageInstallerStatus> installApks(
    List<String> apkFilePaths, {
    InstallOptions options = .defaults,
  }) async {
    installCallCount += 1;
    if (nextInstallStatus == .success && options.appPackageName != null) {
      final pkg = options.appPackageName!;
      installedPackages[pkg] = PackageInfo(
        packageName: pkg,
        versionName: _buildArm64.versionName,
        versionCode: _buildArm64.versionCode,
        longVersionCode: _buildArm64.versionCode,
        installLocation: .auto,
      );
      launchablePackages.add(pkg);
    }
    return nextInstallStatus;
  }

  @override
  Future<PackageInstallerStatus> uninstallPackage(String packageName) async {
    installedPackages.remove(packageName);
    launchablePackages.remove(packageName);
    return .success;
  }
}

void main() {
  group("AppDetailBloc (production)", () {
    final initialPlatform = AndroidPackageInstallerManagerPlatform.instance;
    late Directory tempDir;
    late _FakePackagePlatform fakePlatform;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp("app_detail_bloc_test_");
      fakePlatform = _FakePackagePlatform(cacheDirPath: tempDir.path);
      AndroidPackageInstallerManagerPlatform.instance = fakePlatform;
    });

    tearDown(() async {
      AndroidPackageInstallerManagerPlatform.instance = initialPlatform;
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    final iconUri = Uri.parse("https://itmo.market/api/v1/apps/$_appId/icon/");
    final screenshotUris = [
      Uri.parse("https://itmo.market/api/v1/apps/$_appId/screenshots/0"),
      Uri.parse("https://itmo.market/api/v1/apps/$_appId/screenshots/1"),
    ];

    AppDetailBloc buildBloc({
      bool notFound = false,
      bool failSecondary = false,
      List<AppBuild>? builds,
      List<String>? requestedPaths,
    }) {
      final effectiveBuilds = builds ?? [_buildUniversal, _buildArm64];
      final apiClient = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient((request) async {
          requestedPaths?.add("${request.method} ${request.url.path}");
          if (notFound) {
            return _json({"detail": "App not found"}, statusCode: 404);
          }
          switch ((request.method, request.url.path)) {
            case ("GET", "/api/v1/apps/$_appId"):
              return _json(_appInfo.toJson());
            case ("HEAD", "/api/v1/apps/$_appId/icon/"):
              return http.Response("", failSecondary ? 404 : 200);
            case ("GET", "/api/v1/apps/$_appId/screenshots/"):
              if (failSecondary) {
                return _json({"detail": "No screenshots"}, statusCode: 500);
              }
              return _json([
                "api/v1/apps/$_appId/screenshots/0",
                "api/v1/apps/$_appId/screenshots/1",
              ]);
            case ("GET", "/api/v1/categories/"):
              if (failSecondary) {
                return _json({"detail": "Categories down"}, statusCode: 500);
              }
              return _json([_eduCategory.toJson()]);
            case ("GET", "/api/v1/builds/apps/$_appId"):
              if (failSecondary) {
                return _json({"detail": "Builds error"}, statusCode: 500);
              }
              return _json({
                "items": [for (final b in effectiveBuilds) b.toJson()],
                "total": effectiveBuilds.length,
                "limit": 100,
                "offset": 0,
                "end": true,
              });
            default:
              return http.Response("", 404);
          }
        }),
      );
      return AppDetailBloc(
        appRepository: AppRepository(apiClient: apiClient),
        categoryRepository: CategoryRepository(apiClient: apiClient),
        buildRepository: BuildRepository(apiClient: apiClient),
        packageManagerRepository: AndroidPackageManagerRepository(
          isAndroidPlatform: true,
        ),
      );
    }

    test(
      "loads detail metadata using device ABIs and never queries similar apps",
      () async {
        final paths = <String>[];
        final bloc = buildBloc(requestedPaths: paths);
        addTearDown(bloc.close);

        bloc.add(const AppDetailStarted(appId: _appId, initialApp: _appInfo));
        await bloc.stream.firstWhere((state) => state.status == .success);

        expect(bloc.state.app, _appInfo);
        expect(bloc.state.category, _eduCategory);
        expect(bloc.state.iconUri, iconUri);
        expect(bloc.state.hasIcon, isTrue);
        expect(bloc.state.screenshotUris, screenshotUris);
        expect(bloc.state.latestBuilds, [_buildUniversal, _buildArm64]);
        expect(bloc.state.recommendedBuild, _buildArm64);
        expect(bloc.state.activeBuild, _buildArm64);

        // Backend has no similar-apps endpoint: ensure no list-apps call ran.
        expect(paths, isNot(contains("GET /api/v1/apps/")));
      },
    );

    blocTest<AppDetailBloc, AppDetailState>(
      "soft-fails secondary metadata without failing primary detail screen",
      build: () => buildBloc(failSecondary: true),
      act: (bloc) => bloc.add(const AppDetailStarted(appId: _appId)),
      expect: () => [
        AppDetailState(status: .loading, appId: _appId, iconUri: iconUri),
        AppDetailState(
          status: .success,
          appId: _appId,
          app: _appInfo,
          iconUri: iconUri,
          hasIcon: false,
          screenshotUris: const [],
          latestBuilds: const [],
          recommendedBuild: null,
        ),
      ],
    );

    blocTest<AppDetailBloc, AppDetailState>(
      "selects alternate build and retains it across AppDetailRefreshed",
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const AppDetailStarted(appId: _appId));
        await bloc.stream.firstWhere((s) => s.status == .success);
        bloc.add(AppDetailBuildSelected(buildId: _buildUniversal.id));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const AppDetailRefreshed());
      },
      wait: const Duration(milliseconds: 20),
      expect: () => [
        AppDetailState(status: .loading, appId: _appId, iconUri: iconUri),
        AppDetailState(
          status: .success,
          appId: _appId,
          app: _appInfo,
          category: _eduCategory,
          iconUri: iconUri,
          hasIcon: true,
          screenshotUris: screenshotUris,
          latestBuilds: [_buildUniversal, _buildArm64],
          recommendedBuild: _buildArm64,
        ),
        AppDetailState(
          status: .success,
          appId: _appId,
          app: _appInfo,
          category: _eduCategory,
          iconUri: iconUri,
          hasIcon: true,
          screenshotUris: screenshotUris,
          latestBuilds: [_buildUniversal, _buildArm64],
          recommendedBuild: _buildArm64,
          selectedBuildId: _buildUniversal.id,
        ),
        AppDetailState(
          status: .refreshing,
          appId: _appId,
          app: _appInfo,
          category: _eduCategory,
          iconUri: iconUri,
          hasIcon: true,
          screenshotUris: screenshotUris,
          latestBuilds: [_buildUniversal, _buildArm64],
          recommendedBuild: _buildArm64,
          selectedBuildId: _buildUniversal.id,
        ),
        AppDetailState(
          status: .success,
          appId: _appId,
          app: _appInfo,
          category: _eduCategory,
          iconUri: iconUri,
          hasIcon: true,
          screenshotUris: screenshotUris,
          latestBuilds: [_buildUniversal, _buildArm64],
          recommendedBuild: _buildArm64,
          selectedBuildId: _buildUniversal.id,
        ),
      ],
      verify: (bloc) {
        expect(bloc.state.activeBuild, _buildUniversal);
      },
    );

    blocTest<AppDetailBloc, AppDetailState>(
      "emits [loading, failure] when app lookup returns 404",
      build: () => buildBloc(notFound: true),
      act: (bloc) => bloc.add(const AppDetailStarted(appId: _appId)),
      expect: () => [
        AppDetailState(status: .loading, appId: _appId, iconUri: iconUri),
        isA<AppDetailState>()
            .having((s) => s.status, "status", AppDetailStatus.failure)
            .having((s) => s.error, "error", isA<VendingNotFoundException>()),
      ],
    );
  });

  group("AppInstallBloc auto-install and update flow", () {
    final initialPlatform = AndroidPackageInstallerManagerPlatform.instance;
    late Directory tempDir;
    late _FakePackagePlatform fakePlatform;
    late VendingApiClient apiClient;
    late AndroidPackageInstallRepository installRepository;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp(
        "app_install_autoflow_test_",
      );
      fakePlatform = _FakePackagePlatform(cacheDirPath: tempDir.path);
      AndroidPackageInstallerManagerPlatform.instance = fakePlatform;
    });

    tearDown(() async {
      AndroidPackageInstallerManagerPlatform.instance = initialPlatform;
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    AppInstallBloc buildInstallBloc() {
      apiClient = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient.streaming((request, _) async {
          if (request.url.path == "/api/v1/builds/${_buildArm64.id}/download") {
            return http.StreamedResponse(
              Stream.fromIterable(const [
                [1, 2],
                [3, 4],
              ]),
              200,
              contentLength: 4,
            );
          }
          return http.StreamedResponse(const Stream.empty(), 404);
        }),
      );
      final buildRepository = BuildRepository(apiClient: apiClient);
      final pmRepo = AndroidPackageManagerRepository(isAndroidPlatform: true);
      installRepository = AndroidPackageInstallRepository(
        buildRepository: buildRepository,
        packageManagerRepository: pmRepo,
        downloadEngine: StreamingApkDownloader(
          buildRepository: buildRepository,
          downloadsDirectoryProvider: () => Directory("${tempDir.path}/apks"),
          progressThrottleInterval: Duration.zero,
        ),
      );
      return AppInstallBloc(
        packageInstallRepository: installRepository,
        packageManagerRepository: pmRepo,
        buildRepository: buildRepository,
      );
    }

    test("autoInstall chains download -> install -> installed and tracks update state", () async {
      fakePlatform.installedPackages[_appInfo.packageName] = const PackageInfo(
        packageName: "ru.itmo.myitmo",
        versionName: "1.0.0",
        versionCode: 10,
        longVersionCode: 10,
        installLocation: .auto,
      );
      final bloc = buildInstallBloc();
      addTearDown(() async {
        await bloc.close();
        await installRepository.dispose();
        apiClient.close();
      });

      final seenUpdating = <bool>[];
      final sub = bloc.stream.listen((state) {
        if (state.statusOf(_appInfo.packageName) is AppDownloading ||
            state.statusOf(_appInfo.packageName) is AppInstalling) {
          seenUpdating.add(state.isUpdating(_appInfo.packageName));
        }
      });
      addTearDown(sub.cancel);

      bloc
        ..add(const AppInstallSubscriptionRequested())
        ..add(AppInstallPackagesSynced(packageNames: [_appInfo.packageName]));
      await bloc.stream.firstWhere(
        (s) => s.statusOf(_appInfo.packageName) is AppInstalled,
      );

      bloc.add(
        AppInstallDownloadRequested(
          app: _appInfo,
          build: _buildArm64,
          autoInstall: true,
        ),
      );

      final finalState = await bloc.stream.firstWhere(
        (s) => switch (s.statusOf(_appInfo.packageName)) {
          AppInstalled(:final installedVersionCode) =>
            installedVersionCode == _buildArm64.versionCode,
          _ => false,
        },
      );

      expect(seenUpdating, isNotEmpty);
      expect(seenUpdating, everyElement(isTrue));
      expect(finalState.isUpdating(_appInfo.packageName), isFalse);
      expect(
        finalState.statusOf(_appInfo.packageName),
        const AppInstalled(
          installedVersionName: "2.0.0",
          installedVersionCode: 20,
        ),
      );
    });

    test("propagates appName in open notice", () async {
      fakePlatform.launchablePackages.add(_appInfo.packageName);
      final bloc = buildInstallBloc();
      addTearDown(() async {
        await bloc.close();
        await installRepository.dispose();
        apiClient.close();
      });

      bloc.add(
        AppInstallOpenRequested(
          packageName: _appInfo.packageName,
          appName: _appInfo.name,
        ),
      );
      final emitted = await bloc.stream.firstWhere((s) => s.notice != null);
      expect(
        emitted.notice,
        const AppInstallOpened(
          packageName: "ru.itmo.myitmo",
          appName: "my.itmo",
        ),
      );
    });

    test(
      "defers autoInstall while backgrounded and triggers install when returning to foreground",
      () async {
        final bloc = buildInstallBloc();
        addTearDown(() async {
          await bloc.close();
          await installRepository.dispose();
          apiClient.close();
        });

        bloc
          ..add(const AppInstallSubscriptionRequested())
          ..add(const AppInstallForegroundChanged(isForeground: false))
          ..add(
            AppInstallDownloadRequested(
              app: _appInfo,
              build: _buildArm64,
              autoInstall: true,
            ),
          );

        await bloc.stream.firstWhere(
          (s) => s.statusOf(_appInfo.packageName) is AppDownloaded,
        );
        await Future<void>.delayed(const Duration(milliseconds: 30));

        // While backgrounded, install MUST NOT start (avoids BAL drop and
        // orphaned PackageInstaller session placeholder icons in launcher).
        expect(bloc.state.statusOf(_appInfo.packageName), isA<AppDownloaded>());
        expect(fakePlatform.installCallCount, 0);

        // Returning to foreground immediately runs the deferred auto-install.
        bloc.add(const AppInstallForegroundChanged(isForeground: true));
        final installedState = await bloc.stream.firstWhere(
          (s) => s.statusOf(_appInfo.packageName) is AppInstalled,
        );
        expect(fakePlatform.installCallCount, 1);
        expect(
          installedState.statusOf(_appInfo.packageName),
          const AppInstalled(
            installedVersionName: "2.0.0",
            installedVersionCode: 20,
          ),
        );
      },
    );
  });

  group("App detail formatters", () {
    test("formatBytes handles B, KB, MB, GB, and negative values", () {
      expect(formatBytes(-5), "0 Б");
      expect(formatBytes(0), "0 Б");
      expect(formatBytes(512), "512 Б");
      expect(formatBytes(2048), "2 КБ");
      expect(formatBytes(5 * 1024 * 1024), "5.0 МБ");
      expect(formatBytes(2 * 1024 * 1024 * 1024), "2.00 ГБ");
    });

    test("formatReleaseDate formats UTC dates consistently", () {
      expect(
        formatReleaseDate(DateTime.utc(2026, 12, 17, 14, 30)),
        "17 дек. 2026",
      );
    });
  });
}
