import 'dart:convert';

import 'package:app/app.dart';
import 'package:app/bootstrap.dart';
import 'package:app/data/data.dart';
import 'package:app/features/apps/apps.dart';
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
  id: "22222222-2222-4222-8222-222222222224",
  name: "Education",
  slug: "education",
  appsCount: 1,
);

const _toolsCategory = AppCategory(
  id: "22222222-2222-4222-8222-222222222223",
  name: "Tools",
  slug: "tools",
  appsCount: 1,
);

const _eduApp = AppInfo(
  id: "11111111-1111-4111-8111-111111111101",
  name: "my.itmo",
  shortDescription: "Official ITMO student app.",
  fullDescription: "Full description.",
  ageRating: 0,
  categoryId: "22222222-2222-4222-8222-222222222224",
  developer: "ITMO University",
  packageName: "ru.itmo.myitmo",
);

const _toolsApp = AppInfo(
  id: "11111111-1111-4111-8111-111111111102",
  name: "ITMO.Map",
  shortDescription: "Campus indoor navigation.",
  fullDescription: "Full map description.",
  ageRating: 6,
  categoryId: "22222222-2222-4222-8222-222222222223",
  developer: "ITMO Dev",
  packageName: "ru.itmo.map",
);

Widget _buildTestApp({
  required VendingBootstrap bootstrap,
  required Widget home,
}) => VendingTheme(
  child: MultiRepositoryProvider(
    providers: [
      RepositoryProvider<AppRepository>.value(value: bootstrap.appRepository),
      RepositoryProvider<CategoryRepository>.value(
        value: bootstrap.categoryRepository,
      ),
      RepositoryProvider<BuildRepository>.value(
        value: bootstrap.buildRepository,
      ),
      RepositoryProvider<PackageInstallRepository>.value(
        value: bootstrap.packageInstallRepository,
      ),
    ],
    child: RawMaterialApp(
      home: TouchGroup(child: home),
    ),
  ),
);

void main() {
  testWidgets(
    "AppsPage loads catalog, filters by category, expands item, and triggers callbacks",
    (tester) async {
      var screenshotsRequested = 0;
      AppInfo? tappedApp;

      final bootstrap = VendingBootstrap(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient((request) async {
          if (request.url.path == "/api/v1/categories/") {
            return _json([_eduCategory.toJson(), _toolsCategory.toJson()]);
          }
          if (request.url.path.endsWith("/screenshots/")) {
            screenshotsRequested += 1;
            return _json(const <String>[]);
          }
          final category = request.url.queryParameters["category"];
          final items = switch (category) {
            "tools" => [_toolsApp],
            "education" => [_eduApp],
            _ => [_eduApp, _toolsApp],
          };
          return _json({
            "items": [for (final app in items) app.toJson()],
            "total": items.length,
            "limit": 20,
            "offset": 0,
            "end": true,
          });
        }),
      );
      addTearDown(bootstrap.dispose);

      await tester.pumpWidget(
        _buildTestApp(
          bootstrap: bootstrap,
          home: AppsPage(
            onAppSelected: (app) => tappedApp = app,
            onSearchPressed: (_) {},
            onCategoriesPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Apps header count, category filter chips, and both apps rendered.
      expect(find.text("Приложения · 2"), findsOneWidget);
      expect(find.text("Все"), findsOneWidget);
      expect(find.text("Education"), findsWidgets);
      expect(find.text("Tools"), findsWidgets);
      expect(find.text("my.itmo"), findsWidgets);
      expect(find.text("ITMO.Map"), findsWidgets);

      // Expand first app item and verify screenshots request + expanded metadata.
      await tester.tap(find.byTooltip("Развернуть").first);
      await tester.pumpAndSettle();
      expect(screenshotsRequested, 1);
      expect(find.text("Official ITMO student app."), findsOneWidget);
      expect(find.text("ITMO University"), findsOneWidget);

      // Filter by Tools category chip.
      await tester.tap(find.widgetWithText(CategoryFilterChip, "Tools"));
      await tester.pumpAndSettle();
      expect(find.text("Приложения · 1"), findsOneWidget);
      expect(find.text("ITMO.Map"), findsWidgets);
      expect(find.text("my.itmo"), findsNothing);

      // Tap app item invokes onAppSelected.
      await tester.tap(find.byType(AppListItem).first);
      await tester.pumpAndSettle();
      expect(tappedApp, _toolsApp);
    },
  );

  testWidgets(
    "AppsPage shows error view on initial failure and recovers on Retry",
    (tester) async {
      var shouldFail = true;
      final bootstrap = VendingBootstrap(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient((request) async {
          if (request.url.path == "/api/v1/categories/") {
            return _json([_eduCategory.toJson()]);
          }
          if (shouldFail) {
            return _json({"detail": "Backend unavailable"}, statusCode: 503);
          }
          return _json({
            "items": [_eduApp.toJson()],
            "total": 1,
            "limit": 20,
            "offset": 0,
            "end": true,
          });
        }),
      );
      addTearDown(bootstrap.dispose);

      await tester.pumpWidget(
        _buildTestApp(bootstrap: bootstrap, home: const AppsPage()),
      );
      await tester.pumpAndSettle();

      expect(find.text("Не удалось загрузить приложения"), findsOneWidget);
      expect(find.text("Backend unavailable"), findsOneWidget);

      shouldFail = false;
      await tester.tap(find.text("Повторить"));
      await tester.pumpAndSettle();

      expect(find.text("Приложения · 1"), findsOneWidget);
      expect(find.text("my.itmo"), findsWidgets);
    },
  );

  testWidgets(
    "AppsPage preserves expanded item state when scrolled off-screen and back",
    (tester) async {
      final manyApps = List<AppInfo>.generate(
        20,
        (i) => AppInfo(
          id: "11111111-1111-4111-8111-${i.toString().padLeft(12, "0")}",
          name: "App $i",
          shortDescription: "Short description $i",
          fullDescription: "Full description $i",
          ageRating: 0,
          categoryId: _eduCategory.id,
          developer: "ITMO",
          packageName: "ru.itmo.app$i",
        ),
      );

      final bootstrap = VendingBootstrap(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient((request) async {
          if (request.url.path == "/api/v1/categories/") {
            return _json([_eduCategory.toJson()]);
          }
          if (request.url.path.endsWith("/screenshots/")) {
            return _json(const <String>[]);
          }
          return _json({
            "items": [for (final app in manyApps) app.toJson()],
            "total": manyApps.length,
            "limit": 20,
            "offset": 0,
            "end": true,
          });
        }),
      );
      addTearDown(bootstrap.dispose);

      await tester.pumpWidget(
        _buildTestApp(bootstrap: bootstrap, home: const AppsPage()),
      );
      await tester.pumpAndSettle();

      // Expand the first item ("App 0").
      await tester.tap(find.byTooltip("Развернуть").first);
      await tester.pumpAndSettle();
      expect(find.byTooltip("Свернуть"), findsOneWidget);

      // Scroll far down so "App 0" is recycled out of the sliver viewport.
      final scrollable = find.byType(CustomScrollView);
      await tester.drag(scrollable, const Offset(0.0, -2000.0));
      await tester.pumpAndSettle();
      expect(find.text("App 0"), findsNothing);

      // Scroll back to the top -> "App 0" remains expanded.
      await tester.drag(scrollable, const Offset(0.0, 2500.0));
      await tester.pumpAndSettle();
      expect(find.text("App 0"), findsWidgets);
      expect(find.byTooltip("Свернуть"), findsOneWidget);
    },
  );
}
