import 'dart:convert';

import 'package:app/blocs/blocs.dart';
import 'package:app/repositories/repositories.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _json(Object body, {int statusCode = 200}) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  statusCode,
  headers: const {"content-type": "application/json"},
);

Map<String, Object?> _appJson(String id, String name, String categoryId) => {
  "id": id,
  "name": name,
  "description_short": "$name short",
  "description_full": "$name full",
  "age_rating": 0,
  "category_id": categoryId,
  "developer": "ITMO",
  "package_name": "ru.itmo.${name.toLowerCase()}",
};

void main() {
  const catToolsId = "22222222-2222-4222-8222-222222222223";
  const app1Id = "11111111-1111-4111-8111-111111111101";
  const app2Id = "11111111-1111-4111-8111-111111111102";
  const app3Id = "11111111-1111-4111-8111-111111111103";

  group("AppsBloc", () {
    test("loads pages, deduplicates, preserves items on pagination error, and refreshes", () async {
      var failPage2 = true;
      final apiClient = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient((request) async {
          final offset = int.parse(request.url.queryParameters["offset"]!);
          final category = request.url.queryParameters["category"];
          if (category == "tools") {
            return _json({
              "items": [_appJson(app3Id, "Calc", catToolsId)],
              "total": 1,
              "limit": 2,
              "offset": 0,
              "end": true,
            });
          }
          if (offset == 0) {
            return _json({
              "items": [
                _appJson(app1Id, "AppOne", catToolsId),
                _appJson(app2Id, "AppTwo", catToolsId),
              ],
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
            "items": [
              // Include app2Id again to verify deduplication.
              _appJson(app2Id, "AppTwo", catToolsId),
              _appJson(app3Id, "AppThree", catToolsId),
            ],
            "total": 3,
            "limit": 2,
            "offset": 2,
            "end": true,
          });
        }),
      );

      final bloc = AppsBloc(
        appRepository: AppRepository(apiClient: apiClient),
        pageSize: 2,
      );
      addTearDown(bloc.close);

      bloc.add(const AppsStarted());
      await bloc.stream.firstWhere((s) => s.status == .success);
      expect(bloc.state.apps.map((a) => a.id), [app1Id, app2Id]);
      expect(bloc.state.hasMore, isTrue);
      expect(bloc.state.nextOffset, 2);

      // Pagination failure preserves existing page-1 apps and records paginationError.
      bloc.add(const AppsNextPageRequested());
      await bloc.stream.firstWhere((s) => s.paginationError != null);
      expect(bloc.state.status, AppsStatus.success);
      expect(bloc.state.apps.map((a) => a.id), [app1Id, app2Id]);
      expect(bloc.state.paginationError, isA<VendingServerException>());

      // Retrying pagination succeeds and deduplicates app2Id.
      failPage2 = false;
      bloc.add(const AppsNextPageRequested());
      await bloc.stream.firstWhere((s) => !s.hasMore);
      expect(bloc.state.apps.map((a) => a.id), [app1Id, app2Id, app3Id]);
      expect(bloc.state.paginationError, isNull);

      // Pull-to-refresh emits refreshing while preserving items, then reloads offset 0.
      final refreshStates = <AppsState>[];
      final sub = bloc.stream.listen(refreshStates.add);
      addTearDown(sub.cancel);
      bloc.add(const AppsRefreshed());
      await bloc.stream.firstWhere((s) => !s.isRefreshing);
      expect(refreshStates.first.status, AppsStatus.refreshing);
      expect(refreshStates.first.apps, hasLength(3));
      expect(bloc.state.apps.map((a) => a.id), [app1Id, app2Id]);

      // Switching category loads scoped apps.
      bloc.add(const AppsCategoryChanged(categorySlug: "tools"));
      await bloc.stream.firstWhere(
        (s) => s.categorySlug == "tools" && s.status == .success,
      );
      expect(bloc.state.apps.map((a) => a.id), [app3Id]);
    });
  });

  group("AppSearchBloc", () {
    test("debounces typing, submits immediately, records recents, paginates, and clears", () async {
      final receivedQueries = <String>[];
      final apiClient = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient((request) async {
          final search = request.url.queryParameters["search"] ?? "";
          final offset = int.parse(request.url.queryParameters["offset"]!);
          receivedQueries.add("$search@$offset");
          if (search == "calc" && offset == 0) {
            return _json({
              "items": [_appJson(app1Id, "SuperCalc", catToolsId)],
              "total": 2,
              "limit": 1,
              "offset": 0,
              "end": false,
            });
          }
          if (search == "calc" && offset == 1) {
            return _json({
              "items": [_appJson(app2Id, "ProCalc", catToolsId)],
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

      final bloc = AppSearchBloc(
        appRepository: AppRepository(apiClient: apiClient),
        categorySlug: "tools",
        debounceDuration: const Duration(milliseconds: 30),
        pageSize: 1,
        maxRecentQueries: 2,
      );
      addTearDown(bloc.close);

      // Rapid keystrokes debounce down to the final query.
      bloc
        ..add(const AppSearchQueryChanged(query: "c"))
        ..add(const AppSearchQueryChanged(query: "ca"))
        ..add(const AppSearchQueryChanged(query: "calc"));

      await bloc.stream.firstWhere((s) => s.status == .success);
      expect(receivedQueries, ["calc@0"]);
      expect(bloc.state.results.single.id, app1Id);
      expect(bloc.state.hasMore, isTrue);

      // Paginate search results.
      bloc.add(const AppSearchNextPageRequested());
      await bloc.stream.firstWhere((s) => s.results.length == 2);
      expect(bloc.state.results.map((a) => a.id), [app1Id, app2Id]);
      expect(bloc.state.hasMore, isFalse);

      // Explicit submission executes immediately and updates recentQueries.
      bloc.add(const AppSearchSubmitted(query: "maps"));
      await bloc.stream.firstWhere(
        (s) => s.query == "maps" && s.status == .success,
      );
      expect(bloc.state.recentQueries, ["maps"]);
      expect(bloc.state.isEmpty, isTrue);

      bloc.add(const AppSearchSubmitted(query: "calc"));
      await bloc.stream.firstWhere(
        (s) => s.query == "calc" && s.status == .success,
      );
      bloc.add(const AppSearchSubmitted(query: "bank"));
      await bloc.stream.firstWhere(
        (s) => s.query == "bank" && s.status == .success,
      );
      // Capped at maxRecentQueries = 2.
      expect(bloc.state.recentQueries, ["bank", "calc"]);

      // Clearing resets immediately and preserves recentQueries.
      bloc.add(const AppSearchCleared());
      await bloc.stream.firstWhere((s) => s.status == .initial);
      expect(bloc.state.query, isEmpty);
      expect(bloc.state.results, isEmpty);
      expect(bloc.state.recentQueries, ["bank", "calc"]);

      // Managing recent queries.
      bloc.add(const AppSearchRecentQueryRemoved(query: "bank"));
      await bloc.stream.firstWhere((s) => s.recentQueries.length == 1);
      expect(bloc.state.recentQueries, ["calc"]);

      bloc.add(const AppSearchRecentQueriesCleared());
      await bloc.stream.firstWhere((s) => s.recentQueries.isEmpty);
    });

    test("retries failed search query cleanly", () async {
      var shouldFail = true;
      final apiClient = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient((_) async {
          if (shouldFail) {
            return _json({"detail": "Server error"}, statusCode: 500);
          }
          return _json({
            "items": [_appJson(app1Id, "SuperCalc", catToolsId)],
            "total": 1,
            "limit": 20,
            "offset": 0,
            "end": true,
          });
        }),
      );

      final bloc = AppSearchBloc(
        appRepository: AppRepository(apiClient: apiClient),
        debounceDuration: Duration.zero,
      );
      addTearDown(bloc.close);

      bloc.add(const AppSearchSubmitted(query: "calc"));
      await bloc.stream.firstWhere((s) => s.status == .failure);
      expect(bloc.state.error, isA<VendingServerException>());

      shouldFail = false;
      bloc.add(const AppSearchRetried());
      await bloc.stream.firstWhere((s) => s.status == .success);
      expect(bloc.state.results.single.id, app1Id);
    });
  });
}
