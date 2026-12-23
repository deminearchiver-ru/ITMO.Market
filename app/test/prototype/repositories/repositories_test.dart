import 'dart:async';
import 'dart:convert';

import 'package:app/data/api/vending_api_client.dart';
import 'package:app/data/api/vending_exception.dart';
import 'package:app/prototype/repositories/repositories.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _json(Object body, {int statusCode = 200}) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  statusCode,
  headers: const {"content-type": "application/json"},
);

void main() {
  const appId = "11111111-1111-4111-8111-111111111111";
  const financeCategoryId = "22222222-2222-4222-8222-222222222222";
  const toolsCategoryId = "22222222-2222-4222-8222-222222222223";

  group("CategoryRepository", () {
    test("caches within time-to-live, deduplicates concurrent requests, and refreshes", () async {
      var requestCount = 0;
      var now = DateTime.utc(2026, 12, 17, 12);
      final gate = Completer<void>();

      final apiClient = VendingApiClient(
        baseUri: Uri.parse("http://10.0.2.2:8000"),
        httpClient: MockClient((request) async {
          requestCount += 1;
          if (requestCount == 1) {
            await gate.future;
          }
          return _json([
            {
              "id": financeCategoryId,
              "name": "Финансы",
              "slug": "finance",
              "apps_count": requestCount,
            },
            {
              "id": toolsCategoryId,
              "name": "Инструменты",
              "slug": "tools",
              "apps_count": 4,
            },
          ]);
        }),
      );

      final repository = CategoryRepository(
        apiClient: apiClient,
        cacheTimeToLive: const Duration(minutes: 5),
        clock: () => now,
      );

      // Concurrent requests share the same in-flight call.
      final firstRequest = repository.getCategories();
      final secondRequest = repository.getCategories();
      gate.complete();
      final results = await Future.wait([firstRequest, secondRequest]);
      expect(requestCount, 1);
      expect(results[0], results[1]);

      // Subsequent calls within TTL hit cache.
      now = now.add(const Duration(minutes: 4));
      final byId = await repository.getCategoryById(toolsCategoryId);
      final bySlug = await repository.getCategoryBySlug("finance");
      final missing = await repository.getCategoryBySlug("unknown");
      expect(requestCount, 1);
      expect(byId?.slug, "tools");
      expect(bySlug?.appsCount, 1);
      expect(missing, isNull);

      // Expired TTL triggers a fresh request.
      now = now.add(const Duration(minutes: 2));
      final refreshed = await repository.getCategories();
      expect(requestCount, 2);
      expect(refreshed.first.appsCount, 2);

      // forceRefresh bypasses valid cache.
      final forced = await repository.getCategories(forceRefresh: true);
      expect(requestCount, 3);
      expect(forced.first.appsCount, 3);

      // invalidateCache forces the next read to hit network.
      repository.invalidateCache();
      await repository.getCategories();
      expect(requestCount, 4);
    });

    test("allows retry after a failed request", () async {
      var attempt = 0;
      final apiClient = VendingApiClient(
        baseUri: Uri.parse("http://10.0.2.2:8000"),
        httpClient: MockClient((_) async {
          attempt += 1;
          if (attempt == 1) {
            return _json({"detail": "Temporary failure"}, statusCode: 503);
          }
          return _json([
            {
              "id": financeCategoryId,
              "name": "Финансы",
              "slug": "finance",
              "apps_count": 1,
            },
          ]);
        }),
      );

      final repository = CategoryRepository(apiClient: apiClient);

      await expectLater(
        repository.getCategories,
        throwsA(isA<VendingServerException>()),
      );

      final categories = await repository.getCategories();
      expect(categories, hasLength(1));
      expect(attempt, 2);
    });
  });

  group("AppRepository", () {
    test("delegates catalog queries and asset URI helpers", () async {
      final apiClient = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient((request) async {
          if (request.url.path == "/api/v1/apps/") {
            expect(request.url.queryParameters["category"], "tools");
            expect(request.url.queryParameters["search"], "calc");
            return _json({
              "items": [
                {
                  "id": appId,
                  "name": "SuperCalc",
                  "description_short": "Short",
                  "description_full": "Full",
                  "age_rating": 0,
                  "category_id": toolsCategoryId,
                  "developer": "ITMO",
                  "package_name": "ru.itmo.supercalc",
                },
              ],
              "total": 1,
              "limit": 20,
              "offset": 0,
              "end": true,
            });
          }
          if (request.url.path == "/api/v1/apps/$appId/screenshots/") {
            return _json(["api/v1/apps/$appId/screenshots/0"]);
          }
          if (request.url.path == "/api/v1/health") {
            return _json({"status": "ok"});
          }
          return http.Response("", 404);
        }),
      );

      final repository = AppRepository(apiClient: apiClient);

      final page = await repository.getApps(
        categorySlug: "tools",
        searchQuery: "calc",
      );
      expect(page.items.single.id, appId);
      expect(
        repository.getIconUri(appId),
        Uri.parse("https://itmo.market/api/v1/apps/$appId/icon/"),
      );
      expect(await repository.getScreenshotUris(appId), [
        Uri.parse("https://itmo.market/api/v1/apps/$appId/screenshots/0"),
      ]);
      expect((await repository.checkHealth()).isHealthy, isTrue);
    });
  });

  group("BuildRepository", () {
    Map<String, Object?> buildJson({
      required String id,
      required String architecture,
      required int versionCode,
      required String versionName,
    }) => {
      "id": id,
      "app_id": appId,
      "version_name": versionName,
      "version_code": versionCode,
      "architecture": architecture,
      "filename": "$versionName-$architecture.apk",
      "size": 2048,
      "created_at": "2026-12-17T12:00:00",
    };

    test(
      "selects best build by preferred ABI order and universal fallback",
      () async {
        var payload = [
          buildJson(
            id: "33333333-3333-4333-8333-333333333301",
            architecture: "armeabi-v7a",
            versionCode: 5,
            versionName: "2.0.0",
          ),
          buildJson(
            id: "33333333-3333-4333-8333-333333333302",
            architecture: "arm64-v8a",
            versionCode: 4,
            versionName: "1.9.0",
          ),
          buildJson(
            id: "33333333-3333-4333-8333-333333333303",
            architecture: "universal",
            versionCode: 3,
            versionName: "1.8.0",
          ),
        ];

        final apiClient = VendingApiClient(
          baseUri: Uri.parse("https://itmo.market"),
          httpClient: MockClient((request) async {
            expect(request.url.path, "/api/v1/builds/apps/$appId");
            expect(request.url.queryParameters["only_latest"], "true");
            return _json({
              "items": payload,
              "total": payload.length,
              "limit": 100,
              "offset": 0,
              "end": true,
            });
          }),
        );

        final repository = BuildRepository(apiClient: apiClient);

        // No preference -> highest versionCode.
        final highest = await repository.getLatestBuildForApp(appId);
        expect(highest?.architecture, "armeabi-v7a");
        expect(highest?.versionCode, 5);

        // Preferred order prioritizes arm64-v8a over armeabi-v7a.
        final arm64 = await repository.getLatestBuildForApp(
          appId,
          preferredArchitectures: const ["arm64-v8a", "armeabi-v7a"],
        );
        expect(arm64?.architecture, "arm64-v8a");

        // Falls back to universal when device ABI is absent.
        final universal = await repository.getLatestBuildForApp(
          appId,
          preferredArchitectures: const ["x86_64"],
        );
        expect(universal?.architecture, "universal");

        // Returns null when no compatible ABI or universal build exists.
        payload = [
          buildJson(
            id: "33333333-3333-4333-8333-333333333304",
            architecture: "x86_64",
            versionCode: 1,
            versionName: "1.0.0",
          ),
        ];
        final incompatible = await repository.getLatestBuildForApp(
          appId,
          preferredArchitectures: const ["arm64-v8a"],
        );
        expect(incompatible, isNull);

        // Returns null when app has no builds at all.
        payload = const [];
        expect(await repository.getLatestBuildForApp(appId), isNull);
      },
    );
  });
}
