import 'dart:async';

import 'package:app/data/models/app_settings.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Opaque repository owning all persisted application settings, debug server
/// URL overrides, and the first-run onboarding flag.
///
/// Centralizing preference keys behind a single repository guarantees zero key
/// collisions in the underlying `SharedPreferences` store across features.
abstract interface class SettingsRepository {
  /// Latest cached snapshot of application settings.
  AppSettings get currentSettings;

  /// Broadcast stream emitting whenever any setting changes.
  Stream<AppSettings> watchSettings();

  /// Loads persisted settings into memory. Should be awaited before `runApp()`
  /// so theme mode, dynamic color, server URL, and first-run routing are ready
  /// on the first frame.
  Future<void> initialize();

  /// Persists the preferred [AppThemeMode].
  Future<void> setThemeMode(AppThemeMode themeMode);

  /// Persists whether Material You dynamic wallpaper colors should be used.
  Future<void> setUseDynamicColor(bool useDynamicColor);

  /// Persists whether the custom debug server URL override is active.
  Future<void> setUseCustomServerUrl(bool useCustomServerUrl);

  /// Persists the custom debug server URL string (`null` or empty clears it).
  Future<void> setCustomServerUrl(String? customServerUrl);

  /// Disables the custom server URL override and clears the stored custom URL.
  Future<void> resetServerUrl();

  /// Persists whether this is the user's first run (controls onboarding).
  Future<void> setFirstRun(bool isFirstRun);

  /// Releases streams and listeners held by this repository.
  Future<void> dispose();
}

/// Production [SettingsRepository] backed by `shared_preferences`
/// (`SharedPreferencesWithCache`) with an explicit key `allowList`.
///
/// Falls back gracefully to in-memory storage if native platform channels are
/// unavailable (for example in host unit/widget tests).
class SharedPreferencesSettingsRepository implements SettingsRepository {
  new({
    this._preferencesFactory,
    AppSettings initialSettings = const AppSettings(),
  }) : _settings = initialSettings;

  /// Namespaced `SharedPreferences` keys strictly owned by this repository.
  static const String themeModeKey = "vending.settings.theme_mode";
  static const String useDynamicColorKey = "vending.settings.use_dynamic_color";
  static const String useCustomServerUrlKey =
      "vending.settings.use_custom_server_url";
  static const String customServerUrlKey = "vending.settings.custom_server_url";
  static const String isFirstRunKey = "vending.settings.is_first_run";

  /// Strict allowlist passed to [SharedPreferencesWithCacheOptions] so this
  /// repository can never read, overwrite, or clear keys belonging to other
  /// plugins (such as `background_downloader`).
  static const Set<String> allowedKeys = {
    themeModeKey,
    useDynamicColorKey,
    useCustomServerUrlKey,
    customServerUrlKey,
    isFirstRunKey,
  };

  final Future<SharedPreferencesWithCache> Function()? _preferencesFactory;
  final StreamController<AppSettings> _controller =
      StreamController<AppSettings>.broadcast();

  SharedPreferencesWithCache? _prefs;
  Future<void>? _initializeFuture;
  AppSettings _settings;
  bool _disposed = false;

  @override
  AppSettings get currentSettings => _settings;

  @override
  Stream<AppSettings> watchSettings() => _controller.stream;

  @override
  Future<void> initialize() {
    if (_disposed) return Future.value();
    return _initializeFuture ??= _doInitialize();
  }

  Future<void> _doInitialize() async {
    try {
      final prefs = await (_preferencesFactory?.call() ??
          SharedPreferencesWithCache.create(
            cacheOptions: const SharedPreferencesWithCacheOptions(
              allowList: allowedKeys,
            ),
          ));
      if (_disposed) return;
      _prefs = prefs;
      final loaded = _readFromPrefs(prefs);
      _updateState(loaded);
    } on MissingPluginException {
      // Host tests or unsupported platforms without native channels.
    } on UnimplementedError {
      // Unsupported platform implementation.
    } on StateError {
      // `SharedPreferencesAsyncPlatform.instance` not registered in host tests.
    }
  }

  @override
  Future<void> setThemeMode(AppThemeMode themeMode) async {
    if (_disposed) return;
    await initialize();
    if (_disposed) return;
    await _prefs?.setString(themeModeKey, themeMode.storageValue);
    _updateState(_settings.copyWith(themeMode: themeMode));
  }

  @override
  Future<void> setUseDynamicColor(bool useDynamicColor) async {
    if (_disposed) return;
    await initialize();
    if (_disposed) return;
    await _prefs?.setBool(useDynamicColorKey, useDynamicColor);
    _updateState(_settings.copyWith(useDynamicColor: useDynamicColor));
  }

  @override
  Future<void> setUseCustomServerUrl(bool useCustomServerUrl) async {
    if (_disposed) return;
    await initialize();
    if (_disposed) return;
    await _prefs?.setBool(useCustomServerUrlKey, useCustomServerUrl);
    _updateState(_settings.copyWith(useCustomServerUrl: useCustomServerUrl));
  }

  @override
  Future<void> setCustomServerUrl(String? customServerUrl) async {
    if (_disposed) return;
    await initialize();
    if (_disposed) return;
    final trimmed = customServerUrl?.trim();
    final normalized = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    if (normalized == null) {
      await _prefs?.remove(customServerUrlKey);
    } else {
      await _prefs?.setString(customServerUrlKey, normalized);
    }
    _updateState(_settings.copyWith(customServerUrl: normalized));
  }

  @override
  Future<void> resetServerUrl() async {
    if (_disposed) return;
    await initialize();
    if (_disposed) return;
    await _prefs?.setBool(useCustomServerUrlKey, false);
    await _prefs?.remove(customServerUrlKey);
    _updateState(
      _settings.copyWith(useCustomServerUrl: false, customServerUrl: null),
    );
  }

  @override
  Future<void> setFirstRun(bool isFirstRun) async {
    if (_disposed) return;
    await initialize();
    if (_disposed) return;
    await _prefs?.setBool(isFirstRunKey, isFirstRun);
    _updateState(_settings.copyWith(isFirstRun: isFirstRun));
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _controller.close();
  }

  static AppSettings _readFromPrefs(SharedPreferencesWithCache prefs) {
    final rawCustomUrl = prefs.getString(customServerUrlKey)?.trim();
    return AppSettings(
      themeMode: .fromStorageValue(prefs.getString(themeModeKey)),
      useDynamicColor: prefs.getBool(useDynamicColorKey) ?? true,
      useCustomServerUrl: prefs.getBool(useCustomServerUrlKey) ?? false,
      customServerUrl: rawCustomUrl == null || rawCustomUrl.isEmpty
          ? null
          : rawCustomUrl,
      isFirstRun: prefs.getBool(isFirstRunKey) ?? true,
    );
  }

  void _updateState(AppSettings next) {
    if (_disposed || next == _settings) return;
    _settings = next;
    _controller.add(next);
  }
}

/// Deterministic in-memory [SettingsRepository] for unit and widget tests.
class InMemorySettingsRepository implements SettingsRepository {
  new({AppSettings initialSettings = const AppSettings()})
    : _settings = initialSettings;

  final StreamController<AppSettings> _controller =
      StreamController<AppSettings>.broadcast();
  AppSettings _settings;
  bool _disposed = false;

  @override
  AppSettings get currentSettings => _settings;

  @override
  Stream<AppSettings> watchSettings() => _controller.stream;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> setThemeMode(AppThemeMode themeMode) async =>
      _updateState(_settings.copyWith(themeMode: themeMode));

  @override
  Future<void> setUseDynamicColor(bool useDynamicColor) async =>
      _updateState(_settings.copyWith(useDynamicColor: useDynamicColor));

  @override
  Future<void> setUseCustomServerUrl(bool useCustomServerUrl) async =>
      _updateState(_settings.copyWith(useCustomServerUrl: useCustomServerUrl));

  @override
  Future<void> setCustomServerUrl(String? customServerUrl) async {
    final trimmed = customServerUrl?.trim();
    _updateState(
      _settings.copyWith(
        customServerUrl: (trimmed == null || trimmed.isEmpty) ? null : trimmed,
      ),
    );
  }

  @override
  Future<void> resetServerUrl() async => _updateState(
    _settings.copyWith(useCustomServerUrl: false, customServerUrl: null),
  );

  @override
  Future<void> setFirstRun(bool isFirstRun) async =>
      _updateState(_settings.copyWith(isFirstRun: isFirstRun));

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _controller.close();
  }

  void _updateState(AppSettings next) {
    if (_disposed || next == _settings) return;
    _settings = next;
    _controller.add(next);
  }
}
