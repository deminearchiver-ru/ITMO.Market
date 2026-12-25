import 'dart:async';
import 'dart:convert';

import 'package:app/bootstrap.dart';
import 'package:app/data/data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSharedPreferencesWithCache implements SharedPreferencesWithCache {
  new(this.backingStore, {required this.allowList});

  final Map<String, Object?> backingStore;
  final Set<String> allowList;

  void _checkKey(String key) {
    if (!allowList.contains(key)) {
      throw ArgumentError("$key is not included in the allowList");
    }
  }

  @override
  bool containsKey(String key) {
    _checkKey(key);
    return backingStore.containsKey(key);
  }

  @override
  Set<String> get keys =>
      backingStore.keys.where(allowList.contains).toSet();

  @override
  Object? get(String key) {
    _checkKey(key);
    return backingStore[key];
  }

  @override
  bool? getBool(String key) => get(key) as bool?;

  @override
  int? getInt(String key) => get(key) as int?;

  @override
  double? getDouble(String key) => get(key) as double?;

  @override
  String? getString(String key) => get(key) as String?;

  @override
  List<String>? getStringList(String key) =>
      (get(key) as List<Object?>?)?.cast<String>().toList();

  @override
  Future<void> setBool(String key, bool value) async {
    _checkKey(key);
    backingStore[key] = value;
  }

  @override
  Future<void> setInt(String key, int value) async {
    _checkKey(key);
    backingStore[key] = value;
  }

  @override
  Future<void> setDouble(String key, double value) async {
    _checkKey(key);
    backingStore[key] = value;
  }

  @override
  Future<void> setString(String key, String value) async {
    _checkKey(key);
    backingStore[key] = value;
  }

  @override
  Future<void> setStringList(String key, List<String> value) async {
    _checkKey(key);
    backingStore[key] = List<String>.of(value);
  }

  @override
  Future<void> remove(String key) async {
    _checkKey(key);
    backingStore.remove(key);
  }

  @override
  Future<void> clear() async {
    backingStore.removeWhere((key, _) => allowList.contains(key));
  }

  @override
  Future<void> reloadCache() async {}
}

void main() {
  group("AppSettings", () {
    test("has expected defaults and parses storage theme modes safely", () {
      const defaults = AppSettings();
      expect(defaults.themeMode, AppThemeMode.system);
      expect(defaults.useDynamicColor, isTrue);
      expect(defaults.useCustomServerUrl, isFalse);
      expect(defaults.customServerUrl, isNull);
      expect(defaults.isFirstRun, isTrue);

      expect(AppThemeMode.fromStorageValue("light"), AppThemeMode.light);
      expect(AppThemeMode.fromStorageValue("dark"), AppThemeMode.dark);
      expect(AppThemeMode.fromStorageValue("system"), AppThemeMode.system);
      expect(AppThemeMode.fromStorageValue("unknown"), AppThemeMode.system);
      expect(AppThemeMode.fromStorageValue(null), AppThemeMode.system);
    });

    test("validates and resolves custom debug server URLs safely", () {
      final defaultUri = Uri.parse("http://10.0.2.2:8000");

      expect(AppSettings.tryParseServerUri(null), isNull);
      expect(AppSettings.tryParseServerUri("   "), isNull);
      expect(AppSettings.tryParseServerUri("ftp://example.com"), isNull);
      expect(AppSettings.tryParseServerUri("not-a-url"), isNull);
      expect(AppSettings.tryParseServerUri("http://"), isNull);
      expect(
        AppSettings.tryParseServerUri("  https://market.itmo.ru:8443  "),
        Uri.parse("https://market.itmo.ru:8443"),
      );

      const disabled = AppSettings(
        useCustomServerUrl: false,
        customServerUrl: "https://staging.itmo.market",
      );
      expect(disabled.activeCustomServerUri, isNull);
      expect(disabled.resolveEffectiveServerUri(defaultUri), defaultUri);

      const enabledInvalid = AppSettings(
        useCustomServerUrl: true,
        customServerUrl: "invalid-url",
      );
      expect(enabledInvalid.activeCustomServerUri, isNull);
      expect(enabledInvalid.resolveEffectiveServerUri(defaultUri), defaultUri);

      const enabledValid = AppSettings(
        useCustomServerUrl: true,
        customServerUrl: "https://staging.itmo.market",
      );
      expect(
        enabledValid.activeCustomServerUri,
        Uri.parse("https://staging.itmo.market"),
      );
      expect(
        enabledValid.resolveEffectiveServerUri(defaultUri),
        Uri.parse("https://staging.itmo.market"),
      );
    });
  });

  group("SharedPreferencesSettingsRepository", () {
    test(
      "persists settings across cold restarts and preserves unrelated keys",
      () async {
        final store = <String, Object?>{
          "other_plugin.unrelated_key": "keep_me",
        };
        Future<SharedPreferencesWithCache> factory() async =>
            _FakeSharedPreferencesWithCache(
              store,
              allowList: SharedPreferencesSettingsRepository.allowedKeys,
            );

        final repo1 = SharedPreferencesSettingsRepository(
          preferencesFactory: factory,
        );
        addTearDown(repo1.dispose);

        final emitted = <AppSettings>[];
        final sub = repo1.watchSettings().listen(emitted.add);
        addTearDown(sub.cancel);

        await repo1.initialize();
        expect(repo1.currentSettings, const AppSettings());

        await repo1.setThemeMode(.dark);
        await repo1.setUseDynamicColor(false);
        await repo1.setCustomServerUrl("  http://192.168.1.50:8000  ");
        await repo1.setUseCustomServerUrl(true);
        await repo1.setFirstRun(false);
        await Future<void>.delayed(Duration.zero);

        expect(emitted, hasLength(5));
        expect(store["other_plugin.unrelated_key"], "keep_me");
        expect(
          store[SharedPreferencesSettingsRepository.themeModeKey],
          "dark",
        );
        expect(
          store[SharedPreferencesSettingsRepository.useDynamicColorKey],
          isFalse,
        );
        expect(
          store[SharedPreferencesSettingsRepository.useCustomServerUrlKey],
          isTrue,
        );
        expect(
          store[SharedPreferencesSettingsRepository.customServerUrlKey],
          "http://192.168.1.50:8000",
        );
        expect(
          store[SharedPreferencesSettingsRepository.isFirstRunKey],
          isFalse,
        );

        // Simulate cold restart with a fresh repository reading the same store.
        final repo2 = SharedPreferencesSettingsRepository(
          preferencesFactory: factory,
        );
        addTearDown(repo2.dispose);
        await repo2.initialize();

        expect(
          repo2.currentSettings,
          const AppSettings(
            themeMode: .dark,
            useDynamicColor: false,
            useCustomServerUrl: true,
            customServerUrl: "http://192.168.1.50:8000",
            isFirstRun: false,
          ),
        );

        await repo2.resetServerUrl();
        expect(repo2.currentSettings.useCustomServerUrl, isFalse);
        expect(repo2.currentSettings.customServerUrl, isNull);
        expect(
          store.containsKey(
            SharedPreferencesSettingsRepository.customServerUrlKey,
          ),
          isFalse,
        );
        expect(store["other_plugin.unrelated_key"], "keep_me");
      },
    );

    test(
      "falls back safely to in-memory state when native SharedPreferences platform is unavailable",
      () async {
        final repo = SharedPreferencesSettingsRepository(
          preferencesFactory: () => Future.error(StateError("No platform")),
        );
        addTearDown(repo.dispose);

        await repo.initialize();
        await repo.setThemeMode(.light);
        await repo.setUseDynamicColor(false);
        await repo.setFirstRun(false);

        expect(
          repo.currentSettings,
          const AppSettings(
            themeMode: .light,
            useDynamicColor: false,
            isFirstRun: false,
          ),
        );
      },
    );
  });

  group("VendingBootstrap settings integration", () {
    test("defaults API base URI to http://45.88.177.236:8000", () {
      expect(
        resolveDefaultApiBaseUri(),
        Uri.parse("http://45.88.177.236:8000"),
      );
    });

    test(
      "applies persisted custom server URL on initialize and updates VendingApiClient live",
      () async {
        final store = <String, Object?>{
          SharedPreferencesSettingsRepository.useCustomServerUrlKey: true,
          SharedPreferencesSettingsRepository.customServerUrlKey:
              "https://persisted.itmo.market",
        };
        final settingsRepo = SharedPreferencesSettingsRepository(
          preferencesFactory: () async => _FakeSharedPreferencesWithCache(
            store,
            allowList: SharedPreferencesSettingsRepository.allowedKeys,
          ),
        );
        final bootstrap = VendingBootstrap(
          baseUri: Uri.parse("http://10.0.2.2:8000"),
          settingsRepository: settingsRepo,
          httpClient: MockClient((_) async => http.Response("{}", 200)),
        );
        addTearDown(bootstrap.dispose);

        await bootstrap.initialize();
        expect(
          bootstrap.apiClient.baseUri,
          Uri.parse("https://persisted.itmo.market/"),
        );

        await settingsRepo.setCustomServerUrl("http://192.168.0.10:9000");
        await Future<void>.delayed(Duration.zero);
        expect(
          bootstrap.apiClient.baseUri,
          Uri.parse("http://192.168.0.10:9000/"),
        );

        await settingsRepo.setUseCustomServerUrl(false);
        await Future<void>.delayed(Duration.zero);
        expect(
          bootstrap.apiClient.baseUri,
          Uri.parse("http://10.0.2.2:8000/"),
        );
      },
    );

    test(
      "invalidates cached and in-flight categories when switching server URL",
      () async {
        final serverACompleter = Completer<http.Response>();
        var serverBCalls = 0;

        final settingsRepo = InMemorySettingsRepository();
        final bootstrap = VendingBootstrap(
          baseUri: Uri.parse("http://10.0.2.2:8000"),
          settingsRepository: settingsRepo,
          httpClient: MockClient((request) async {
            if (request.url.host == "demo.itmo.market") {
              serverBCalls += 1;
              return http.Response.bytes(
                utf8.encode(
                  jsonEncode([
                    const AppCategory(
                      id: "22222222-2222-4222-8222-222222222202",
                      name: "Demo",
                      slug: "demo",
                      appsCount: 1,
                    ).toJson(),
                  ]),
                ),
                200,
                headers: const {"content-type": "application/json"},
              );
            }
            return await serverACompleter.future;
          }),
        );
        addTearDown(bootstrap.dispose);

        // Start category request on server A.
        final pendingServerA = bootstrap.categoryRepository.getCategories();

        // Switch to server B while server A is still in flight.
        await settingsRepo.setCustomServerUrl("https://demo.itmo.market");
        await settingsRepo.setUseCustomServerUrl(true);
        await Future<void>.delayed(Duration.zero);

        // Complete stale server A response after invalidation.
        serverACompleter.complete(
          http.Response.bytes(
            utf8.encode(
              jsonEncode([
                const AppCategory(
                  id: "22222222-2222-4222-8222-222222222201",
                  name: "Stale",
                  slug: "stale",
                  appsCount: 1,
                ).toJson(),
              ]),
            ),
            200,
            headers: const {"content-type": "application/json"},
          ),
        );
        await pendingServerA;

        // Next fetch must hit server B rather than returning stale server A cache.
        final categories = await bootstrap.categoryRepository.getCategories();
        expect(serverBCalls, 1);
        expect(categories.single.slug, "demo");
      },
    );
  });
}
