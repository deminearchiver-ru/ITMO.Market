import 'dart:async';
import 'dart:convert';

import 'package:app/data/api/vending_api_client.dart';
import 'package:app/data/api/vending_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _jsonResponse(
  Object body, {
  int statusCode = 200,
  Map<String, String>? headers,
}) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  statusCode,
  // Intentionally omit `; charset=utf-8` to match FastAPI JSONResponse headers.
  headers: {"content-type": "application/json", ...?headers},
);

void main() {
  const appId = "11111111-1111-4111-8111-111111111111";
  const categoryId = "22222222-2222-4222-8222-222222222222";
  const buildId = "33333333-3333-4333-8333-333333333333";

  group("VendingApiClient URI handling", () {
    test(
      "normalizes baseUri with trailing slash and strips query/fragment",
      () {
        final client = VendingApiClient(
          baseUri: Uri.parse("https://itmo.market/store?x=1#top"),
          httpClient: MockClient((_) async => _jsonResponse({"status": "ok"})),
        );
        expect(client.baseUri, Uri.parse("https://itmo.market/store/"));
      },
    );

    test("rejects non-http(s) or hostless baseUri", () {
      expect(
        () => VendingApiClient(baseUri: Uri.parse("ftp://example.com")),
        throwsArgumentError,
      );
      expect(
        () => VendingApiClient(baseUri: Uri.parse("/relative/path")),
        throwsArgumentError,
      );
    });

    test(
      "resolves relative paths with and without leading slash and full URLs",
      () {
        final client = VendingApiClient(
          baseUri: Uri.parse("https://itmo.market/store"),
          httpClient: MockClient((_) async => _jsonResponse({"status": "ok"})),
        );

        expect(
          client.resolveUri("api/v1/apps/$appId/screenshots/0"),
          Uri.parse(
            "https://itmo.market/store/api/v1/apps/$appId/screenshots/0",
          ),
        );
        expect(
          client.resolveUri("/api/v1/apps/$appId/screenshots/1"),
          Uri.parse(
            "https://itmo.market/store/api/v1/apps/$appId/screenshots/1",
          ),
        );
        expect(
          client.resolveUri("https://cdn.itmo.market/img/0.png"),
          Uri.parse("https://cdn.itmo.market/img/0.png"),
        );
      },
    );
  });

  group("VendingApiClient endpoints", () {
    test("getHealth queries /api/v1/health", () async {
      Uri? capturedUri;
      final client = VendingApiClient(
        baseUri: Uri.parse("http://10.0.2.2:8000"),
        httpClient: MockClient((request) async {
          capturedUri = request.url;
          expect(request.method, "GET");
          return _jsonResponse({"status": "ok"});
        }),
      );

      final health = await client.getHealth();
      expect(capturedUri, Uri.parse("http://10.0.2.2:8000/api/v1/health"));
      expect(health.isHealthy, isTrue);
    });

    test(
      "getCategories decodes Cyrillic UTF-8 without charset header",
      () async {
        final client = VendingApiClient(
          baseUri: Uri.parse("http://10.0.2.2:8000"),
          httpClient: MockClient((request) async {
            expect(request.url.path, "/api/v1/categories/");
            return _jsonResponse([
              {
                "id": categoryId,
                "name": "Государственные",
                "slug": "government",
                "apps_count": 3,
              },
            ]);
          }),
        );

        final categories = await client.getCategories();
        expect(categories, hasLength(1));
        expect(categories.first.name, "Государственные");
        expect(categories.first.slug, "government");
        expect(categories.first.appsCount, 3);
        expect(() => categories.add(categories.first), throwsUnsupportedError);
      },
    );

    test(
      "getApps sends pagination, category slug, and search params",
      () async {
        Uri? capturedUri;
        final client = VendingApiClient(
          baseUri: Uri.parse("http://10.0.2.2:8000"),
          httpClient: MockClient((request) async {
            capturedUri = request.url;
            return _jsonResponse({
              "items": [
                {
                  "id": appId,
                  "name": "SuperCalc",
                  "description_short": "Fast scientific calculator",
                  "description_full": "Full calculator description",
                  "age_rating": 0,
                  "category_id": categoryId,
                  "developer": "ITMO",
                  "package_name": "ru.itmo.supercalc",
                },
              ],
              "total": 1,
              "limit": 10,
              "offset": 5,
              "end": true,
            });
          }),
        );

        final page = await client.getApps(
          limit: 10,
          offset: 5,
          categorySlug: " tools ",
          searchQuery: " calculator ",
        );

        expect(capturedUri?.path, "/api/v1/apps/");
        expect(capturedUri?.queryParameters, {
          "limit": "10",
          "offset": "5",
          "category": "tools",
          "search": "calculator",
          "vector": "true",
        });
        expect(page.items, hasLength(1));
        expect(page.items.first.name, "SuperCalc");
        expect(page.items.clear, throwsUnsupportedError);

        await client.getApps(searchQuery: "calculator", useVectorSearch: false);
        expect(capturedUri?.queryParameters, {
          "limit": "20",
          "offset": "0",
          "search": "calculator",
          "vector": "false",
        });
      },
    );

    test(
      "getApps omits empty category/search and validates pagination",
      () async {
        Uri? capturedUri;
        final client = VendingApiClient(
          baseUri: Uri.parse("http://10.0.2.2:8000"),
          httpClient: MockClient((request) async {
            capturedUri = request.url;
            return _jsonResponse({
              "items": <Object?>[],
              "total": 0,
              "limit": 20,
              "offset": 0,
              "end": true,
            });
          }),
        );

        await client.getApps(categorySlug: "   ", searchQuery: "");
        expect(capturedUri?.queryParameters, {"limit": "20", "offset": "0"});

        expect(() => client.getApps(limit: 0), throwsRangeError);
        expect(() => client.getApps(limit: 101), throwsRangeError);
        expect(() => client.getApps(offset: -1), throwsRangeError);
      },
    );

    test("getAppById fetches /api/v1/apps/{app_id}", () async {
      final client = VendingApiClient(
        baseUri: Uri.parse("http://10.0.2.2:8000"),
        httpClient: MockClient((request) async {
          expect(request.url.path, "/api/v1/apps/$appId");
          return _jsonResponse({
            "id": appId,
            "name": "SuperCalc",
            "description_short": "Short",
            "description_full": "Full",
            "age_rating": 6,
            "category_id": categoryId,
            "developer": "ITMO",
            "package_name": "ru.itmo.supercalc",
          });
        }),
      );

      final app = await client.getAppById(appId);
      expect(app.id, appId);
      expect(() => client.getAppById("   "), throwsArgumentError);
    });

    test("hasIcon issues HEAD and maps 200->true, 404->false", () async {
      var status = 200;
      final client = VendingApiClient(
        baseUri: Uri.parse("http://10.0.2.2:8000"),
        httpClient: MockClient((request) async {
          expect(request.method, "HEAD");
          expect(request.url.path, "/api/v1/apps/$appId/icon/");
          return http.Response("", status);
        }),
      );

      expect(await client.hasIcon(appId), isTrue);
      status = 404;
      expect(await client.hasIcon(appId), isFalse);
      status = 500;
      await expectLater(
        () => client.hasIcon(appId),
        throwsA(isA<VendingServerException>()),
      );
    });

    test("getScreenshotUris resolves server relative paths", () async {
      final client = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market/store"),
        httpClient: MockClient((request) async {
          expect(request.url.path, "/store/api/v1/apps/$appId/screenshots/");
          return _jsonResponse([
            "api/v1/apps/$appId/screenshots/0",
            "api/v1/apps/$appId/screenshots/1",
          ]);
        }),
      );

      final uris = await client.getScreenshotUris(appId);
      expect(uris, [
        Uri.parse("https://itmo.market/store/api/v1/apps/$appId/screenshots/0"),
        Uri.parse("https://itmo.market/store/api/v1/apps/$appId/screenshots/1"),
      ]);
      expect(
        client.getScreenshotUri(appId, 0),
        Uri.parse("https://itmo.market/store/api/v1/apps/$appId/screenshots/0"),
      );
      expect(() => client.getScreenshotUri(appId, -1), throwsRangeError);
    });

    test(
      "getBuildsForApp hits /api/v1/builds/apps/{app_id} with query params",
      () async {
        Uri? capturedUri;
        final client = VendingApiClient(
          baseUri: Uri.parse("http://10.0.2.2:8000"),
          httpClient: MockClient((request) async {
            capturedUri = request.url;
            return _jsonResponse({
              "items": [
                {
                  "id": buildId,
                  "app_id": appId,
                  "version_name": "2.0.0",
                  "version_code": 2,
                  "architecture": "arm64-v8a",
                  "filename": "2.0.0-arm64-v8a.apk",
                  "size": 1024,
                  "created_at": "2026-12-17T12:00:00",
                },
              ],
              "total": 1,
              "limit": 20,
              "offset": 0,
              "end": true,
            });
          }),
        );

        final builds = await client.getBuildsForApp(
          appId,
          architecture: "arm64-v8a",
          onlyLatest: true,
        );

        expect(capturedUri?.path, "/api/v1/builds/apps/$appId");
        expect(capturedUri?.queryParameters, {
          "limit": "20",
          "offset": "0",
          "architecture": "arm64-v8a",
          "only_latest": "true",
        });
        expect(builds.items.single.id, buildId);
        expect(builds.items.single.createdAt, DateTime.utc(2026, 12, 17, 12));
      },
    );

    test(
      "downloadBuild streams bytes and parses Content-Disposition filename",
      () async {
        final apkBytes = <int>[0x50, 0x4B, 0x03, 0x04, 0x01, 0x02];
        final client = VendingApiClient(
          baseUri: Uri.parse("http://10.0.2.2:8000"),
          httpClient: MockClient.streaming((request, _) async {
            expect(request.method, "GET");
            expect(request.url.path, "/api/v1/builds/$buildId/download");
            return http.StreamedResponse(
              Stream.value(apkBytes),
              200,
              contentLength: apkBytes.length,
              headers: {
                "content-type": "application/vnd.android.package-archive",
                "content-disposition": 'attachment; filename="ru.itmo.supercalc 2.0.0-arm64-v8a.apk"',
              },
            );
          }),
        );

        final download = await client.downloadBuild(buildId);
        expect(download.contentLength, apkBytes.length);
        expect(download.contentType, "application/vnd.android.package-archive");
        expect(download.fileName, "ru.itmo.supercalc 2.0.0-arm64-v8a.apk");
        final received = await download.bytes.expand((chunk) => chunk).toList();
        expect(received, apkBytes);
      },
    );

    test("downloadBuild throws VendingNotFoundException on 404", () async {
      final client = VendingApiClient(
        baseUri: Uri.parse("http://10.0.2.2:8000"),
        httpClient: MockClient.streaming((request, _) async {
          final body = utf8.encode(jsonEncode({"detail": "File not found"}));
          return http.StreamedResponse(Stream.value(body), 404);
        }),
      );

      await expectLater(
        () => client.downloadBuild(buildId),
        throwsA(
          isA<VendingNotFoundException>().having(
            (e) => e.message,
            "message",
            "File not found",
          ),
        ),
      );
    });
  });

  group("VendingApiClient error mapping", () {
    test("maps 404 detail to VendingNotFoundException", () async {
      final client = VendingApiClient(
        baseUri: Uri.parse("http://10.0.2.2:8000"),
        httpClient: MockClient(
          (_) async =>
              _jsonResponse({"detail": "App not found"}, statusCode: 404),
        ),
      );

      await expectLater(
        () => client.getAppById(appId),
        throwsA(
          isA<VendingNotFoundException>()
              .having((e) => e.statusCode, "statusCode", 404)
              .having((e) => e.message, "message", "App not found"),
        ),
      );
    });

    test(
      "maps 422 validation error list to VendingValidationException",
      () async {
        final client = VendingApiClient(
          baseUri: Uri.parse("http://10.0.2.2:8000"),
          httpClient: MockClient(
            (_) async => _jsonResponse({
              "detail": [
                {
                  "loc": ["path", "app_id"],
                  "msg": "Input should be a valid UUID",
                  "type": "uuid_parsing",
                  "input": "bad-id",
                },
              ],
            }, statusCode: 422),
          ),
        );

        await expectLater(
          () => client.getAppById("bad-id"),
          throwsA(
            isA<VendingValidationException>()
                .having((e) => e.statusCode, "statusCode", 422)
                .having((e) => e.errors, "errors", hasLength(1))
                .having(
                  (error) => error.errors.first.locationPath,
                  "first.locationPath",
                  "path.app_id",
                )
                .having(
                  (error) => error.errors.first.message,
                  "first.message",
                  "Input should be a valid UUID",
                ),
          ),
        );
      },
    );

    test("maps 401/403, 409, and 5xx non-JSON responses accurately", () async {
      for (final code in [401, 403]) {
        final client = VendingApiClient(
          baseUri: Uri.parse("http://10.0.2.2:8000"),
          httpClient: MockClient(
            (_) async => _jsonResponse({"detail": "Denied"}, statusCode: code),
          ),
        );
        await expectLater(
          client.getHealth,
          throwsA(
            isA<VendingUnauthorizedException>().having(
              (e) => e.statusCode,
              "statusCode",
              code,
            ),
          ),
        );
      }

      final conflictClient = VendingApiClient(
        baseUri: Uri.parse("http://10.0.2.2:8000"),
        httpClient: MockClient(
          (_) async => _jsonResponse({"detail": "Conflict"}, statusCode: 409),
        ),
      );
      await expectLater(
        conflictClient.getHealth,
        throwsA(isA<VendingConflictException>()),
      );

      final serverErrorClient = VendingApiClient(
        baseUri: Uri.parse("http://10.0.2.2:8000"),
        httpClient: MockClient(
          (_) async => http.Response(
            "<html>502 Bad Gateway</html>",
            502,
            reasonPhrase: "Bad Gateway",
          ),
        ),
      );
      await expectLater(
        serverErrorClient.getHealth,
        throwsA(
          isA<VendingServerException>()
              .having((e) => e.statusCode, "statusCode", 502)
              .having((e) => e.message, "message", "HTTP 502 Bad Gateway"),
        ),
      );
    });

    test("maps invalid JSON and schema mismatch to VendingDeserializationException", () async {
      final invalidJsonClient = VendingApiClient(
        baseUri: Uri.parse("http://10.0.2.2:8000"),
        httpClient: MockClient((_) async => http.Response("{broken", 200)),
      );
      await expectLater(
        invalidJsonClient.getHealth,
        throwsA(isA<VendingDeserializationException>()),
      );

      final schemaMismatchClient = VendingApiClient(
        baseUri: Uri.parse("http://10.0.2.2:8000"),
        httpClient: MockClient((_) async => _jsonResponse({"wrong": 123})),
      );
      await expectLater(
        schemaMismatchClient.getHealth,
        throwsA(isA<VendingDeserializationException>()),
      );
    });

    test(
      "maps ClientException and timeouts to network/timeout exceptions",
      () async {
        final offlineClient = VendingApiClient(
          baseUri: Uri.parse("http://10.0.2.2:8000"),
          httpClient: MockClient(
            (_) async => throw http.ClientException("Offline"),
          ),
        );
        await expectLater(
          offlineClient.getHealth,
          throwsA(isA<VendingNetworkException>()),
        );

        final slowClient = VendingApiClient(
          baseUri: Uri.parse("http://10.0.2.2:8000"),
          timeout: const Duration(milliseconds: 20),
          httpClient: MockClient((_) async {
            await Future<void>.delayed(const Duration(milliseconds: 200));
            return _jsonResponse({"status": "ok"});
          }),
        );
        await expectLater(
          slowClient.getHealth,
          throwsA(isA<VendingTimeoutException>()),
        );
      },
    );
  });
}
