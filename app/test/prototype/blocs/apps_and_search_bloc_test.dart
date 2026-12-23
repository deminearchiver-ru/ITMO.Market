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

const _toolsCategoryId = "22222222-2222-4222-8222-222222222223";

const _app1 = AppInfo(
  id: "11111111-1111-4111-8111-111111111101",
  name: "AppOne",
  shortDescription: "AppOne short",
  fullDescription: "AppOne full",
  ageRating: 0,
  categoryId: _toolsCategoryId,
  developer: "ITMO",
  packageName: "ru.itmo.appone",
);

const _app2 = AppInfo(
  id: "11111111-1111-4111-8111-111111111102",
  name: "AppTwo",
  shortDescription: "AppTwo short",
  fullDescription: "AppTwo full",
  ageRating: 0,
  categoryId: _toolsCategoryId,
  developer: "ITMO",
  packageName: "ru.itmo.apptwo",
);

const _app3 = AppInfo(
  id: "11111111-1111-4111-8111-111111111103",
  name: "AppThree",
  shortDescription: "AppThree short",
  fullDescription: "AppThree full",
  ageRating: 0,
  categoryId: _toolsCategoryId,
  developer: "ITMO",
  packageName: "ru.itmo.appthree",
);

void main() {
  group("AppsBloc", () {
    AppsBloc buildBloc({bool failPage2 = false}) {
      final apiClient = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient((request) async {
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
        pageSize: 2,
      );
    }

    blocTest<AppsBloc, AppsState>(
      "emits [loading, success] with first page on AppsStarted",
      build: buildBloc,
      act: (bloc) => bloc.add(const AppsStarted()),
      expect: () => const [
        AppsState(status: .loading),
        AppsState(
          status: .success,
          apps: [_app1, _app2],
          totalCount: 3,
          nextOffset: 2,
          hasMore: true,
        ),
      ],
    );

    blocTest<AppsBloc, AppsState>(
      "deduplicates next page items and drops duplicate concurrent load-more events",
      build: buildBloc,
      seed: () => const AppsState(
        status: .success,
        apps: [_app1, _app2],
        totalCount: 3,
        nextOffset: 2,
        hasMore: true,
      ),
      act: (bloc) => bloc
        ..add(const AppsNextPageRequested())
        ..add(const AppsNextPageRequested()),
      expect: () => const [
        AppsState(
          status: .success,
          apps: [_app1, _app2],
          totalCount: 3,
          nextOffset: 2,
          hasMore: true,
          isLoadingMore: true,
        ),
        AppsState(
          status: .success,
          apps: [_app1, _app2, _app3],
          totalCount: 3,
          nextOffset: 4,
          hasMore: false,
          isLoadingMore: false,
        ),
      ],
    );

    blocTest<AppsBloc, AppsState>(
      "preserves existing items and sets paginationError on page-2 failure",
      build: () => buildBloc(failPage2: true),
      seed: () => const AppsState(
        status: .success,
        apps: [_app1, _app2],
        totalCount: 3,
        nextOffset: 2,
        hasMore: true,
      ),
      act: (bloc) => bloc.add(const AppsNextPageRequested()),
      expect: () => [
        const AppsState(
          status: .success,
          apps: [_app1, _app2],
          totalCount: 3,
          nextOffset: 2,
          hasMore: true,
          isLoadingMore: true,
        ),
        isA<AppsState>()
            .having((s) => s.status, "status", AppsStatus.success)
            .having((s) => s.apps, "apps", const [_app1, _app2])
            .having((s) => s.isLoadingMore, "isLoadingMore", isFalse)
            .having(
              (s) => s.paginationError,
              "paginationError",
              isA<VendingServerException>(),
            ),
      ],
    );

    blocTest<AppsBloc, AppsState>(
      "emits [refreshing (items preserved), success] on AppsRefreshed",
      build: buildBloc,
      seed: () => const AppsState(
        status: .success,
        apps: [_app1, _app2, _app3],
        totalCount: 3,
        nextOffset: 4,
        hasMore: false,
      ),
      act: (bloc) => bloc.add(const AppsRefreshed()),
      expect: () => const [
        AppsState(
          status: .refreshing,
          apps: [_app1, _app2, _app3],
          totalCount: 3,
          nextOffset: 4,
          hasMore: false,
        ),
        AppsState(
          status: .success,
          apps: [_app1, _app2],
          totalCount: 3,
          nextOffset: 2,
          hasMore: true,
        ),
      ],
    );

    blocTest<AppsBloc, AppsState>(
      "reloads scoped feed on AppsCategoryChanged",
      build: buildBloc,
      act: (bloc) => bloc.add(const AppsCategoryChanged(categorySlug: "tools")),
      expect: () => const [
        AppsState(status: .loading, categorySlug: "tools"),
        AppsState(
          status: .success,
          categorySlug: "tools",
          apps: [_app3],
          totalCount: 1,
          nextOffset: 1,
          hasMore: false,
        ),
      ],
    );
  });

  group("AppSearchBloc", () {
    late List<String> receivedQueries;

    AppSearchBloc buildSearchBloc({
      Duration debounceDuration = const Duration(milliseconds: 30),
      bool fail = false,
    }) {
      receivedQueries = [];
      final apiClient = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient((request) async {
          if (fail) {
            return _json({"detail": "Server error"}, statusCode: 500);
          }
          final search = request.url.queryParameters["search"] ?? "";
          final offset = int.parse(request.url.queryParameters["offset"]!);
          receivedQueries.add("$search@$offset");
          if (search == "calc" && offset == 0) {
            return _json({
              "items": [_app1.toJson()],
              "total": 2,
              "limit": 1,
              "offset": 0,
              "end": false,
            });
          }
          if (search == "calc" && offset == 1) {
            return _json({
              "items": [_app2.toJson()],
              "total": 2,
              "limit": 1,
              "offset": 1,
              "end": true,
            });
          }
          return _json({
            "items": <Object?>[],
            "total": 0,
            "limit": 1,
            "offset": 0,
            "end": true,
          });
        }),
      );
      return AppSearchBloc(
        appRepository: AppRepository(apiClient: apiClient),
        categorySlug: "tools",
        debounceDuration: debounceDuration,
        pageSize: 1,
        maximumRecentQueries: 2,
      );
    }

    blocTest<AppSearchBloc, AppSearchState>(
      "debounces typing bursts into a single server query",
      build: buildSearchBloc,
      act: (bloc) => bloc
        ..add(const AppSearchQueryChanged(query: "c"))
        ..add(const AppSearchQueryChanged(query: "ca"))
        ..add(const AppSearchQueryChanged(query: "calc")),
      wait: const Duration(milliseconds: 80),
      expect: () => const [
        AppSearchState(status: .loading, query: "calc", categorySlug: "tools"),
        AppSearchState(
          status: .success,
          query: "calc",
          categorySlug: "tools",
          results: [_app1],
          totalCount: 2,
          nextOffset: 1,
          hasMore: true,
        ),
      ],
      verify: (_) => expect(receivedQueries, ["calc@0"]),
    );

    blocTest<AppSearchBloc, AppSearchState>(
      "paginates search results on AppSearchNextPageRequested",
      build: buildSearchBloc,
      seed: () => const AppSearchState(
        status: .success,
        query: "calc",
        categorySlug: "tools",
        results: [_app1],
        totalCount: 2,
        nextOffset: 1,
        hasMore: true,
      ),
      act: (bloc) => bloc.add(const AppSearchNextPageRequested()),
      expect: () => const [
        AppSearchState(
          status: .success,
          query: "calc",
          categorySlug: "tools",
          results: [_app1],
          totalCount: 2,
          nextOffset: 1,
          hasMore: true,
          isLoadingMore: true,
        ),
        AppSearchState(
          status: .success,
          query: "calc",
          categorySlug: "tools",
          results: [_app1, _app2],
          totalCount: 2,
          nextOffset: 2,
          hasMore: false,
          isLoadingMore: false,
        ),
      ],
    );

    blocTest<AppSearchBloc, AppSearchState>(
      "submits immediately, caps recentQueries, and clears without dropping recents",
      build: buildSearchBloc,
      seed: () => const AppSearchState(
        categorySlug: "tools",
        recentQueries: ["maps", "old"],
      ),
      act: (bloc) async {
        bloc.add(const AppSearchSubmitted(query: "bank"));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        bloc.add(const AppSearchCleared());
      },
      expect: () => const [
        AppSearchState(
          status: .loading,
          query: "bank",
          categorySlug: "tools",
          recentQueries: ["bank", "maps"],
        ),
        AppSearchState(
          status: .success,
          query: "bank",
          categorySlug: "tools",
          results: [],
          totalCount: 0,
          nextOffset: 0,
          hasMore: false,
          recentQueries: ["bank", "maps"],
        ),
        AppSearchState(
          status: .initial,
          query: "",
          categorySlug: "tools",
          recentQueries: ["bank", "maps"],
        ),
      ],
    );

    blocTest<AppSearchBloc, AppSearchState>(
      "cancels pending debounced query immediately on AppSearchCleared",
      build: () =>
          buildSearchBloc(debounceDuration: const Duration(milliseconds: 50)),
      act: (bloc) => bloc
        ..add(const AppSearchQueryChanged(query: "calc"))
        ..add(const AppSearchCleared()),
      wait: const Duration(milliseconds: 90),
      expect: () => const <AppSearchState>[],
      verify: (_) => expect(receivedQueries, isEmpty),
    );

    blocTest<AppSearchBloc, AppSearchState>(
      "retries failed query on AppSearchRetried",
      build: () => buildSearchBloc(debounceDuration: Duration.zero),
      seed: () => const AppSearchState(
        status: .failure,
        query: "calc",
        categorySlug: "tools",
        error: VendingServerException(statusCode: 500, message: "Server error"),
      ),
      act: (bloc) => bloc.add(const AppSearchRetried()),
      expect: () => const [
        AppSearchState(status: .loading, query: "calc", categorySlug: "tools"),
        AppSearchState(
          status: .success,
          query: "calc",
          categorySlug: "tools",
          results: [_app1],
          totalCount: 2,
          nextOffset: 1,
          hasMore: true,
        ),
      ],
    );

    blocTest<AppSearchBloc, AppSearchState>(
      "removes and clears recent queries",
      build: buildSearchBloc,
      seed: () => const AppSearchState(
        categorySlug: "tools",
        recentQueries: ["bank", "calc"],
      ),
      act: (bloc) => bloc
        ..add(const AppSearchRecentQueryRemoved(query: "bank"))
        ..add(const AppSearchRecentQueriesCleared()),
      expect: () => const [
        AppSearchState(categorySlug: "tools", recentQueries: ["calc"]),
        AppSearchState(categorySlug: "tools", recentQueries: []),
      ],
    );
  });
}
