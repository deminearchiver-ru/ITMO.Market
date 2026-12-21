import 'dart:convert';

import 'package:app/blocs/blocs.dart';
import 'package:app/models/models.dart';
import 'package:app/repositories/repositories.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _json(Object body, {int statusCode = 200}) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  statusCode,
  headers: const {"content-type": "application/json"},
);

void main() {
  const catToolsId = "22222222-2222-4222-8222-222222222223";
  const appId = "11111111-1111-4111-8111-111111111101";
  const similarAppId = "11111111-1111-4111-8111-111111111102";
  const buildArm64Id = "33333333-3333-4333-8333-333333333301";
  const buildUniversalId = "33333333-3333-4333-8333-333333333302";

  const appInfo = AppInfo(
    id: appId,
    name: "SuperCalc",
    descriptionShort: "Fast scientific calculator",
    descriptionFull: "Full description",
    ageRating: 0,
    categoryId: catToolsId,
    developer: "ITMO",
    packageName: "ru.itmo.supercalc",
  );

  group("AppDetailBloc", () {
    test("loads app, icon, screenshots, category, recommended build, and similar apps", () async {
      final apiClient = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient((request) async {
          switch ((request.method, request.url.path)) {
            case ("GET", "/api/v1/apps/$appId"):
              return _json(appInfo.toJson());
            case ("HEAD", "/api/v1/apps/$appId/icon/"):
              return http.Response("", 200);
            case ("GET", "/api/v1/apps/$appId/screenshots/"):
              return _json([
                "api/v1/apps/$appId/screenshots/0",
                "api/v1/apps/$appId/screenshots/1",
              ]);
            case ("GET", "/api/v1/categories/"):
              return _json([
                {
                  "id": catToolsId,
                  "name": "Инструменты",
                  "slug": "tools",
                  "apps_count": 2,
                },
              ]);
            case ("GET", "/api/v1/builds/apps/$appId"):
              return _json({
                "items": [
                  {
                    "id": buildUniversalId,
                    "app_id": appId,
                    "version_name": "1.0.0",
                    "version_code": 1,
                    "architecture": "universal",
                    "filename": "1.0.0-universal.apk",
                    "size": 1000,
                    "created_at": "2026-12-17T10:00:00",
                  },
                  {
                    "id": buildArm64Id,
                    "app_id": appId,
                    "version_name": "2.0.0",
                    "version_code": 2,
                    "architecture": "arm64-v8a",
                    "filename": "2.0.0-arm64-v8a.apk",
                    "size": 2000,
                    "created_at": "2026-12-17T12:00:00",
                  },
                ],
                "total": 2,
                "limit": 100,
                "offset": 0,
                "end": true,
              });
            case ("GET", "/api/v1/apps/"):
              return _json({
                "items": [
                  appInfo.toJson(),
                  {
                    "id": similarAppId,
                    "name": "QuickNotes",
                    "description_short": "Notes",
                    "description_full": "Notes full",
                    "age_rating": 6,
                    "category_id": catToolsId,
                    "developer": "ITMO",
                    "package_name": "ru.itmo.quicknotes",
                  },
                ],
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

      final bloc = AppDetailBloc(
        appRepository: AppRepository(apiClient: apiClient),
        categoryRepository: CategoryRepository(apiClient: apiClient),
        buildRepository: BuildRepository(apiClient: apiClient),
      );
      addTearDown(bloc.close);

      bloc.add(
        const AppDetailStarted(
          appId: appId,
          initialApp: appInfo,
          preferredArchitectures: ["arm64-v8a", "armeabi-v7a"],
        ),
      );

      await bloc.stream.firstWhere((s) => s.status == .success);

      expect(bloc.state.app, appInfo);
      expect(bloc.state.category?.slug, "tools");
      expect(bloc.state.hasIcon, isTrue);
      expect(
        bloc.state.iconUri,
        Uri.parse("https://itmo.market/api/v1/apps/$appId/icon/"),
      );
      expect(bloc.state.screenshotUris, hasLength(2));
      expect(bloc.state.latestBuilds, hasLength(2));
      expect(bloc.state.recommendedBuild?.id, buildArm64Id);
      // Similar apps exclude the current app itself.
      expect(bloc.state.similarApps.map((a) => a.id), [similarAppId]);

      // Refresh emits refreshing while keeping loaded data, then success.
      final statuses = <AppDetailStatus>[];
      final sub = bloc.stream.listen((s) => statuses.add(s.status));
      addTearDown(sub.cancel);
      bloc.add(const AppDetailRefreshed());
      await bloc.stream.firstWhere((s) => !s.isRefreshing);
      expect(statuses, [AppDetailStatus.refreshing, AppDetailStatus.success]);
    });

    test("fails when primary app lookup returns 404", () async {
      final apiClient = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient(
          (_) async => _json({"detail": "App not found"}, statusCode: 404),
        ),
      );

      final bloc = AppDetailBloc(
        appRepository: AppRepository(apiClient: apiClient),
        categoryRepository: CategoryRepository(apiClient: apiClient),
        buildRepository: BuildRepository(apiClient: apiClient),
      );
      addTearDown(bloc.close);

      bloc.add(const AppDetailStarted(appId: appId));
      await bloc.stream.firstWhere((s) => s.status == .failure);
      expect(bloc.state.error, isA<VendingNotFoundException>());
    });
  });

  group("AppInstallBloc", () {
    test("resolves build from server and drives mocked download/install/open/uninstall", () async {
      var buildAvailable = true;
      final apiClient = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient((request) async {
          if (request.url.path == "/api/v1/builds/apps/$appId") {
            return _json({
              "items": buildAvailable
                  ? [
                      {
                        "id": buildArm64Id,
                        "app_id": appId,
                        "version_name": "2.0.0",
                        "version_code": 2,
                        "architecture": "arm64-v8a",
                        "filename": "2.0.0-arm64-v8a.apk",
                        "size": 2000,
                        "created_at": "2026-12-17T12:00:00",
                      },
                    ]
                  : <Object?>[],
              "total": buildAvailable ? 1 : 0,
              "limit": 100,
              "offset": 0,
              "end": true,
            });
          }
          return http.Response("", 404);
        }),
      );

      final mockInstallRepo = MockPackageInstallRepository(
        downloadStepDuration: const Duration(milliseconds: 10),
        downloadSteps: 2,
        installDuration: const Duration(milliseconds: 10),
        uninstallDuration: const Duration(milliseconds: 10),
      );
      addTearDown(mockInstallRepo.dispose);

      final bloc = AppInstallBloc(
        packageInstallRepository: mockInstallRepo,
        buildRepository: BuildRepository(apiClient: apiClient),
      );
      addTearDown(bloc.close);

      bloc.add(const AppInstallSubscriptionRequested());
      await Future<void>.delayed(const Duration(milliseconds: 5));

      // Trigger download without pre-resolved build -> resolves via BuildRepository.
      bloc.add(
        const AppInstallDownloadRequested(
          app: appInfo,
          preferredArchitectures: ["arm64-v8a"],
        ),
      );
      await bloc.stream.firstWhere(
        (s) => s.statusOf(appInfo.packageName) is AppDownloaded,
      );

      // Install uses cached resolved build and transitions to AppInstalled.
      bloc.add(const AppInstallInstallRequested(app: appInfo));
      await bloc.stream.firstWhere(
        (s) => s.statusOf(appInfo.packageName) is AppInstalled,
      );
      expect(
        bloc.state.statusOf(appInfo.packageName),
        const AppInstalled(
          installedVersionName: "2.0.0",
          installedVersionCode: 2,
        ),
      );

      // Open installed app emits AppInstallOpened notice, dismissable cleanly.
      bloc.add(AppInstallOpenRequested(packageName: appInfo.packageName));
      await bloc.stream.firstWhere((s) => s.notice != null);
      expect(
        bloc.state.notice,
        const AppInstallOpened(packageName: "ru.itmo.supercalc"),
      );
      bloc.add(const AppInstallNoticeDismissed());
      await bloc.stream.firstWhere((s) => s.notice == null);

      // Uninstall returns to notInstalled.
      bloc.add(AppInstallUninstallRequested(packageName: appInfo.packageName));
      await bloc.stream.firstWhere(
        (s) => s.statusOf(appInfo.packageName) is AppNotInstalled,
      );

      // Missing build on server emits AppInstallFailed cleanly.
      buildAvailable = false;
      const otherApp = AppInfo(
        id: similarAppId,
        name: "NoBuilds",
        descriptionShort: "Short",
        descriptionFull: "Full",
        ageRating: 0,
        categoryId: catToolsId,
        developer: "ITMO",
        packageName: "ru.itmo.nobuilds",
      );
      bloc.add(const AppInstallDownloadRequested(app: otherApp));
      await bloc.stream.firstWhere(
        (s) => s.statusOf(otherApp.packageName) is AppInstallFailed,
      );
      expect(
        bloc.state.statusOf(otherApp.packageName),
        isA<AppInstallFailed>(),
      );
    });
  });
}
