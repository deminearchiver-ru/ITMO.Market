import 'dart:convert';

import 'package:app/app.dart';
import 'package:app/bootstrap.dart';
import 'package:app/data/data.dart';
import 'package:app/features/settings/settings.dart';
import 'package:app/flutter.dart';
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
  group("SettingsCubit", () {
    blocTest<SettingsCubit, AppSettings>(
      "emits updated AppSettings for theme, dynamic color, server URL, and first run",
      build: () => SettingsCubit(
        settingsRepository: InMemorySettingsRepository(),
      ),
      act: (cubit) async {
        await cubit.setThemeMode(.dark);
        await cubit.setUseDynamicColor(false);
        await cubit.setCustomServerUrl("https://staging.itmo.market");
        await cubit.setUseCustomServerUrl(true);
        await cubit.setFirstRun(false);
        await cubit.resetServerUrl();
      },
      expect: () => const [
        AppSettings(themeMode: .dark),
        AppSettings(themeMode: .dark, useDynamicColor: false),
        AppSettings(
          themeMode: .dark,
          useDynamicColor: false,
          customServerUrl: "https://staging.itmo.market",
        ),
        AppSettings(
          themeMode: .dark,
          useDynamicColor: false,
          useCustomServerUrl: true,
          customServerUrl: "https://staging.itmo.market",
        ),
        AppSettings(
          themeMode: .dark,
          useDynamicColor: false,
          useCustomServerUrl: true,
          customServerUrl: "https://staging.itmo.market",
          isFirstRun: false,
        ),
        AppSettings(
          themeMode: .dark,
          useDynamicColor: false,
          useCustomServerUrl: false,
          customServerUrl: null,
          isFirstRun: false,
        ),
      ],
    );
  });

  testWidgets(
    "SettingsPage updates theme mode, dynamic color, custom server URL, and first-run flag live",
    (tester) async {
      final settingsRepo = InMemorySettingsRepository(
        initialSettings: const AppSettings(isFirstRun: false),
      );
      final bootstrap = VendingBootstrap(
        baseUri: Uri.parse("http://10.0.2.2:8000"),
        settingsRepository: settingsRepo,
        httpClient: MockClient((request) async {
          if (request.url.path == "/api/v1/categories/") {
            return _json(const <Object>[]);
          }
          return _json({
            "items": const <Object>[],
            "total": 0,
            "limit": 20,
            "offset": 0,
            "end": true,
          });
        }),
      );
      addTearDown(bootstrap.dispose);

      await tester.pumpWidget(VendingApp(bootstrap: bootstrap));
      await tester.pumpAndSettle();

      // Open Settings from AppsPage overflow menu.
      await tester.tap(find.byType(MoreVertIcon));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Настройки"));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsPage), findsOneWidget);

      // Switch theme to Dark -> persists and switches ColorTheme brightness live.
      await tester.tap(find.text("Тёмная"));
      await tester.pumpAndSettle();
      expect(settingsRepo.currentSettings.themeMode, AppThemeMode.dark);
      final darkColorTheme = ColorTheme.of(
        tester.element(find.byType(SettingsPage)),
      );
      expect(
        ThemeData.estimateBrightnessForColor(darkColorTheme.surface),
        Brightness.dark,
      );

      // Toggle Dynamic color off.
      await tester.tap(find.text("Динамические цвета"));
      await tester.pumpAndSettle();
      expect(settingsRepo.currentSettings.useDynamicColor, isFalse);

      // Scroll to Developer & server section.
      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0.0, -400.0),
      );
      await tester.pumpAndSettle();

      // Invalid URL shows inline validation error.
      await tester.enterText(find.byType(TextField), "not-a-valid-url");
      await tester.tap(find.text("Сохранить"));
      await tester.pumpAndSettle();
      expect(
        find.text("Введите корректный адрес http:// или https://"),
        findsOneWidget,
      );
      expect(bootstrap.apiClient.baseUri, Uri.parse("http://10.0.2.2:8000/"));

      // Valid custom URL persists and updates active VendingApiClient.baseUri.
      await tester.enterText(
        find.byType(TextField),
        "https://staging.itmo.market:8443",
      );
      await tester.tap(find.text("Сохранить"));
      await tester.pumpAndSettle();
      expect(settingsRepo.currentSettings.useCustomServerUrl, isTrue);
      expect(
        settingsRepo.currentSettings.customServerUrl,
        "https://staging.itmo.market:8443",
      );
      expect(
        bootstrap.apiClient.baseUri,
        Uri.parse("https://staging.itmo.market:8443/"),
      );

      // Reset restores default server URL.
      await tester.tap(find.text("Сбросить"));
      await tester.pumpAndSettle();
      expect(settingsRepo.currentSettings.useCustomServerUrl, isFalse);
      expect(settingsRepo.currentSettings.customServerUrl, isNull);
      expect(bootstrap.apiClient.baseUri, Uri.parse("http://10.0.2.2:8000/"));

      // Scroll slightly further and toggle First run flag on.
      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0.0, -250.0),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text("Флаг первого запуска"));
      await tester.pumpAndSettle();
      expect(settingsRepo.currentSettings.isFirstRun, isTrue);
    },
  );

  testWidgets(
    "SettingsPage toggling custom server switch saves edited URL and reloads AppsPage from the new server",
    (tester) async {
      const serverAApp = AppInfo(
        id: "11111111-1111-4111-8111-111111111101",
        name: "LocalApp",
        shortDescription: "From server A",
        fullDescription: "Full A",
        ageRating: 0,
        categoryId: "22222222-2222-4222-8222-222222222201",
        developer: "ITMO",
        packageName: "ru.itmo.local",
      );
      const serverBApp = AppInfo(
        id: "11111111-1111-4111-8111-111111111102",
        name: "ShowcaseApp",
        shortDescription: "From server B",
        fullDescription: "Full B",
        ageRating: 0,
        categoryId: "22222222-2222-4222-8222-222222222202",
        developer: "ITMO",
        packageName: "ru.itmo.showcase",
      );

      final settingsRepo = InMemorySettingsRepository(
        initialSettings: const AppSettings(isFirstRun: false),
      );
      final bootstrap = VendingBootstrap(
        baseUri: Uri.parse("http://10.0.2.2:8000"),
        settingsRepository: settingsRepo,
        httpClient: MockClient((request) async {
          final isServerB = request.url.host == "demo.itmo.market";
          if (request.url.path == "/api/v1/categories/") {
            return _json([
              AppCategory(
                id: isServerB
                    ? "22222222-2222-4222-8222-222222222202"
                    : "22222222-2222-4222-8222-222222222201",
                name: isServerB ? "Демо" : "Локальные",
                slug: isServerB ? "demo" : "local",
                appsCount: 1,
              ).toJson(),
            ]);
          }
          final app = isServerB ? serverBApp : serverAApp;
          return _json({
            "items": [app.toJson()],
            "total": 1,
            "limit": 20,
            "offset": 0,
            "end": true,
          });
        }),
      );
      addTearDown(bootstrap.dispose);

      await tester.pumpWidget(VendingApp(bootstrap: bootstrap));
      await tester.pumpAndSettle();

      expect(find.text("LocalApp"), findsWidgets);
      expect(find.text("Локальные"), findsWidgets);

      // Open Settings, enter new URL, and toggle the switch directly.
      await tester.tap(find.byType(MoreVertIcon));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Настройки"));
      await tester.pumpAndSettle();

      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0.0, -400.0),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextField),
        "https://demo.itmo.market",
      );
      await tester.tap(find.text("Свой адрес сервера"));
      await tester.pumpAndSettle();

      expect(settingsRepo.currentSettings.useCustomServerUrl, isTrue);
      expect(
        settingsRepo.currentSettings.customServerUrl,
        "https://demo.itmo.market",
      );
      expect(
        bootstrap.apiClient.baseUri,
        Uri.parse("https://demo.itmo.market/"),
      );

      // Navigate back -> AppsPage already reloaded apps and categories from server B.
      await tester.tap(find.byTooltip("Назад"));
      await tester.pumpAndSettle();
      expect(find.text("ShowcaseApp"), findsWidgets);
      expect(find.text("Демо"), findsWidgets);
      expect(find.text("LocalApp"), findsNothing);
    },
  );

  testWidgets(
    "SettingsPage renders theme mode buttons without overflow on narrow 360dp phones",
    (tester) async {
      tester.view
        ..physicalSize = const Size(360.0, 800.0)
        ..devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final settingsRepo = InMemorySettingsRepository(
        initialSettings: const AppSettings(isFirstRun: false),
      );
      final bootstrap = VendingBootstrap(
        baseUri: Uri.parse("http://45.88.177.236:8000"),
        settingsRepository: settingsRepo,
        httpClient: MockClient((request) async {
          if (request.url.path == "/api/v1/categories/") {
            return _json(const <Object>[]);
          }
          return _json({
            "items": const <Object>[],
            "total": 0,
            "limit": 20,
            "offset": 0,
            "end": true,
          });
        }),
      );
      addTearDown(bootstrap.dispose);

      await tester.pumpWidget(VendingApp(bootstrap: bootstrap));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(MoreVertIcon));
      await tester.pumpAndSettle();
      expect(find.text("Перезапустить анимацию заголовка"), findsNothing);
      await tester.tap(find.text("Настройки"));
      await tester.pumpAndSettle();

      expect(find.text("Системная"), findsOneWidget);
      expect(find.text("Светлая"), findsOneWidget);
      expect(find.text("Тёмная"), findsOneWidget);
      expect(tester.takeException(), isNull);

      final systemBtn = find.widgetWithText(FilledButton, "Системная");
      final lightBtn = find.widgetWithText(FilledButton, "Светлая");
      final darkBtn = find.widgetWithText(FilledButton, "Тёмная");
      final singleLineHeight = tester.getSize(systemBtn).height;
      expect(tester.getSize(lightBtn).height, singleLineHeight);
      expect(tester.getSize(darkBtn).height, singleLineHeight);

      // Force text wrapping via accessibility text scaling and confirm all
      // three segmented buttons grow together to the exact same height.
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final wrappedSystemHeight = tester.getSize(systemBtn).height;
      expect(wrappedSystemHeight, greaterThan(singleLineHeight));
      expect(tester.getSize(lightBtn).height, wrappedSystemHeight);
      expect(tester.getSize(darkBtn).height, wrappedSystemHeight);

      for (final label in ["Системная", "Светлая", "Тёмная"]) {
        final text = tester.widget<Text>(find.text(label));
        expect(text.maxLines, 2);
        expect(text.overflow, TextOverflow.ellipsis);
      }
    },
  );
}
