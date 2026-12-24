import 'dart:convert';

import 'package:app/app.dart';
import 'package:app/bootstrap.dart';
import 'package:app/data/data.dart';
import 'package:app/features/categories/categories.dart';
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

const _categories = [
  AppCategory(
    id: "22222222-2222-4222-8222-222222222221",
    name: "Education",
    slug: "education",
    appsCount: 3,
  ),
  AppCategory(
    id: "22222222-2222-4222-8222-222222222222",
    name: "Tools",
    slug: "tools",
    appsCount: 1,
  ),
];

void main() {
  testWidgets(
    "CategoriesPage loads categories, selects category, and recovers from error",
    (tester) async {
      var shouldFail = true;
      AppCategory? selected;

      final bootstrap = VendingBootstrap(
        baseUri: Uri.parse("https://itmo.market"),
        httpClient: MockClient((request) async {
          if (shouldFail) {
            return _json({"detail": "Categories unavailable"}, statusCode: 503);
          }
          return _json([for (final c in _categories) c.toJson()]);
        }),
      );
      addTearDown(bootstrap.dispose);

      await tester.pumpWidget(
        VendingTheme(
          child: RepositoryProvider<CategoryRepository>.value(
            value: bootstrap.categoryRepository,
            child: RawMaterialApp(
              home: TouchGroup(
                child: CategoriesPage(
                  onCategorySelected: (category) => selected = category,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("Не удалось загрузить категории"), findsOneWidget);
      expect(find.text("Categories unavailable"), findsOneWidget);

      shouldFail = false;
      await tester.tap(find.text("Повторить"));
      await tester.pumpAndSettle();

      expect(find.text("Education"), findsOneWidget);
      expect(find.text("3 приложения"), findsOneWidget);
      expect(find.text("Tools"), findsOneWidget);
      expect(find.text("1 приложение"), findsOneWidget);

      await tester.tap(find.text("Tools"));
      await tester.pumpAndSettle();
      expect(selected, _categories[1]);
    },
  );
}
