import 'dart:convert';

import 'package:app/app.dart';
import 'package:app/bootstrap.dart';
import 'package:app/data/data.dart';
import 'package:app/features/install/install.dart';
import 'package:app/features/search/search.dart';
import 'package:app/flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _json(Object body, {int statusCode = 200}) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  statusCode,
  headers: const {"content-type": "application/json"},
);

const _eduCategory = AppCategory(
  id: "22222222-2222-4222-8222-222222222221",
  name: "Education",
  slug: "education",
  appsCount: 1,
);

const _app = AppInfo(
  id: "11111111-1111-4111-8111-111111111101",
  name: "my.itmo",
  shortDescription: "Official ITMO student app.",
  fullDescription: "Full description.",
  ageRating: 0,
  categoryId: "22222222-2222-4222-8222-222222222221",
  developer: "ITMO University",
  packageName: "ru.itmo.myitmo",
);

void main() {
  testWidgets(
    "AppSearchPage searches backend, records recent queries, and opens selected app",
    (tester) async {
      AppInfo? selectedApp;

      final bootstrap = VendingBootstrap(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient((request) async {
          if (request.url.path == "/api/v1/categories/") {
            return _json([_eduCategory.toJson()]);
          }
          final query = request.url.queryParameters["search"] ?? "";
          final matches = query.toLowerCase().contains("itmo")
              ? [_app]
              : const <AppInfo>[];
          return _json({
            "items": [for (final item in matches) item.toJson()],
            "total": matches.length,
            "limit": 20,
            "offset": 0,
            "end": true,
          });
        }),
      );
      addTearDown(bootstrap.dispose);

      await tester.pumpWidget(
        VendingTheme(
          child: MultiRepositoryProvider(
            providers: [
              RepositoryProvider<AppRepository>.value(
                value: bootstrap.appRepository,
              ),
              RepositoryProvider<CategoryRepository>.value(
                value: bootstrap.categoryRepository,
              ),
              RepositoryProvider<BuildRepository>.value(
                value: bootstrap.buildRepository,
              ),
              RepositoryProvider<PackageManagerRepository>.value(
                value: bootstrap.packageManagerRepository,
              ),
              RepositoryProvider<PackageInstallRepository>.value(
                value: bootstrap.packageInstallRepository,
              ),
            ],
            child: BlocProvider<AppInstallBloc>(
              create: (context) => AppInstallBloc(
                packageInstallRepository: context
                    .read<PackageInstallRepository>(),
                packageManagerRepository: context
                    .read<PackageManagerRepository>(),
                buildRepository: context.read<BuildRepository>(),
              )..add(const AppInstallSubscriptionRequested()),
              child: RawMaterialApp(
                home: TouchGroup(
                  child: AppSearchPage(
                    onAppSelected: (app) => selectedApp = app,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          "Ищите приложения по названию, разработчику или описанию.",
        ),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField), "itmo");
      await tester.pump(const Duration(milliseconds: 350));
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(find.text("1 результат"), findsOneWidget);
      expect(find.text("my.itmo"), findsOneWidget);

      await tester.tap(find.text("my.itmo"));
      await tester.pumpAndSettle();
      expect(selectedApp, _app);

      // Clearing search shows recorded recent query.
      await tester.tap(find.byTooltip("Очистить поиск"));
      await tester.pumpAndSettle();
      expect(find.text("Недавние запросы"), findsOneWidget);
      expect(find.text("itmo"), findsOneWidget);
    },
  );
}
