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

void main() {
  const catFinanceId = "22222222-2222-4222-8222-222222222222";
  const catToolsId = "22222222-2222-4222-8222-222222222223";

  group("CategoriesCubit", () {
    test("loads, filters locally, resolves lookups, and refreshes", () async {
      var calls = 0;
      final apiClient = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient((_) async {
          calls += 1;
          return _json([
            {
              "id": catFinanceId,
              "name": "Финансы",
              "slug": "finance",
              "apps_count": calls,
            },
            {
              "id": catToolsId,
              "name": "Инструменты",
              "slug": "tools",
              "apps_count": 4,
            },
          ]);
        }),
      );

      final cubit = CategoriesCubit(
        categoryRepository: CategoryRepository(apiClient: apiClient),
      );
      addTearDown(cubit.close);

      await cubit.load();
      expect(cubit.state.status, CategoriesStatus.success);
      expect(cubit.state.categories, hasLength(2));
      expect(cubit.state.categoryById(catToolsId)?.slug, "tools");
      expect(cubit.state.categoryBySlug("finance")?.name, "Финансы");
      expect(calls, 1);

      // Local filter matches both display name and slug without hitting server.
      cubit.setFilterQuery("tool");
      expect(cubit.state.filteredCategories.map((c) => c.slug), ["tools"]);
      cubit.setFilterQuery("финанс");
      expect(cubit.state.filteredCategories.map((c) => c.slug), ["finance"]);
      cubit.clearFilter();
      expect(cubit.state.filteredCategories, hasLength(2));
      expect(calls, 1);

      // Refresh forces reload while keeping previous categories during refresh.
      final statuses = <CategoriesStatus>[];
      final sub = cubit.stream.listen((s) => statuses.add(s.status));
      addTearDown(sub.cancel);

      await cubit.refresh();
      await pumpEventQueue();
      expect(calls, 2);
      expect(statuses, [CategoriesStatus.refreshing, CategoriesStatus.success]);
      expect(cubit.state.categoryBySlug("finance")?.appsCount, 2);
    });

    test("emits failure state with VendingException on error", () async {
      final apiClient = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient(
          (_) async => _json({"detail": "Unavailable"}, statusCode: 503),
        ),
      );

      final cubit = CategoriesCubit(
        categoryRepository: CategoryRepository(apiClient: apiClient),
      );
      addTearDown(cubit.close);

      await cubit.load();
      expect(cubit.state.status, CategoriesStatus.failure);
      expect(cubit.state.error, isA<VendingServerException>());
    });
  });

  group("ServerHealthCubit", () {
    test("emits healthy on ok response and unhealthy on failure", () async {
      var healthy = true;
      final apiClient = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient((_) async {
          if (healthy) return _json({"status": "ok"});
          throw http.ClientException("Offline");
        }),
      );

      final cubit = ServerHealthCubit(
        appRepository: AppRepository(apiClient: apiClient),
      );
      addTearDown(cubit.close);

      await cubit.checkHealth();
      expect(cubit.state.status, ServerHealthStatus.healthy);
      expect(cubit.state.isHealthy, isTrue);

      healthy = false;
      await cubit.checkHealth();
      expect(cubit.state.status, ServerHealthStatus.unhealthy);
      expect(cubit.state.error, isA<VendingNetworkException>());
    });
  });
}
