import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:android_package_installer_manager/android_package_installer_manager.dart';
import 'package:app/data/data.dart';
import 'package:background_downloader/background_downloader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _FakeApkDownloadEngine implements ApkDownloadEngine {
  final StreamController<ApkDownloadUpdate> controller =
      StreamController<ApkDownloadUpdate>.broadcast();
  List<ApkDownloadSnapshot> initialSnapshots = const [];
  final List<ApkDownloadRequest> enqueuedRequests = [];
  final List<String> canceledTaskIds = [];
  final List<String> removedRecordIds = [];
  final Map<String, File> resolvedFiles = {};
  bool enqueueResult = true;
  Future<bool> Function(ApkDownloadRequest request)? onEnqueue;
  bool notificationPermissionGranted = false;
  int initializeCalls = 0;
  int requestNotificationCalls = 0;
  bool disposed = false;

  @override
  Stream<ApkDownloadUpdate> get updates => controller.stream;

  @override
  Future<List<ApkDownloadSnapshot>> initialize() async {
    initializeCalls += 1;
    return initialSnapshots;
  }

  @override
  Future<bool> enqueue(ApkDownloadRequest request) async {
    enqueuedRequests.add(request);
    if (onEnqueue case final handler?) {
      return await handler(request);
    }
    return enqueueResult;
  }

  @override
  Future<void> cancel(String taskId) async {
    canceledTaskIds.add(taskId);
  }

  @override
  Future<void> removeRecord(String taskId) async {
    removedRecordIds.add(taskId);
  }

  @override
  Future<File?> resolveApkFile(String fileName) async =>
      resolvedFiles[fileName];

  @override
  Future<bool> hasNotificationPermission() async =>
      notificationPermissionGranted;

  @override
  Future<bool> requestNotificationPermission() async {
    requestNotificationCalls += 1;
    notificationPermissionGranted = true;
    return true;
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    await controller.close();
  }
}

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
        final buildRepo = BuildRepository(apiClient: apiClient);
        final repo = AndroidPackageInstallRepository(
          buildRepository: buildRepo,
          packageManagerRepository: pmRepo,
          downloadEngine: StreamingApkDownloader(
            buildRepository: buildRepo,
            downloadsDirectoryProvider: () => Directory("${tempDir.path}/apks"),
            progressThrottleInterval: Duration.zero,
          ),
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
      final buildRepo = BuildRepository(apiClient: apiClient);
      final repo = AndroidPackageInstallRepository(
        buildRepository: buildRepo,
        packageManagerRepository: pmRepo,
        downloadEngine: StreamingApkDownloader(
          buildRepository: buildRepo,
          downloadsDirectoryProvider: () => Directory("${tempDir.path}/apks"),
          progressThrottleInterval: Duration.zero,
        ),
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
      // Let any asynchronous file-handle teardown finish and confirm zero
      // `.apk.part` files remain on disk.
      await Future<void>.delayed(const Duration(milliseconds: 25));
      final leftoverParts = apksDir.existsSync()
          ? apksDir.listSync().where((e) => e.path.endsWith(".part")).toList()
          : const <FileSystemEntity>[];
      expect(leftoverParts, isEmpty);
    });

    test(
      "repeated rapid update start/cancel cycles leave zero .apk.part files on disk",
      () async {
        fakePlatform.installedPackages[app.packageName] = const PackageInfo(
          packageName: "ru.itmo.supercalc",
          versionName: "1.0.0",
          versionCode: 1,
          longVersionCode: 1,
          installLocation: .auto,
        );

        final controllers = <StreamController<List<int>>>[];
        final apiClient = VendingApiClient(
          baseUri: Uri.parse("https://itmo.market"),
          httpClient: MockClient.streaming((request, _) async {
            final controller = StreamController<List<int>>();
            controllers.add(controller);
            scheduleMicrotask(() {
              if (!controller.isClosed) {
                controller.add(const [1, 2, 3, 4]);
              }
            });
            return http.StreamedResponse(
              controller.stream,
              200,
              contentLength: 1024,
            );
          }),
        );
        addTearDown(() async {
          for (final controller in controllers) {
            if (!controller.isClosed) {
              await controller.close();
            }
          }
          apiClient.close();
        });

        final pmRepo = AndroidPackageManagerRepository(isAndroidPlatform: true);
        final buildRepo = BuildRepository(apiClient: apiClient);
        final repo = AndroidPackageInstallRepository(
          buildRepository: buildRepo,
          packageManagerRepository: pmRepo,
          downloadEngine: StreamingApkDownloader(
            buildRepository: buildRepo,
            downloadsDirectoryProvider: () => Directory("${tempDir.path}/apks"),
            progressThrottleInterval: Duration.zero,
          ),
        );
        addTearDown(repo.dispose);

        await repo.syncInstalledPackages([app.packageName]);
        for (var i = 0; i < 8; i++) {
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
        }

        await Future<void>.delayed(const Duration(milliseconds: 50));
        final apksDir = Directory("${tempDir.path}/apks");
        final leftoverFiles = apksDir.existsSync()
            ? apksDir.listSync().toList()
            : const <FileSystemEntity>[];
        expect(leftoverFiles, isEmpty);
      },
    );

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
      final buildRepo = BuildRepository(apiClient: apiClient);
      final repo = AndroidPackageInstallRepository(
        buildRepository: buildRepo,
        packageManagerRepository: pmRepo,
        downloadEngine: StreamingApkDownloader(
          buildRepository: buildRepo,
          downloadsDirectoryProvider: () => Directory("${tempDir.path}/apks"),
          progressThrottleInterval: Duration.zero,
        ),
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
          contains("настройках Android"),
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
      final buildRepo = BuildRepository(apiClient: apiClient);
      final repo = AndroidPackageInstallRepository(
        buildRepository: buildRepo,
        packageManagerRepository: pmRepo,
        downloadEngine: StreamingApkDownloader(
          buildRepository: buildRepo,
          downloadsDirectoryProvider: () => Directory("${tempDir.path}/apks"),
          progressThrottleInterval: Duration.zero,
        ),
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

  group("AndroidPackageInstallRepository with ApkDownloadEngine", () {
    test(
      "rehydrates active and completed downloads from persistent database on initialize",
      () async {
        final completedFile = File("${tempDir.path}/completed.apk")
          ..writeAsBytesSync(const [1, 2, 3, 4, 5, 6, 7, 8]);
        final fakeEngine = _FakeApkDownloadEngine()
          ..initialSnapshots = [
            ApkDownloadActiveSnapshot(
              taskId: AndroidPackageInstallRepository.taskIdFor(
                app.packageName,
                buildV2.id,
              ),
              packageName: app.packageName,
              buildId: buildV2.id,
              progress: 0.42,
            ),
            ApkDownloadCompletedSnapshot(
              taskId: AndroidPackageInstallRepository.taskIdFor(
                "ru.itmo.ready",
                buildV1.id,
              ),
              packageName: "ru.itmo.ready",
              buildId: buildV1.id,
              file: completedFile,
            ),
          ];

        final apiClient = VendingApiClient(
          baseUri: Uri.parse("https://itmo.market"),
          httpClient: MockClient(
            (_) async => http.Response("{}", 200),
          ),
        );
        addTearDown(apiClient.close);

        final repo = AndroidPackageInstallRepository(
          buildRepository: BuildRepository(apiClient: apiClient),
          packageManagerRepository: AndroidPackageManagerRepository(
            isAndroidPlatform: true,
          ),
          downloadEngine: fakeEngine,
        );
        addTearDown(repo.dispose);

        await repo.initialize();
        // Subsequent initialize calls are idempotent.
        await repo.initialize();
        expect(fakeEngine.initializeCalls, 1);

        expect(
          repo.statusOf(app.packageName),
          AppDownloading(buildId: buildV2.id, progress: 0.42),
        );
        expect(
          repo.statusOf("ru.itmo.ready"),
          AppDownloaded(buildId: buildV1.id, apkUri: completedFile.uri),
        );
      },
    );

    test(
      "enqueues download, preserves progress on indeterminate updates, cleans DB record on install, and does not cancel active tasks on dispose",
      () async {
        final fakeEngine = _FakeApkDownloadEngine();
        final apiClient = VendingApiClient(
          baseUri: Uri.parse("https://itmo.market"),
          httpClient: MockClient((_) async => http.Response("{}", 200)),
        );
        addTearDown(apiClient.close);

        final repo = AndroidPackageInstallRepository(
          buildRepository: BuildRepository(apiClient: apiClient),
          packageManagerRepository: AndroidPackageManagerRepository(
            isAndroidPlatform: true,
          ),
          downloadEngine: fakeEngine,
        );

        await repo.startDownload(app: app, build: buildV2);
        expect(fakeEngine.enqueuedRequests, hasLength(1));
        final request = fakeEngine.enqueuedRequests.single;
        expect(
          request.taskId,
          AndroidPackageInstallRepository.taskIdFor(
            app.packageName,
            buildV2.id,
          ),
        );
        expect(
          request.downloadUri,
          Uri.parse("https://itmo.market/api/v1/builds/${buildV2.id}/download"),
        );
        expect(
          request.fileName,
          AndroidPackageInstallRepository.apkFileNameFor(
            app.packageName,
            buildV2.id,
          ),
        );

        // Progress advances to 0.65, then an indeterminate update (e.g. running/retry)
        // preserves the last known progress rather than snapping back to 0.0.
        fakeEngine.controller.add(
          ApkDownloadProgress(
            taskId: request.taskId,
            packageName: app.packageName,
            buildId: buildV2.id,
            progress: 0.65,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(
          repo.statusOf(app.packageName),
          AppDownloading(buildId: buildV2.id, progress: 0.65),
        );

        fakeEngine.controller.add(
          ApkDownloadProgress(
            taskId: request.taskId,
            packageName: app.packageName,
            buildId: buildV2.id,
            progress: null,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(
          repo.statusOf(app.packageName),
          AppDownloading(buildId: buildV2.id, progress: 0.65),
        );

        // Complete download and install -> removes DB record and cached APK.
        final apkFile = File("${tempDir.path}/${request.fileName}")
          ..writeAsBytesSync(const [1, 2, 3, 4, 5, 6, 7, 8]);
        fakeEngine.controller.add(
          ApkDownloadCompleted(
            taskId: request.taskId,
            packageName: app.packageName,
            buildId: buildV2.id,
            file: apkFile,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(
          repo.statusOf(app.packageName),
          AppDownloaded(buildId: buildV2.id, apkUri: apkFile.uri),
        );

        await repo.install(app: app, build: buildV2);
        expect(apkFile.existsSync(), isFalse);
        expect(fakeEngine.removedRecordIds, [request.taskId]);

        // Start another download and dispose -> OS background download MUST NOT be canceled.
        await repo.startDownload(app: app, build: buildV1);
        await repo.dispose();
        expect(fakeEngine.disposed, isTrue);
        expect(fakeEngine.canceledTaskIds, isEmpty);
      },
    );

    test(
      "reports failure when enqueue is rejected and delegates notification permissions",
      () async {
        final fakeEngine = _FakeApkDownloadEngine()..enqueueResult = false;
        final apiClient = VendingApiClient(
          baseUri: Uri.parse("https://itmo.market"),
          httpClient: MockClient((_) async => http.Response("{}", 200)),
        );
        addTearDown(apiClient.close);

        final repo = AndroidPackageInstallRepository(
          buildRepository: BuildRepository(apiClient: apiClient),
          packageManagerRepository: AndroidPackageManagerRepository(
            isAndroidPlatform: true,
          ),
          downloadEngine: fakeEngine,
        );
        addTearDown(repo.dispose);

        await repo.startDownload(app: app, build: buildV2);
        expect(repo.statusOf(app.packageName), isA<AppInstallFailed>());

        expect(await repo.hasNotificationPermission(), isFalse);
        expect(await repo.requestNotificationPermission(), isTrue);
        expect(await repo.hasNotificationPermission(), isTrue);
        expect(fakeEngine.requestNotificationCalls, 1);
      },
    );

    test(
      "canceling during in-flight enqueue cancels once enqueue completes and deletes any late completed APK",
      () async {
        fakePlatform.installedPackages[app.packageName] = const PackageInfo(
          packageName: "ru.itmo.supercalc",
          versionName: "1.0.0",
          versionCode: 1,
          longVersionCode: 1,
          installLocation: .auto,
        );

        final enqueueCompleter = Completer<bool>();
        final fakeEngine = _FakeApkDownloadEngine()
          ..onEnqueue = (_) => enqueueCompleter.future;
        final apiClient = VendingApiClient(
          baseUri: Uri.parse("https://itmo.market"),
          httpClient: MockClient((_) async => http.Response("{}", 200)),
        );
        addTearDown(apiClient.close);

        final repo = AndroidPackageInstallRepository(
          buildRepository: BuildRepository(apiClient: apiClient),
          packageManagerRepository: AndroidPackageManagerRepository(
            isAndroidPlatform: true,
          ),
          downloadEngine: fakeEngine,
        );
        addTearDown(repo.dispose);

        await repo.syncInstalledPackages([app.packageName]);
        final startFuture = repo.startDownload(app: app, build: buildV2);
        await Future<void>.delayed(Duration.zero);

        // Cancel before `enqueue()` resolves.
        await repo.cancelDownload(packageName: app.packageName);
        expect(
          repo.statusOf(app.packageName),
          const AppInstalled(
            installedVersionName: "1.0.0",
            installedVersionCode: 1,
          ),
        );

        // Once enqueue finishes, repository immediately cancels the task.
        enqueueCompleter.complete(true);
        await startFuture;
        final expectedTaskId = AndroidPackageInstallRepository.taskIdFor(
          app.packageName,
          buildV2.id,
        );
        expect(fakeEngine.canceledTaskIds, contains(expectedTaskId));

        // Late progress and completion events for the canceled task are ignored
        // and any late file is deleted from disk.
        fakeEngine.controller.add(
          ApkDownloadProgress(
            taskId: expectedTaskId,
            packageName: app.packageName,
            buildId: buildV2.id,
            progress: 0.5,
          ),
        );
        final lateApk = File("${tempDir.path}/late_canceled.apk")
          ..writeAsBytesSync(const [1, 2, 3, 4]);
        fakeEngine.controller.add(
          ApkDownloadCompleted(
            taskId: expectedTaskId,
            packageName: app.packageName,
            buildId: buildV2.id,
            file: lateApk,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(
          repo.statusOf(app.packageName),
          const AppInstalled(
            installedVersionName: "1.0.0",
            installedVersionCode: 1,
          ),
        );
        expect(lateApk.existsSync(), isFalse);
        expect(fakeEngine.removedRecordIds, contains(expectedTaskId));
      },
    );

    test(
      "initialize discards rehydrated completed APK when version is already installed",
      () async {
        fakePlatform.installedPackages[app.packageName] = const PackageInfo(
          packageName: "ru.itmo.supercalc",
          versionName: "2.0.0",
          versionCode: 2,
          longVersionCode: 2,
          installLocation: .auto,
        );

        final staleApk = File("${tempDir.path}/stale_v2.apk")
          ..writeAsBytesSync(const [1, 2, 3, 4, 5, 6, 7, 8]);
        final taskId = AndroidPackageInstallRepository.taskIdFor(
          app.packageName,
          buildV2.id,
        );
        final fakeEngine = _FakeApkDownloadEngine()
          ..initialSnapshots = [
            ApkDownloadCompletedSnapshot(
              taskId: taskId,
              packageName: app.packageName,
              buildId: buildV2.id,
              file: staleApk,
              versionCode: buildV2.versionCode,
            ),
          ];

        final apiClient = VendingApiClient(
          baseUri: Uri.parse("https://itmo.market"),
          httpClient: MockClient((_) async => http.Response("{}", 200)),
        );
        addTearDown(apiClient.close);

        final repo = AndroidPackageInstallRepository(
          buildRepository: BuildRepository(apiClient: apiClient),
          packageManagerRepository: AndroidPackageManagerRepository(
            isAndroidPlatform: true,
          ),
          downloadEngine: fakeEngine,
        );
        addTearDown(repo.dispose);

        await repo.initialize();

        expect(staleApk.existsSync(), isFalse);
        expect(fakeEngine.removedRecordIds, contains(taskId));
        expect(
          repo.statusOf(app.packageName),
          const AppInstalled(
            installedVersionName: "2.0.0",
            installedVersionCode: 2,
          ),
        );
      },
    );

    test(
      "install clears persistent DB record on failureAborted and deletes APK + record on failureInvalid",
      () async {
        final taskId = AndroidPackageInstallRepository.taskIdFor(
          app.packageName,
          buildV2.id,
        );
        final apkFile = File("${tempDir.path}/abort_and_invalid.apk")
          ..writeAsBytesSync(const [1, 2, 3, 4, 5, 6, 7, 8]);
        final fakeEngine = _FakeApkDownloadEngine()
          ..initialSnapshots = [
            ApkDownloadCompletedSnapshot(
              taskId: taskId,
              packageName: app.packageName,
              buildId: buildV2.id,
              file: apkFile,
              versionCode: buildV2.versionCode,
            ),
          ];

        final apiClient = VendingApiClient(
          baseUri: Uri.parse("https://itmo.market"),
          httpClient: MockClient((_) async => http.Response("{}", 200)),
        );
        addTearDown(apiClient.close);

        final repo = AndroidPackageInstallRepository(
          buildRepository: BuildRepository(apiClient: apiClient),
          packageManagerRepository: AndroidPackageManagerRepository(
            isAndroidPlatform: true,
          ),
          downloadEngine: fakeEngine,
        );
        addTearDown(repo.dispose);

        await repo.initialize();
        expect(repo.statusOf(app.packageName), isA<AppDownloaded>());

        fakePlatform.onInstall = (_, _) async => .failureAborted;
        await repo.install(app: app, build: buildV2);
        expect(fakeEngine.removedRecordIds, [taskId]);
        expect(repo.statusOf(app.packageName), const AppNotInstalled());
        expect(apkFile.existsSync(), isTrue);

        fakeEngine.removedRecordIds.clear();
        fakePlatform.onInstall = (_, _) async => .failureInvalid;
        await repo.install(app: app, build: buildV2);
        expect(fakeEngine.removedRecordIds, [taskId]);
        expect(apkFile.existsSync(), isFalse);
        expect(repo.statusOf(app.packageName), isA<AppInstallFailed>());
      },
    );

    test(
      "cancelDownload deletes cached AppDownloaded APK and removes DB record",
      () async {
        fakePlatform.installedPackages[app.packageName] = const PackageInfo(
          packageName: "ru.itmo.supercalc",
          versionName: "1.0.0",
          versionCode: 1,
          longVersionCode: 1,
          installLocation: .auto,
        );

        final taskId = AndroidPackageInstallRepository.taskIdFor(
          app.packageName,
          buildV2.id,
        );
        final cachedApk = File("${tempDir.path}/discard_me.apk")
          ..writeAsBytesSync(const [1, 2, 3, 4, 5, 6, 7, 8]);
        final fakeEngine = _FakeApkDownloadEngine()
          ..initialSnapshots = [
            ApkDownloadCompletedSnapshot(
              taskId: taskId,
              packageName: app.packageName,
              buildId: buildV2.id,
              file: cachedApk,
              versionCode: buildV2.versionCode,
            ),
          ];

        final apiClient = VendingApiClient(
          baseUri: Uri.parse("https://itmo.market"),
          httpClient: MockClient((_) async => http.Response("{}", 200)),
        );
        addTearDown(apiClient.close);

        final repo = AndroidPackageInstallRepository(
          buildRepository: BuildRepository(apiClient: apiClient),
          packageManagerRepository: AndroidPackageManagerRepository(
            isAndroidPlatform: true,
          ),
          downloadEngine: fakeEngine,
        );
        addTearDown(repo.dispose);

        await repo.initialize();
        expect(repo.statusOf(app.packageName), isA<AppDownloaded>());

        await repo.cancelDownload(packageName: app.packageName);
        expect(cachedApk.existsSync(), isFalse);
        expect(fakeEngine.removedRecordIds, contains(taskId));
        expect(
          repo.statusOf(app.packageName),
          const AppInstalled(
            installedVersionName: "1.0.0",
            installedVersionCode: 1,
          ),
        );
      },
    );

    test(
      "syncInstalledPackages reconciles stuck installing, uninstalling, and missing downloaded APK states",
      () async {
        final taskId = AndroidPackageInstallRepository.taskIdFor(
          app.packageName,
          buildV2.id,
        );
        final apkFile = File("${tempDir.path}/stuck_install.apk")
          ..writeAsBytesSync(const [1, 2, 3, 4, 5, 6, 7, 8]);
        final fakeEngine = _FakeApkDownloadEngine()
          ..initialSnapshots = [
            ApkDownloadCompletedSnapshot(
              taskId: taskId,
              packageName: app.packageName,
              buildId: buildV2.id,
              file: apkFile,
              versionCode: buildV2.versionCode,
            ),
          ];

        final apiClient = VendingApiClient(
          baseUri: Uri.parse("https://itmo.market"),
          httpClient: MockClient((_) async => http.Response("{}", 200)),
        );
        addTearDown(apiClient.close);

        final repo = AndroidPackageInstallRepository(
          buildRepository: BuildRepository(apiClient: apiClient),
          packageManagerRepository: AndroidPackageManagerRepository(
            isAndroidPlatform: true,
          ),
          downloadEngine: fakeEngine,
        );
        addTearDown(repo.dispose);

        await repo.initialize();

        // Simulate Android PackageInstaller never firing a broadcast after install.
        final hangingInstall = Completer<PackageInstallerStatus>();
        fakePlatform.onInstall = (_, _) => hangingInstall.future;
        final installFuture = repo.install(app: app, build: buildV2);
        await Future<void>.delayed(Duration.zero);
        expect(
          repo.statusOf(app.packageName),
          AppInstalling(buildId: buildV2.id, progress: null),
        );

        // PackageManager already reports v2 installed -> sync reconciles immediately.
        fakePlatform.installedPackages[app.packageName] = const PackageInfo(
          packageName: "ru.itmo.supercalc",
          versionName: "2.0.0",
          versionCode: 2,
          longVersionCode: 2,
          installLocation: .auto,
        );
        await repo.syncInstalledPackages([app.packageName]);
        expect(
          repo.statusOf(app.packageName),
          const AppInstalled(
            installedVersionName: "2.0.0",
            installedVersionCode: 2,
          ),
        );
        expect(apkFile.existsSync(), isFalse);
        expect(fakeEngine.removedRecordIds, contains(taskId));

        // Late callback from the superseded session must not clobber AppInstalled.
        hangingInstall.complete(.failureAborted);
        await installFuture;
        expect(
          repo.statusOf(app.packageName),
          const AppInstalled(
            installedVersionName: "2.0.0",
            installedVersionCode: 2,
          ),
        );

        // Simulate hanging uninstall reconciled once package disappears.
        final hangingUninstall = Completer<PackageInstallerStatus>();
        fakePlatform.onUninstall = (_) => hangingUninstall.future;
        final uninstallFuture = repo.uninstall(packageName: app.packageName);
        await Future<void>.delayed(Duration.zero);
        expect(repo.statusOf(app.packageName), const AppUninstalling());

        fakePlatform.installedPackages.remove(app.packageName);
        await repo.syncInstalledPackages([app.packageName]);
        expect(repo.statusOf(app.packageName), const AppNotInstalled());

        hangingUninstall.complete(.failureAborted);
        await uninstallFuture;
        expect(repo.statusOf(app.packageName), const AppNotInstalled());

        // Simulate an externally deleted downloaded APK reconciled by sync.
        final vanishedApk = File("${tempDir.path}/vanished.apk")
          ..writeAsBytesSync(const [1, 2, 3, 4]);
        final vanishTaskId = AndroidPackageInstallRepository.taskIdFor(
          app.packageName,
          buildV1.id,
        );
        fakeEngine.controller.add(
          ApkDownloadCompleted(
            taskId: vanishTaskId,
            packageName: app.packageName,
            buildId: buildV1.id,
            file: vanishedApk,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(repo.statusOf(app.packageName), isA<AppDownloaded>());

        vanishedApk.deleteSync();
        await repo.syncInstalledPackages([app.packageName]);
        expect(repo.statusOf(app.packageName), const AppNotInstalled());
        expect(fakeEngine.removedRecordIds, contains(vanishTaskId));
      },
    );

    test(
      "install times out cleanly when PackageInstaller never returns a status",
      () async {
        final taskId = AndroidPackageInstallRepository.taskIdFor(
          app.packageName,
          buildV2.id,
        );
        final apkFile = File("${tempDir.path}/timeout.apk")
          ..writeAsBytesSync(const [1, 2, 3, 4, 5, 6, 7, 8]);
        final fakeEngine = _FakeApkDownloadEngine()
          ..initialSnapshots = [
            ApkDownloadCompletedSnapshot(
              taskId: taskId,
              packageName: app.packageName,
              buildId: buildV2.id,
              file: apkFile,
              versionCode: buildV2.versionCode,
            ),
          ];

        final apiClient = VendingApiClient(
          baseUri: Uri.parse("https://itmo.market"),
          httpClient: MockClient((_) async => http.Response("{}", 200)),
        );
        addTearDown(apiClient.close);

        final repo = AndroidPackageInstallRepository(
          buildRepository: BuildRepository(apiClient: apiClient),
          packageManagerRepository: AndroidPackageManagerRepository(
            isAndroidPlatform: true,
          ),
          downloadEngine: fakeEngine,
          installTimeout: const Duration(milliseconds: 25),
        );
        addTearDown(repo.dispose);

        await repo.initialize();
        fakePlatform.onInstall = (_, _) =>
            Completer<PackageInstallerStatus>().future;

        await repo.install(app: app, build: buildV2);
        expect(
          repo.statusOf(app.packageName),
          isA<AppInstallFailed>().having(
            (s) => s.message,
            "message",
            contains("Превышено время ожидания"),
          ),
        );
        expect(fakeEngine.removedRecordIds, contains(taskId));
      },
    );

    test(
      "install checks missing unknown-apps permission before invoking PackageInstaller and preserves APK",
      () async {
        final taskId = AndroidPackageInstallRepository.taskIdFor(
          app.packageName,
          buildV2.id,
        );
        final apkFile = File("${tempDir.path}/needs_perm.apk")
          ..writeAsBytesSync(const [1, 2, 3, 4, 5, 6, 7, 8]);
        final fakeEngine = _FakeApkDownloadEngine()
          ..initialSnapshots = [
            ApkDownloadCompletedSnapshot(
              taskId: taskId,
              packageName: app.packageName,
              buildId: buildV2.id,
              file: apkFile,
              versionCode: buildV2.versionCode,
            ),
          ];

        final apiClient = VendingApiClient(
          baseUri: Uri.parse("https://itmo.market"),
          httpClient: MockClient((_) async => http.Response("{}", 200)),
        );
        addTearDown(apiClient.close);

        final repo = AndroidPackageInstallRepository(
          buildRepository: BuildRepository(apiClient: apiClient),
          packageManagerRepository: AndroidPackageManagerRepository(
            isAndroidPlatform: true,
          ),
          downloadEngine: fakeEngine,
        );
        addTearDown(repo.dispose);

        await repo.initialize();
        fakePlatform
          ..canInstallPackages = false
          ..onInstall = (_, _) async => .failureInvalid;

        await repo.install(app: app, build: buildV2);

        expect(fakePlatform.installCalls, isEmpty);
        expect(apkFile.existsSync(), isTrue);
        expect(fakeEngine.removedRecordIds, contains(taskId));
        expect(
          repo.statusOf(app.packageName),
          isA<AppInstallFailed>().having(
            (s) => s.message,
            "message",
            contains("Нет разрешения на установку неизвестных приложений"),
          ),
        );
      },
    );
  });

  group("BackgroundApkDownloader", () {
    test(
      "buildDownloadTask configures applicationSupport storage, group, UIDT hints, and JSON metadata",
      () {
        final engine = BackgroundApkDownloader();
        final request = ApkDownloadRequest(
          taskId: "apk_ru.itmo.supercalc_build1",
          packageName: app.packageName,
          appId: app.id,
          appName: app.name,
          buildId: buildV2.id,
          versionName: buildV2.versionName,
          versionCode: buildV2.versionCode,
          downloadUri: Uri.parse(
            "https://itmo.market/api/v1/builds/${buildV2.id}/download",
          ),
          fileName: "ru.itmo.supercalc_build1.apk",
          expectedSizeBytes: buildV2.sizeInBytes,
        );

        final task = engine.buildDownloadTask(request);
        expect(task.taskId, request.taskId);
        expect(task.url, request.downloadUri.toString());
        expect(task.filename, request.fileName);
        expect(task.directory, BackgroundApkDownloader.apkDownloadsDirectory);
        expect(task.baseDirectory, BaseDirectory.applicationSupport);
        expect(task.group, BackgroundApkDownloader.apkDownloadsGroup);
        expect(task.updates, Updates.statusAndProgress);
        expect(task.retries, 3);
        expect(task.allowPause, isTrue);
        expect(task.priority, 0);
        expect(
          task.transferHints,
          const {TransferHint.userInitiated, TransferHint.largeFile},
        );
        expect(task.stallTimeout, const Duration(seconds: 45));
        expect(task.displayName, app.name);

        final parsed = BackgroundApkDownloader.parseMetadata(task.metaData);
        expect(parsed, isNotNull);
        expect(parsed!.packageName, app.packageName);
        expect(parsed.buildId, buildV2.id);
        expect(parsed.appId, app.id);
        expect(parsed.appName, app.name);
        expect(parsed.versionName, buildV2.versionName);
        expect(parsed.versionCode, buildV2.versionCode);
      },
    );

    test(
      "sanitizeProgress filters negative sentinels and clamps valid bounds",
      () {
        expect(BackgroundApkDownloader.sanitizeProgress(progressFailed), isNull);
        expect(
          BackgroundApkDownloader.sanitizeProgress(progressCanceled),
          isNull,
        );
        expect(
          BackgroundApkDownloader.sanitizeProgress(progressNotFound),
          isNull,
        );
        expect(
          BackgroundApkDownloader.sanitizeProgress(progressWaitingToRetry),
          isNull,
        );
        expect(BackgroundApkDownloader.sanitizeProgress(progressPaused), isNull);
        expect(BackgroundApkDownloader.sanitizeProgress(double.nan), isNull);
        expect(
          BackgroundApkDownloader.sanitizeProgress(double.infinity),
          isNull,
        );
        expect(BackgroundApkDownloader.sanitizeProgress(0.0), 0.0);
        expect(BackgroundApkDownloader.sanitizeProgress(0.5), 0.5);
        expect(BackgroundApkDownloader.sanitizeProgress(1.0), 1.0);
        expect(BackgroundApkDownloader.sanitizeProgress(1.5), 1.0);
      },
    );

    test("parseMetadata rejects empty and malformed payloads safely", () {
      expect(BackgroundApkDownloader.parseMetadata(""), isNull);
      expect(BackgroundApkDownloader.parseMetadata("not-json"), isNull);
      expect(BackgroundApkDownloader.parseMetadata("[]"), isNull);
      expect(
        BackgroundApkDownloader.parseMetadata('{"packageName":"a"}'),
        isNull,
      );
      expect(
        BackgroundApkDownloader.parseMetadata(
          '{"packageName":"","buildId":"b"}',
        ),
        isNull,
      );
    });

    test("describeTaskException maps typed background_downloader errors", () {
      expect(
        BackgroundApkDownloader.describeTaskException(
          TaskHttpException("Bad Gateway", 502),
        ),
        "Ошибка сервера (HTTP 502) при скачивании.",
      );
      expect(
        BackgroundApkDownloader.describeTaskException(
          TaskConnectionException("Socket closed"),
        ),
        "Ошибка соединения: Socket closed",
      );
      expect(
        BackgroundApkDownloader.describeTaskException(
          TaskFileSystemException("No space left on device"),
        ),
        "Ошибка хранилища: No space left on device",
      );
      expect(
        BackgroundApkDownloader.describeTaskException(
          TaskResumeException("ETag changed"),
        ),
        "Не удалось возобновить скачивание. Попробуйте снова.",
      );
      expect(
        BackgroundApkDownloader.describeTaskException(
          TaskUrlException("Bad URI"),
        ),
        "Некорректная ссылка для скачивания APK.",
      );
      expect(
        BackgroundApkDownloader.describeTaskException(
          null,
          responseStatusCode: 503,
        ),
        "Ошибка скачивания (HTTP 503).",
      );
    });
  });
}
