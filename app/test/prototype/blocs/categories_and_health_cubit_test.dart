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

void main() {
  const financeCategory = AppCategory(
    id: "22222222-2222-4222-8222-222222222222",
    name: "Финансы",
    slug: "finance",
    appsCount: 1,
  );
  const toolsCategory = AppCategory(
    id: "22222222-2222-4222-8222-222222222223",
    name: "Инструменты",
    slug: "tools",
    appsCount: 4,
  );

  group("CategoriesCubit", () {
    late int requestCount;

    CategoriesCubit buildCubit({int statusCode = 200}) {
      requestCount = 0;
      final apiClient = VendingApiClient(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient((_) async {
          requestCount += 1;
          if (statusCode != 200) {
            return _json({"detail": "Unavailable"}, statusCode: statusCode);
          }
          return _json([
            financeCategory.copyWith(appsCount: requestCount).toJson(),
            toolsCategory.toJson(),
          ]);
        }),
      );
      return CategoriesCubit(
        categoryRepository: CategoryRepository(apiClient: apiClient),
      );
    }

    blocTest<CategoriesCubit, CategoriesState>(
      "emits [loading, success] and exposes id/slug lookups on load",
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => const [
        CategoriesState(status: .loading),
        CategoriesState(
          status: .success,
          categories: [financeCategory, toolsCategory],
        ),
      ],
      verify: (cubit) {
        expect(requestCount, 1);
        expect(cubit.state.categoryById(toolsCategory.id), toolsCategory);
        expect(cubit.state.categoryBySlug("finance"), financeCategory);
      },
    );

    blocTest<CategoriesCubit, CategoriesState>(
      "filters categories locally by name and slug without hitting the server",
      build: buildCubit,
      seed: () => const CategoriesState(
        status: .success,
        categories: [financeCategory, toolsCategory],
      ),
      act: (cubit) => cubit
        ..setFilterQuery("tool")
        ..setFilterQuery("финанс")
        ..clearFilter(),
      expect: () => const [
        CategoriesState(
          status: .success,
          categories: [financeCategory, toolsCategory],
          filterQuery: "tool",
        ),
        CategoriesState(
          status: .success,
          categories: [financeCategory, toolsCategory],
          filterQuery: "финанс",
        ),
        CategoriesState(
          status: .success,
          categories: [financeCategory, toolsCategory],
          filterQuery: "",
        ),
      ],
      verify: (cubit) {
        expect(requestCount, 0);
        expect(
          cubit.state
              .copyWith(filterQuery: "tool")
              .filteredCategories
              .map((c) => c.slug),
          ["tools"],
        );
        expect(
          cubit.state
              .copyWith(filterQuery: "финанс")
              .filteredCategories
              .map((c) => c.slug),
          ["finance"],
        );
      },
    );

    blocTest<CategoriesCubit, CategoriesState>(
      "emits [refreshing, success] while preserving previous categories on refresh",
      build: buildCubit,
      seed: () => CategoriesState(
        status: .success,
        categories: [financeCategory.copyWith(appsCount: 99), toolsCategory],
      ),
      act: (cubit) => cubit.refresh(),
      expect: () => [
        CategoriesState(
          status: .refreshing,
          categories: [financeCategory.copyWith(appsCount: 99), toolsCategory],
        ),
        const CategoriesState(
          status: .success,
          categories: [financeCategory, toolsCategory],
        ),
      ],
      verify: (_) => expect(requestCount, 1),
    );

    blocTest<CategoriesCubit, CategoriesState>(
      "emits [loading, failure] with VendingServerException on 503",
      build: () => buildCubit(statusCode: 503),
      act: (cubit) => cubit.load(),
      expect: () => [
        const CategoriesState(status: .loading),
        isA<CategoriesState>()
            .having((s) => s.status, "status", CategoriesStatus.failure)
            .having((s) => s.error, "error", isA<VendingServerException>()),
      ],
    );
  });

  group("ServerHealthCubit", () {
    blocTest<ServerHealthCubit, ServerHealthState>(
      "emits [checking, healthy] when /api/v1/health returns ok",
      build: () => ServerHealthCubit(
        appRepository: AppRepository(
          apiClient: VendingApiClient(
            baseUri: Uri.parse("https://itmo.market"),
            httpClient: MockClient((_) async => _json({"status": "ok"})),
          ),
        ),
      ),
      act: (cubit) => cubit.checkHealth(),
      expect: () => const [
        ServerHealthState(status: .checking),
        ServerHealthState(
          status: .healthy,
          health: HealthStatus(status: "ok"),
        ),
      ],
    );

    blocTest<ServerHealthCubit, ServerHealthState>(
      "emits [checking, unhealthy] with VendingNetworkException when offline",
      build: () => ServerHealthCubit(
        appRepository: AppRepository(
          apiClient: VendingApiClient(
            baseUri: Uri.parse("https://itmo.market"),
            httpClient: MockClient(
              (_) async => throw http.ClientException("Offline"),
            ),
          ),
        ),
      ),
      act: (cubit) => cubit.checkHealth(),
      expect: () => [
        const ServerHealthState(status: .checking),
        isA<ServerHealthState>()
            .having((s) => s.status, "status", ServerHealthStatus.unhealthy)
            .having((s) => s.error, "error", isA<VendingNetworkException>()),
      ],
    );
  });
}
