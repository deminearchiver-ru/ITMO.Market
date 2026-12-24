import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_settings.freezed.dart';

/// Persisted theme brightness preference for the application.
enum AppThemeMode {
  system("system"),
  light("light"),
  dark("dark");

  new(this.storageValue);

  /// Stable string value stored in `SharedPreferences`.
  final String storageValue;

  /// Parses [storageValue], falling back to [AppThemeMode.system] for unknown
  /// or `null` values.
  static AppThemeMode fromStorageValue(String? raw) => switch (raw) {
    "light" => .light,
    "dark" => .dark,
    "system" || _ => .system,
  };
}

/// Immutable snapshot of all persisted user preferences, debug server overrides,
/// and application lifecycle flags managed by `SettingsRepository`.
@freezed
abstract class AppSettings with _$AppSettings {
  const new _();

  const factory({
    @Default(AppThemeMode.system) AppThemeMode themeMode,
    @Default(true) bool useDynamicColor,
    @Default(false) bool useCustomServerUrl,
    String? customServerUrl,
    @Default(true) bool isFirstRun,
  }) = _AppSettings;

  /// Parses and validates an HTTP/HTTPS server URL string, returning `null` if
  /// blank or malformed.
  static Uri? tryParseServerUri(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != "http" && uri.scheme != "https") ||
        uri.host.isEmpty) {
      return null;
    }
    return uri;
  }

  /// Valid custom server [Uri] when [useCustomServerUrl] is enabled, or `null`
  /// when the default backend URL should be used.
  Uri? get activeCustomServerUri =>
      useCustomServerUrl ? tryParseServerUri(customServerUrl) : null;

  /// Resolves the effective backend server [Uri], applying the debug override
  /// when enabled and valid, otherwise falling back to [defaultUri].
  Uri resolveEffectiveServerUri(Uri defaultUri) =>
      activeCustomServerUri ?? defaultUri;
}
