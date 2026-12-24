import 'dart:convert';

import 'package:app/data/data.dart';
import 'package:app/features/apps/apps.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _json(Object body, {int statusCode = 200}) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  statusCode,
  headers: const {"content-type": "application/json"},
);

const _toolsCategoryId = "22222222-2222-4222-8222-222222222223";
const _eduCategoryId = "22222222-2222-4222-8222-222222222224";

const _categories = [
  AppCategory(
    id: _eduCategoryId,
    name: "Education",
    slug: "education",
    appsCount: 2,
  ),
  AppCategory(id: _toolsCategoryId, name: "Tools", slug: "tools", appsCount: 1),
];

const _app1 = AppInfo(
  id: "11111111-1111-4111-8111-111111111101",
  name: "AppOne",
  shortDescription: "AppOne short",
  fullDescription: "AppOne full",
  ageRating: 0,
  categoryId: _eduCategoryId,
  developer: "ITMO",
  packageName: "ru.itmo.appone",
);

const _app2 = AppInfo(
  id: "11111111-1111-4111-8111-111111111102",
  name: "AppTwo",
  shortDescription: "AppTwo short",
  fullDescription: "AppTwo full",
  ageRating: 6,
  categoryId: _eduCategoryId,
  developer: "ITMO",
  packageName: "ru.itmo.apptwo",
);

const _app3 = AppInfo(
  id: "11111111-1111-4111-8111-111111111103",
  name: "AppThree",
  shortDescription: "AppThree short",
  fullDescription: "AppThree full",
  ageRating: 12,
  categoryId: _toolsCategoryId,
  developer: "ITMO",
  packageName: "ru.itmo.appthree",
);

void main() {
  group("AppsBloc", () {
    AppsBloc buildBloc({
      bool failApps = false,
      bool failPage2 = false,
      bool failCategories = false,
      bool failScreenshots = false,
      void Function(http.Request request)? onRequest,
    }) {
      final apiClient = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient((request) async {
          onRequest?.call(request);
          if (request.url.path == "/api/v1/categories/") {
            if (failCategories) {
              return _json({"detail": "Categories failed"}, statusCode: 500);
            }
            return _json([for (final c in _categories) c.toJson()]);
          }
          if (request.url.path.endsWith("/screenshots/")) {
            if (failScreenshots) {
              return _json({"detail": "Screenshots failed"}, statusCode: 500);
            }
            return _json([
              "api/v1/apps/${_app1.id}/screenshots/0",
              "api/v1/apps/${_app1.id}/screenshots/1",
            ]);
          }
          if (failApps) {
            return _json({"detail": "Server down"}, statusCode: 503);
          }
          final offset = int.parse(request.url.queryParameters["offset"]!);
          final category = request.url.queryParameters["category"];
          if (category == "tools") {
            return _json({
              "items": [_app3.toJson()],
              "total": 1,
              "limit": 2,
              "offset": 0,
              "end": true,
            });
          }
          if (offset == 0) {
            return _json({
              "items": [_app1.toJson(), _app2.toJson()],
              "total": 3,
              "limit": 2,
              "offset": 0,
              "end": false,
            });
          }
          if (failPage2) {
            return _json({"detail": "Transient"}, statusCode: 500);
          }
          return _json({
            "items": [_app2.toJson(), _app3.toJson()],
            "total": 3,
            "limit": 2,
            "offset": 2,
            "end": true,
          });
        }),
      );
      return AppsBloc(
        appRepository: AppRepository(apiClient: apiClient),
        categoryRepository: CategoryRepository(apiClient: apiClient),
        pageSize: 2,
      );
    }

    blocTest<AppsBloc, AppsState>(
      "emits [loading, success] with first page and categories on AppsStarted",
      build: buildBloc,
      act: (bloc) => bloc.add(const AppsStarted()),
      expect: () => const [
        AppsState(status: .loading),
        AppsState(
          status: .success,
          apps: [_app1, _app2],
          categories: _categories,
          totalCount: 3,
          nextOffset: 2,
          hasMore: true,
        ),
      ],
    );

    blocTest<AppsBloc, AppsState>(
      "degrades gracefully when categories request fails during AppsStarted",
      build: () => buildBloc(failCategories: true),
      act: (bloc) => bloc.add(const AppsStarted()),
      expect: () => const [
        AppsState(status: .loading),
        AppsState(
          status: .success,
          apps: [_app1, _app2],
          categories: [],
          totalCount: 3,
          nextOffset: 2,
          hasMore: true,
        ),
      ],
    );

    blocTest<AppsBloc, AppsState>(
      "emits failure when apps request fails",
      build: () => buildBloc(failApps: true),
      act: (bloc) => bloc.add(const AppsStarted()),
      expect: () => [
        const AppsState(status: .loading),
        isA<AppsState>()
            .having((s) => s.status, "status", AppsStatus.failure)
            .having((s) => s.apps, "apps", isEmpty)
            .having((s) => s.categories, "categories", _categories)
            .having((s) => s.error, "error", isA<VendingServerException>()),
      ],
    );

    blocTest<AppsBloc, AppsState>(
      "deduplicates next page items and drops duplicate concurrent load-more events",
      build: buildBloc,
      seed: () => const AppsState(
        status: .success,
        apps: [_app1, _app2],
        categories: _categories,
        totalCount: 3,
        nextOffset: 2,
        hasMore: true,
      ),
      act: (bloc) {
        bloc
          ..add(const AppsNextPageRequested())
          ..add(const AppsNextPageRequested());
      },
      expect: () => const [
        AppsState(
          status: .success,
          apps: [_app1, _app2],
          categories: _categories,
          totalCount: 3,
          nextOffset: 2,
          hasMore: true,
          isLoadingMore: true,
        ),
        AppsState(
          status: .success,
          apps: [_app1, _app2, _app3],
          categories: _categories,
          totalCount: 3,
          nextOffset: 4,
          hasMore: false,
          isLoadingMore: false,
        ),
      ],
    );

    blocTest<AppsBloc, AppsState>(
      "preserves loaded items and surfaces paginationError when next page fails",
      build: () => buildBloc(failPage2: true),
      seed: () => const AppsState(
        status: .success,
        apps: [_app1, _app2],
        categories: _categories,
        totalCount: 3,
        nextOffset: 2,
        hasMore: true,
      ),
      act: (bloc) => bloc.add(const AppsNextPageRequested()),
      expect: () => [
        const AppsState(
          status: .success,
          apps: [_app1, _app2],
          categories: _categories,
          totalCount: 3,
          nextOffset: 2,
          hasMore: true,
          isLoadingMore: true,
        ),
        isA<AppsState>()
            .having((s) => s.apps, "apps", const [_app1, _app2])
            .having((s) => s.isLoadingMore, "isLoadingMore", false)
            .having(
              (s) => s.paginationError,
              "paginationError",
              isA<VendingServerException>(),
            ),
      ],
    );

    blocTest<AppsBloc, AppsState>(
      "switches category filter and resets feed on AppsCategoryChanged",
      build: buildBloc,
      seed: () => const AppsState(
        status: .success,
        apps: [_app1, _app2],
        categories: _categories,
        totalCount: 3,
        nextOffset: 2,
        hasMore: true,
      ),
      act: (bloc) => bloc.add(const AppsCategoryChanged(categorySlug: "tools")),
      expect: () => const [
        AppsState(
          status: .loading,
          categorySlug: "tools",
          apps: [],
          categories: _categories,
          totalCount: 3,
          nextOffset: 2,
          hasMore: true,
        ),
        AppsState(
          status: .success,
          categorySlug: "tools",
          apps: [_app3],
          categories: _categories,
          totalCount: 1,
          nextOffset: 1,
          hasMore: false,
        ),
      ],
    );

    late int categoryCalls;
    blocTest<AppsBloc, AppsState>(
      "keeps existing items visible during AppsRefreshed and force-refreshes categories",
      build: () {
        categoryCalls = 0;
        return buildBloc(
          onRequest: (request) {
            if (request.url.path == "/api/v1/categories/") {
              categoryCalls += 1;
            }
          },
        );
      },
      seed: () => const AppsState(
        status: .success,
        apps: [_app1, _app2],
        categories: _categories,
        totalCount: 3,
        nextOffset: 2,
        hasMore: true,
      ),
      act: (bloc) => bloc.add(const AppsRefreshed()),
      expect: () => const [
        AppsState(
          status: .refreshing,
          apps: [_app1, _app2],
          categories: _categories,
          totalCount: 3,
          nextOffset: 2,
          hasMore: true,
        ),
        AppsState(
          status: .success,
          apps: [_app1, _app2],
          categories: _categories,
          totalCount: 3,
          nextOffset: 2,
          hasMore: true,
        ),
      ],
      verify: (_) => expect(categoryCalls, 1),
    );

    blocTest<AppsBloc, AppsState>(
      "loads and caches screenshots once per app on AppsScreenshotsRequested",
      build: buildBloc,
      act: (bloc) async {
        bloc.add(AppsScreenshotsRequested(appId: _app1.id));
        await Future<void>.delayed(Duration.zero);
        bloc.add(AppsScreenshotsRequested(appId: _app1.id));
      },
      expect: () => [
        AppsState(loadingScreenshotAppIds: {_app1.id}),
        AppsState(
          screenshotsByAppId: {
            _app1.id: [
              Uri.parse("https://itmo.market/api/v1/apps/${_app1.id}/screenshots/0"),
              Uri.parse("https://itmo.market/api/v1/apps/${_app1.id}/screenshots/1"),
            ],
          },
          loadingScreenshotAppIds: const {},
        ),
      ],
    );

    blocTest<AppsBloc, AppsState>(
      "clears loading flag without caching empty list when screenshot fetch fails",
      build: () => buildBloc(failScreenshots: true),
      act: (bloc) => bloc.add(AppsScreenshotsRequested(appId: _app1.id)),
      expect: () => [
        AppsState(loadingScreenshotAppIds: {_app1.id}),
        const AppsState(
          screenshotsByAppId: {},
          loadingScreenshotAppIds: {},
        ),
      ],
    );
  });
}
