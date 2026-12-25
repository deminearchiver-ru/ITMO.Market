import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:android_package_installer_manager/android_package_installer_manager.dart';
import 'package:app/app.dart';
import 'package:app/bootstrap.dart';
import 'package:app/data/data.dart';
import 'package:app/features/app_detail/app_detail.dart';
import 'package:app/features/apps/apps.dart';
import 'package:app/features/install/install.dart';
import 'package:app/flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.StreamedResponse _jsonStream(Object body, {int statusCode = 200}) {
  final bytes = utf8.encode(jsonEncode(body));
  return http.StreamedResponse(
    Stream.value(bytes),
    statusCode,
    headers: const {"content-type": "application/json"},
    contentLength: bytes.length,
  );
}

const _eduCategory = AppCategory(
  id: "22222222-2222-4222-8222-222222222224",
  name: "Education",
  slug: "education",
  appsCount: 2,
);

const _appId = "11111111-1111-4111-8111-111111111101";

const _appInfo = AppInfo(
  id: _appId,
  name: "my.itmo",
  shortDescription: "Official ITMO student app.",
  fullDescription: "Schedule, indoor map, and university services.",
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
  bool allowUnknownSources = true;
  int openedSettingsCount = 0;
  int openedAppCount = 0;
  int installCallCount = 0;
  PackageInstallerStatus nextInstallStatus = .success;

  @override
  String getCacheDirectoryPath() => cacheDirPath;

  @override
  List<String> getSupportedAbis() => const ["arm64-v8a", "armeabi-v7a"];

  @override
  bool canRequestPackageInstalls() => allowUnknownSources;

  @override
  bool openInstallUnknownAppsSettings() {
    openedSettingsCount += 1;
    return true;
  }

  @override
  PackageInfo? getPackageInfo({
    required String packageName,
    PackageInfoFlags? flags,
  }) => installedPackages[packageName];

  @override
  bool openApp(String packageName) {
    if (!launchablePackages.contains(packageName)) return false;
    openedAppCount += 1;
    return true;
  }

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

class _RehydratingApkDownloadEngine implements ApkDownloadEngine {
  new({required this.initialSnapshots});

  final List<ApkDownloadSnapshot> initialSnapshots;
  final StreamController<ApkDownloadUpdate> _controller =
      StreamController<ApkDownloadUpdate>.broadcast();
  final List<ApkDownloadRequest> enqueuedRequests = [];
  final List<String> removedRecordIds = [];

  @override
  Stream<ApkDownloadUpdate> get updates => _controller.stream;

  @override
  Future<List<ApkDownloadSnapshot>> initialize() async => initialSnapshots;

  @override
  Future<bool> enqueue(ApkDownloadRequest request) async {
    enqueuedRequests.add(request);
    return true;
  }

  @override
  Future<void> cancel(String taskId) async {}

  @override
  Future<void> removeRecord(String taskId) async {
    removedRecordIds.add(taskId);
  }

  @override
  Future<File?> resolveApkFile(String fileName) async => null;

  @override
  Future<bool> hasNotificationPermission() async => true;

  @override
  Future<bool> requestNotificationPermission() async => true;

  @override
  Future<void> dispose() => _controller.close();
}

VendingBootstrap _createBootstrap({
  required List<String> requestedPaths,
  required String cacheDirPath,
  bool failPrimary = false,
  bool includeScreenshots = true,
  bool Function()? failPrimarySelector,
  ApkDownloadEngine Function(BuildRepository buildRepository)?
  downloadEngineBuilder,
}) {
  final httpClient = MockClient.streaming((request, _) async {
    requestedPaths.add("${request.method} ${request.url.path}");
    final shouldFail = failPrimarySelector?.call() ?? failPrimary;
    switch ((request.method, request.url.path)) {
      case ("GET", "/api/v1/apps/"):
        return _jsonStream({
          "items": [_appInfo.toJson()],
          "total": 1,
          "limit": 20,
          "offset": 0,
          "end": true,
        });
      case ("GET", "/api/v1/apps/$_appId"):
        if (shouldFail) {
          return _jsonStream({"detail": "App unavailable"}, statusCode: 503);
        }
        return _jsonStream(_appInfo.toJson());
      case ("HEAD", "/api/v1/apps/$_appId/icon/"):
        return http.StreamedResponse(const Stream.empty(), 404);
      case ("GET", "/api/v1/apps/$_appId/screenshots/"):
        return _jsonStream(
          includeScreenshots
              ? [
                  "api/v1/apps/$_appId/screenshots/0",
                  "api/v1/apps/$_appId/screenshots/1",
                ]
              : const <String>[],
        );
      case ("GET", "/api/v1/categories/"):
        return _jsonStream([_eduCategory.toJson()]);
      case ("GET", "/api/v1/builds/apps/$_appId"):
        return _jsonStream({
          "items": [_buildUniversal.toJson(), _buildArm64.toJson()],
          "total": 2,
          "limit": 100,
          "offset": 0,
          "end": true,
        });
      case ("GET", final path) when path.endsWith("/download"):
        return http.StreamedResponse(
          Stream.value(const [1, 2, 3, 4]),
          200,
          contentLength: 4,
        );
      default:
        return http.StreamedResponse(const Stream.empty(), 404);
    }
  });

  return VendingBootstrap(
    baseUri: Uri.parse("https://itmo.market"),
    httpClient: httpClient,
    packageManagerRepository: AndroidPackageManagerRepository(
      isAndroidPlatform: true,
    ),
    downloadEngineBuilder:
        downloadEngineBuilder ??
        (buildRepository) => StreamingApkDownloader(
          buildRepository: buildRepository,
          downloadsDirectoryProvider: () => Directory("$cacheDirPath/apks"),
          progressThrottleInterval: Duration.zero,
        ),
  );
}

Widget _buildTestApp({
  required VendingBootstrap bootstrap,
  required Widget home,
}) => VendingTheme(
  child: MultiRepositoryProvider(
    providers: [
      RepositoryProvider<AppRepository>.value(value: bootstrap.appRepository),
      RepositoryProvider<CategoryRepository>.value(
        value: bootstrap.categoryRepository,
      ),
      RepositoryProvider<BuildRepository>.value(
        value: bootstrap.buildRepository,
      ),
      RepositoryProvider<PackageManagerRepository>.value(
        value: bootstrap.packageManagerRepository,
      ),
      RepositoryProvider<PackageInstallRepository>.value(
        value: bootstrap.packageInstallRepository,
      ),
    ],
    child: BlocProvider<AppInstallBloc>(
      create: (context) => AppInstallBloc(
        packageInstallRepository: context.read<PackageInstallRepository>(),
        packageManagerRepository: context.read<PackageManagerRepository>(),
        buildRepository: context.read<BuildRepository>(),
      )..add(const AppInstallSubscriptionRequested()),
      child: RawMaterialApp(home: TouchGroup(child: home)),
    ),
  ),
);

Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() predicate, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!predicate()) {
    if (DateTime.now().isAfter(deadline)) {
      fail("Timed out waiting for condition after $timeout.");
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
}

void main() {
  final initialPlatform = AndroidPackageInstallerManagerPlatform.instance;
  late Directory tempDir;
  late _FakePackagePlatform fakePlatform;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp("app_detail_page_test_");
    fakePlatform = _FakePackagePlatform(cacheDirPath: tempDir.path);
    AndroidPackageInstallerManagerPlatform.instance = fakePlatform;
  });

  tearDown(() async {
    AndroidPackageInstallerManagerPlatform.instance = initialPlatform;
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  testWidgets(
    "AppDetailPage renders app details without similar apps and switches builds",
    (tester) async {
      final paths = <String>[];
      final bootstrap = _createBootstrap(
        requestedPaths: paths,
        cacheDirPath: tempDir.path,
        includeScreenshots: false,
      );
      addTearDown(bootstrap.dispose);

      await tester.pumpWidget(
        _buildTestApp(
          bootstrap: bootstrap,
          home: const AppDetailPage(appId: _appId, initialApp: _appInfo),
        ),
      );
      await tester.pumpAndSettle();

      // Header, about, and builds sections rendered.
      expect(find.text("my.itmo"), findsWidgets);
      expect(find.text("ITMO University"), findsOneWidget);
      expect(find.text("О приложении"), findsOneWidget);
      expect(find.text("Official ITMO student app."), findsOneWidget);
      expect(
        find.text("Schedule, indoor map, and university services."),
        findsOneWidget,
      );
      expect(find.text("Сведения и сборки"), findsOneWidget);
      expect(find.text("ru.itmo.myitmo"), findsOneWidget);
      expect(find.text("2.0.0 (20)"), findsOneWidget);
      expect(find.text("myitmo-2.0.0-arm64-v8a.apk"), findsOneWidget);
      expect(find.text("arm64-v8a (Рекомендуется)"), findsOneWidget);
      expect(find.text("universal"), findsOneWidget);

      // Similar apps section is intentionally omitted (backend has no endpoint).
      expect(find.text("Похожие приложения"), findsNothing);
      expect(paths, isNot(contains("GET /api/v1/apps/")));

      // Switch to universal architecture chip and verify metadata updates.
      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0.0, -350.0),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, "universal"));
      await tester.pumpAndSettle();

      expect(find.text("1.9.0 (19)"), findsOneWidget);
      expect(find.text("myitmo-1.9.0-universal.apk"), findsOneWidget);
    },
  );

  testWidgets(
    "AppDetailPage runs real install, open, and uninstall lifecycle",
    (tester) async {
      final bootstrap = _createBootstrap(
        requestedPaths: [],
        cacheDirPath: tempDir.path,
        includeScreenshots: false,
      );
      addTearDown(bootstrap.dispose);

      await tester.pumpWidget(
        _buildTestApp(
          bootstrap: bootstrap,
          home: const AppDetailPage(appId: _appId, initialApp: _appInfo),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("Установить"), findsOneWidget);

      // Tap Install -> downloads & auto-installs -> shows Installed state.
      await tester.tap(find.text("Установить"));
      await _pumpUntil(
        tester,
        () =>
            bootstrap.packageInstallRepository.statusOf(_appInfo.packageName)
                is AppInstalled,
      );
      await tester.pumpAndSettle();

      expect(find.text("Открыть"), findsOneWidget);
      expect(find.text("Удалить"), findsOneWidget);
      expect(find.text("Установлена v2.0.0"), findsOneWidget);

      // Tap Open -> launches package via PackageManagerRepository.
      await tester.tap(find.text("Открыть"));
      await tester.pumpAndSettle();
      expect(fakePlatform.openedAppCount, 1);

      // Tap Uninstall -> removes package -> returns to Install state.
      await tester.tap(find.text("Удалить"));
      await _pumpUntil(
        tester,
        () =>
            bootstrap.packageInstallRepository.statusOf(_appInfo.packageName)
                is AppNotInstalled,
      );
      await tester.pumpAndSettle();
      expect(find.text("Установить"), findsOneWidget);
    },
  );

  testWidgets(
    "AppDetailPage shows Update for older installed build and Open Settings when blocked",
    (tester) async {
      fakePlatform
        ..allowUnknownSources = false
        ..nextInstallStatus = .failureBlocked
        ..installedPackages[_appInfo.packageName] = const PackageInfo(
          packageName: "ru.itmo.myitmo",
          versionName: "1.0.0",
          versionCode: 10,
          longVersionCode: 10,
          installLocation: .auto,
        );

      final bootstrap = _createBootstrap(
        requestedPaths: [],
        cacheDirPath: tempDir.path,
        includeScreenshots: false,
      );
      addTearDown(bootstrap.dispose);

      await tester.pumpWidget(
        _buildTestApp(
          bootstrap: bootstrap,
          home: const AppDetailPage(appId: _appId, initialApp: _appInfo),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("Обновить"), findsOneWidget);
      expect(
        find.text("Установлена v1.0.0 · Доступно обновление (v2.0.0)"),
        findsOneWidget,
      );

      await tester.tap(find.text("Обновить"));
      await _pumpUntil(
        tester,
        () =>
            bootstrap.packageInstallRepository.statusOf(_appInfo.packageName)
                is AppInstallFailed,
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          "Нет разрешения на установку неизвестных приложений. Разрешите установку для ITMO.Market в настройках Android.",
        ),
        findsOneWidget,
      );
      expect(find.text("Открыть настройки"), findsOneWidget);
      expect(find.text("Повторить"), findsOneWidget);

      await tester.tap(find.text("Открыть настройки"));
      await tester.pumpAndSettle();
      expect(fakePlatform.openedSettingsCount, 1);
    },
  );

  testWidgets(
    "AppDetailPage shows error view on hard failure and recovers on Retry",
    (tester) async {
      var shouldFail = true;
      final bootstrap = _createBootstrap(
        requestedPaths: [],
        cacheDirPath: tempDir.path,
        includeScreenshots: false,
        failPrimarySelector: () => shouldFail,
      );
      addTearDown(bootstrap.dispose);

      await tester.pumpWidget(
        _buildTestApp(
          bootstrap: bootstrap,
          home: const AppDetailPage(appId: _appId),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("Не удалось загрузить приложение"), findsOneWidget);
      expect(find.text("App unavailable"), findsOneWidget);

      shouldFail = false;
      await tester.tap(find.text("Повторить"));
      await tester.pumpAndSettle();

      expect(find.text("О приложении"), findsOneWidget);
      expect(find.text("Official ITMO student app."), findsOneWidget);
    },
  );

  testWidgets(
    "FullscreenScreenshotsPage supports page swiping, double-tap zoom, and contain fit without manual zoom buttons",
    (tester) async {
      final uris = [
        Uri.parse("https://itmo.market/api/v1/apps/$_appId/screenshots/0"),
        Uri.parse("https://itmo.market/api/v1/apps/$_appId/screenshots/1"),
      ];

      await tester.pumpWidget(
        VendingTheme(
          child: RawMaterialApp(
            home: TouchGroup(
              child: FullscreenScreenshotsPage(
                appId: _appId,
                appName: _appInfo.name,
                screenshotUris: uris,
                initialIndex: 0,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text("1 / 2"), findsOneWidget);
      expect(find.text("my.itmo"), findsOneWidget);
      expect(find.byTooltip("Увеличить"), findsNothing);
      expect(find.byTooltip("Уменьшить"), findsNothing);

      final image = tester.widget<Image>(find.byType(Image).first);
      expect(image.fit, BoxFit.contain);

      // Swiping horizontally advances the PageView cleanly when unzoomed.
      await tester.fling(
        find.byType(PageView),
        const Offset(-300.0, 0.0),
        1000.0,
      );
      await tester.pumpAndSettle();
      expect(find.text("2 / 2"), findsOneWidget);

      // Double-tap zooms in smoothly and locks PageView while zoomed.
      final viewerFinder = find.byType(InteractiveViewer);
      final center = tester.getCenter(viewerFinder);
      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(center);
      await tester.pumpAndSettle();

      var viewer = tester.widget<InteractiveViewer>(viewerFinder);
      expect(
        viewer.transformationController!.value.getMaxScaleOnAxis(),
        greaterThan(2.0),
      );
      expect(viewer.panEnabled, isTrue);

      // Second double-tap smoothly resets zoom back to 1.0 and unlocks swipe.
      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(center);
      await tester.pumpAndSettle();

      viewer = tester.widget<InteractiveViewer>(viewerFinder);
      expect(
        viewer.transformationController!.value.getMaxScaleOnAxis(),
        closeTo(1.0, 0.01),
      );
      expect(viewer.panEnabled, isFalse);

      // Swiping back works immediately once reset to 1.0x.
      await tester.fling(
        find.byType(PageView),
        const Offset(300.0, 0.0),
        1000.0,
      );
      await tester.pumpAndSettle();
      expect(find.text("1 / 2"), findsOneWidget);
    },
  );

  testWidgets("VendingApp navigates from AppsPage to AppDetailPage on tap", (
    tester,
  ) async {
    final bootstrap = _createBootstrap(
      requestedPaths: [],
      cacheDirPath: tempDir.path,
      includeScreenshots: false,
    );
    addTearDown(bootstrap.dispose);

    await tester.pumpWidget(
      VendingApp(bootstrap: bootstrap, showOnboarding: false),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppsPage), findsOneWidget);
    await tester.tap(find.byType(AppListItem).first);
    await tester.pumpAndSettle();

    expect(find.byType(AppDetailPage), findsOneWidget);
    expect(find.text("О приложении"), findsOneWidget);
    expect(find.text("Сведения и сборки"), findsOneWidget);
    expect(find.text("Похожие приложения"), findsNothing);
  });

  testWidgets(
    "AppDetailPage renders cold-rehydrated update AppDownloaded as actionable and supports cancel",
    (tester) async {
      final cachedUpdateApk = File("${tempDir.path}/rehydrated_update.apk")
        ..writeAsBytesSync(const [1, 2, 3, 4]);
      final taskId = AndroidPackageInstallRepository.taskIdFor(
        _appInfo.packageName,
        _buildArm64.id,
      );

      fakePlatform.installedPackages[_appInfo.packageName] = const PackageInfo(
        packageName: "ru.itmo.myitmo",
        versionName: "1.0.0",
        versionCode: 10,
        longVersionCode: 10,
        installLocation: .auto,
      );
      final updateEngine = _RehydratingApkDownloadEngine(
        initialSnapshots: [
          ApkDownloadCompletedSnapshot(
            taskId: taskId,
            packageName: _appInfo.packageName,
            buildId: _buildArm64.id,
            file: cachedUpdateApk,
            versionCode: _buildArm64.versionCode,
          ),
        ],
      );
      final updateBootstrap = _createBootstrap(
        requestedPaths: [],
        cacheDirPath: tempDir.path,
        includeScreenshots: false,
        downloadEngineBuilder: (_) => updateEngine,
      );
      addTearDown(updateBootstrap.dispose);
      await updateBootstrap.packageInstallRepository.initialize();

      await tester.pumpWidget(
        _buildTestApp(
          bootstrap: updateBootstrap,
          home: const AppDetailPage(appId: _appId, initialApp: _appInfo),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("Установка..."), findsNothing);
      expect(find.text("Обновление..."), findsNothing);
      expect(
        find.text("Обновление скачано · Готово к установке"),
        findsOneWidget,
      );
      expect(find.text("Обновить"), findsOneWidget);
      expect(find.text("Отмена"), findsOneWidget);

      // Tapping Cancel discards cached APK + DB record and restores Installed UI.
      await tester.tap(find.text("Отмена"));
      await _pumpUntil(
        tester,
        () =>
            updateBootstrap.packageInstallRepository.statusOf(
              _appInfo.packageName,
            )
            is AppInstalled,
      );
      await tester.pumpAndSettle();
      expect(cachedUpdateApk.existsSync(), isFalse);
      expect(updateEngine.removedRecordIds, contains(taskId));
      expect(find.text("Удалить"), findsOneWidget);
      expect(find.text("Обновить"), findsOneWidget);
    },
  );

  testWidgets(
    "AppDetailPage installs cold-rehydrated fresh AppDownloaded without re-downloading",
    (tester) async {
      final taskId = AndroidPackageInstallRepository.taskIdFor(
        _appInfo.packageName,
        _buildArm64.id,
      );
      final cachedFreshApk = File("${tempDir.path}/rehydrated_fresh.apk")
        ..writeAsBytesSync(const [1, 2, 3, 4]);
      final freshEngine = _RehydratingApkDownloadEngine(
        initialSnapshots: [
          ApkDownloadCompletedSnapshot(
            taskId: taskId,
            packageName: _appInfo.packageName,
            buildId: _buildArm64.id,
            file: cachedFreshApk,
            versionCode: _buildArm64.versionCode,
          ),
        ],
      );
      final freshBootstrap = _createBootstrap(
        requestedPaths: [],
        cacheDirPath: tempDir.path,
        includeScreenshots: false,
        downloadEngineBuilder: (_) => freshEngine,
      );
      addTearDown(freshBootstrap.dispose);
      await freshBootstrap.packageInstallRepository.initialize();

      await tester.pumpWidget(
        _buildTestApp(
          bootstrap: freshBootstrap,
          home: const AppDetailPage(appId: _appId, initialApp: _appInfo),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("Установка..."), findsNothing);
      expect(find.text("Скачано · Готово к установке"), findsOneWidget);
      expect(find.text("Установить"), findsOneWidget);
      expect(find.text("Отмена"), findsOneWidget);

      await tester.tap(find.text("Установить"));
      await _pumpUntil(
        tester,
        () =>
            freshBootstrap.packageInstallRepository.statusOf(
              _appInfo.packageName,
            )
            is AppInstalled,
      );
      await tester.pumpAndSettle();

      expect(freshEngine.enqueuedRequests, isEmpty);
      expect(cachedFreshApk.existsSync(), isFalse);
      expect(freshEngine.removedRecordIds, contains(taskId));
      expect(find.text("Открыть"), findsOneWidget);
      expect(find.text("Удалить"), findsOneWidget);
    },
  );

  testWidgets(
    "VendingApp defers auto-install when download completes while app is paused and installs on resume",
    (tester) async {
      final downloadController = StreamController<ApkDownloadUpdate>.broadcast();
      final downloadEnqueued = Completer<ApkDownloadRequest>();
      final fakeEngine = _ControllableApkDownloadEngine(
        controller: downloadController,
        onEnqueue: (request) {
          if (!downloadEnqueued.isCompleted) {
            downloadEnqueued.complete(request);
          }
          return true;
        },
      );
      addTearDown(downloadController.close);

      final bootstrap = _createBootstrap(
        requestedPaths: [],
        cacheDirPath: tempDir.path,
        includeScreenshots: false,
        downloadEngineBuilder: (_) => fakeEngine,
      );
      addTearDown(bootstrap.dispose);

      await tester.pumpWidget(
        VendingApp(bootstrap: bootstrap, showOnboarding: false),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(AppListItem).first);
      await tester.pumpAndSettle();
      expect(find.byType(AppDetailPage), findsOneWidget);

      await tester.tap(find.text("Установить"));
      final request = await downloadEnqueued.future;
      await tester.pump();

      // Background the app before the download finishes.
      tester.binding.handleAppLifecycleStateChanged(.paused);
      await tester.pump();

      final apkFile = File("${tempDir.path}/bg_completed.apk")
        ..writeAsBytesSync(const [1, 2, 3, 4]);
      downloadController.add(
        ApkDownloadCompleted(
          taskId: request.taskId,
          packageName: request.packageName,
          buildId: request.buildId,
          file: apkFile,
          versionCode: request.versionCode,
        ),
      );
      await _pumpUntil(
        tester,
        () =>
            bootstrap.packageInstallRepository.statusOf(_appInfo.packageName)
                is AppDownloaded,
      );
      await tester.pump();

      expect(fakePlatform.installCallCount, 0);
      expect(
        bootstrap.packageInstallRepository.statusOf(_appInfo.packageName),
        isA<AppDownloaded>(),
      );

      // Resume app -> deferred auto-install now launches in foreground cleanly.
      tester.binding.handleAppLifecycleStateChanged(.resumed);
      await _pumpUntil(
        tester,
        () =>
            bootstrap.packageInstallRepository.statusOf(_appInfo.packageName)
                is AppInstalled,
      );
      await tester.pumpAndSettle();

      expect(fakePlatform.installCallCount, 1);
      expect(find.text("Открыть"), findsOneWidget);
      expect(find.text("Удалить"), findsOneWidget);
    },
  );
}

class _ControllableApkDownloadEngine implements ApkDownloadEngine {
  new({required this.controller, required this.onEnqueue});

  final StreamController<ApkDownloadUpdate> controller;
  final bool Function(ApkDownloadRequest request) onEnqueue;

  @override
  Stream<ApkDownloadUpdate> get updates => controller.stream;

  @override
  Future<List<ApkDownloadSnapshot>> initialize() async => const [];

  @override
  Future<bool> enqueue(ApkDownloadRequest request) async => onEnqueue(request);

  @override
  Future<void> cancel(String taskId) async {}

  @override
  Future<void> removeRecord(String taskId) async {}

  @override
  Future<File?> resolveApkFile(String fileName) async => null;

  @override
  Future<bool> hasNotificationPermission() async => true;

  @override
  Future<bool> requestNotificationPermission() async => true;

  @override
  Future<void> dispose() async {}
}
