import 'dart:convert';

import 'package:app/data/api/vending_api_client.dart';
import 'package:app/data/api/vending_exception.dart';
import 'package:app/prototype/blocs/blocs.dart';
import 'package:app/data/models/models.dart';
import 'package:app/prototype/repositories/repositories.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _json(Object body, {int statusCode = 200}) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  statusCode,
  headers: const {"content-type": "application/json"},
);

const _toolsCategory = AppCategory(
  id: "22222222-2222-4222-8222-222222222223",
  name: "Инструменты",
  slug: "tools",
  appsCount: 2,
);

const _appId = "11111111-1111-4111-8111-111111111101";

const _appInfo = AppInfo(
  id: _appId,
  name: "SuperCalc",
  shortDescription: "Fast scientific calculator",
  fullDescription: "Full description",
  ageRating: 0,
  categoryId: "22222222-2222-4222-8222-222222222223",
  developer: "ITMO",
  packageName: "ru.itmo.supercalc",
);

const _similarApp = AppInfo(
  id: "11111111-1111-4111-8111-111111111102",
  name: "QuickNotes",
  shortDescription: "Notes",
  fullDescription: "Notes full",
  ageRating: 6,
  categoryId: "22222222-2222-4222-8222-222222222223",
  developer: "ITMO",
  packageName: "ru.itmo.quicknotes",
);

final _buildUniversal = AppBuild(
  id: "33333333-3333-4333-8333-333333333302",
  appId: _appInfo.id,
  versionName: "1.0.0",
  versionCode: 1,
  architecture: "universal",
  fileName: "1.0.0-universal.apk",
  sizeInBytes: 1000,
  createdAt: DateTime.utc(2026, 12, 17, 10),
);

final _buildArm64 = AppBuild(
  id: "33333333-3333-4333-8333-333333333301",
  appId: _appInfo.id,
  versionName: "2.0.0",
  versionCode: 2,
  architecture: "arm64-v8a",
  fileName: "2.0.0-arm64-v8a.apk",
  sizeInBytes: 2000,
  createdAt: DateTime.utc(2026, 12, 17, 12),
);

void main() {
  group("AppDetailBloc", () {
    AppDetailBloc buildDetailBloc({bool notFound = false}) {
      final apiClient = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient((request) async {
          if (notFound) {
            return _json({"detail": "App not found"}, statusCode: 404);
          }
          switch ((request.method, request.url.path)) {
            case ("GET", "/api/v1/apps/$_appId"):
              return _json(_appInfo.toJson());
            case ("HEAD", "/api/v1/apps/$_appId/icon/"):
              return http.Response("", 200);
            case ("GET", "/api/v1/apps/$_appId/screenshots/"):
              return _json([
                "api/v1/apps/$_appId/screenshots/0",
                "api/v1/apps/$_appId/screenshots/1",
              ]);
            case ("GET", "/api/v1/categories/"):
              return _json([_toolsCategory.toJson()]);
            case ("GET", "/api/v1/builds/apps/$_appId"):
              return _json({
                "items": [_buildUniversal.toJson(), _buildArm64.toJson()],
                "total": 2,
                "limit": 100,
                "offset": 0,
                "end": true,
              });
            case ("GET", "/api/v1/apps/"):
              return _json({
                "items": [_appInfo.toJson(), _similarApp.toJson()],
                "total": 2,
                "limit": 6,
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
      );
    }

    final iconUri = Uri.parse(
      "https://itmo.market/api/v1/apps/${_appInfo.id}/icon/",
    );
    final screenshotUris = [
      Uri.parse("https://itmo.market/api/v1/apps/${_appInfo.id}/screenshots/0"),
      Uri.parse("https://itmo.market/api/v1/apps/${_appInfo.id}/screenshots/1"),
    ];

    blocTest<AppDetailBloc, AppDetailState>(
      "emits [loading (with initialApp), success] with resolved category, media, build, and similar apps",
      build: buildDetailBloc,
      act: (bloc) => bloc.add(
        const AppDetailStarted(
          appId: _appId,
          initialApp: _appInfo,
          preferredArchitectures: ["arm64-v8a", "armeabi-v7a"],
        ),
      ),
      expect: () => [
        AppDetailState(
          status: .loading,
          appId: _appInfo.id,
          app: _appInfo,
          iconUri: iconUri,
        ),
        AppDetailState(
          status: .success,
          appId: _appInfo.id,
          app: _appInfo,
          category: _toolsCategory,
          iconUri: iconUri,
          hasIcon: true,
          screenshotUris: screenshotUris,
          latestBuilds: [_buildUniversal, _buildArm64],
          recommendedBuild: _buildArm64,
          similarApps: const [_similarApp],
        ),
      ],
    );

    blocTest<AppDetailBloc, AppDetailState>(
      "emits [refreshing, success] while keeping loaded app on AppDetailRefreshed",
      build: buildDetailBloc,
      seed: () => AppDetailState(
        status: .success,
        appId: _appInfo.id,
        app: _appInfo,
        iconUri: iconUri,
      ),
      act: (bloc) => bloc.add(const AppDetailRefreshed()),
      expect: () => [
        AppDetailState(
          status: .refreshing,
          appId: _appInfo.id,
          app: _appInfo,
          iconUri: iconUri,
        ),
        AppDetailState(
          status: .success,
          appId: _appInfo.id,
          app: _appInfo,
          category: _toolsCategory,
          iconUri: iconUri,
          hasIcon: true,
          screenshotUris: screenshotUris,
          latestBuilds: [_buildUniversal, _buildArm64],
          recommendedBuild: _buildArm64,
          similarApps: const [_similarApp],
        ),
      ],
    );

    blocTest<AppDetailBloc, AppDetailState>(
      "emits [loading, failure] when primary app lookup returns 404",
      build: () => buildDetailBloc(notFound: true),
      act: (bloc) => bloc.add(const AppDetailStarted(appId: _appId)),
      expect: () => [
        AppDetailState(status: .loading, appId: _appInfo.id, iconUri: iconUri),
        isA<AppDetailState>()
            .having((s) => s.status, "status", AppDetailStatus.failure)
            .having((s) => s.error, "error", isA<VendingNotFoundException>()),
      ],
    );
  });

  group("AppInstallBloc", () {
    late MockPackageInstallRepository mockInstallRepository;

    AppInstallBloc buildInstallBloc({bool buildAvailable = true}) {
      mockInstallRepository = MockPackageInstallRepository(
        downloadStepDuration: const Duration(milliseconds: 10),
        downloadSteps: 2,
        installDuration: const Duration(milliseconds: 10),
        uninstallDuration: const Duration(milliseconds: 10),
      );
      final apiClient = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient((request) async {
          if (request.url.path == "/api/v1/builds/apps/${_appInfo.id}") {
            return _json({
              "items": buildAvailable ? [_buildArm64.toJson()] : <Object?>[],
              "total": buildAvailable ? 1 : 0,
              "limit": 100,
              "offset": 0,
              "end": true,
            });
          }
          return http.Response("", 404);
        }),
      );
      return AppInstallBloc(
        packageInstallRepository: mockInstallRepository,
        buildRepository: BuildRepository(apiClient: apiClient),
      );
    }

    blocTest<AppInstallBloc, AppInstallState>(
      "resolves build from server and streams download -> downloaded -> installing -> installed",
      build: buildInstallBloc,
      tearDown: () => mockInstallRepository.dispose(),
      act: (bloc) async {
        bloc.add(const AppInstallSubscriptionRequested());
        await Future<void>.delayed(const Duration(milliseconds: 5));
        bloc.add(
          const AppInstallDownloadRequested(
            app: _appInfo,
            preferredArchitectures: ["arm64-v8a"],
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 50));
        bloc.add(const AppInstallInstallRequested(app: _appInfo));
      },
      wait: const Duration(milliseconds: 50),
      expect: () => [
        AppInstallState(
          statuses: {
            _appInfo.packageName: AppDownloading(
              buildId: _buildArm64.id,
              progress: 0.0,
            ),
          },
        ),
        AppInstallState(
          statuses: {
            _appInfo.packageName: AppDownloading(
              buildId: _buildArm64.id,
              progress: 0.5,
            ),
          },
        ),
        AppInstallState(
          statuses: {
            _appInfo.packageName: AppDownloaded(
              buildId: _buildArm64.id,
              apkUri: Uri.file("/mock/downloads/${_buildArm64.fileName}"),
            ),
          },
        ),
        AppInstallState(
          statuses: {
            _appInfo.packageName: AppInstalling(
              buildId: _buildArm64.id,
              progress: 0.0,
            ),
          },
        ),
        AppInstallState(
          statuses: {
            _appInfo.packageName: const AppInstalled(
              installedVersionName: "2.0.0",
              installedVersionCode: 2,
            ),
          },
        ),
      ],
    );

    blocTest<AppInstallBloc, AppInstallState>(
      "emits AppInstallOpened/AppInstallOpenFailed notices and dismisses cleanly",
      build: buildInstallBloc,
      tearDown: () => mockInstallRepository.dispose(),
      act: (bloc) => bloc
        ..add(AppInstallOpenRequested(packageName: _appInfo.packageName))
        ..add(const AppInstallNoticeDismissed()),
      expect: () => [
        AppInstallState(
          notice: AppInstallOpenFailed(packageName: _appInfo.packageName),
        ),
        const AppInstallState(notice: null),
      ],
    );

    blocTest<AppInstallBloc, AppInstallState>(
      "emits AppInstallFailed when server has no compatible build",
      build: () => buildInstallBloc(buildAvailable: false),
      tearDown: () => mockInstallRepository.dispose(),
      act: (bloc) => bloc.add(const AppInstallDownloadRequested(app: _appInfo)),
      expect: () => [
        isA<AppInstallState>().having(
          (s) => s.statusOf(_appInfo.packageName),
          "status",
          isA<AppInstallFailed>(),
        ),
      ],
    );
  });
}
