import 'dart:async';
import 'dart:convert';

import 'package:app/data/models/models.dart';
import 'package:http/http.dart' as http;
import 'package:json_annotation/json_annotation.dart';

import 'vending_exception.dart';

/// Low-level HTTP data provider for the ITMO.Market FastAPI `/api/v1` backend.
///
/// Handles URI construction, UTF-8 JSON decoding, FastAPI error mapping,
/// relative asset URL resolution, and streaming APK downloads. Consumers in the
/// BLoC layer should interact with domain repositories rather than calling this
/// client directly.
class VendingApiClient {
  new({
    required Uri baseUri,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
    Map<String, String> defaultHeaders = const {},
  }) : _baseUri = _normalizeBaseUri(baseUri),
       _httpClient = httpClient ?? http.Client(),
       _ownsHttpClient = httpClient == null,
       _defaultHeaders = Map.unmodifiable(defaultHeaders);

  Uri _baseUri;
  final http.Client _httpClient;
  final bool _ownsHttpClient;
  final Map<String, String> _defaultHeaders;

  /// Request timeout applied to API calls and initial stream connection.
  final Duration timeout;

  /// Normalized base [Uri] (always ending with a trailing slash).
  Uri get baseUri => _baseUri;

  /// Updates the active backend base [Uri] at runtime (for example when a
  /// debug server URL override is toggled in settings).
  void setBaseUri(Uri baseUri) {
    _baseUri = _normalizeBaseUri(baseUri);
  }

  /// Resolves a relative server path or absolute URL against [baseUri].
  ///
  /// Handles both relative paths without a leading slash (such as
  /// `"api/v1/apps/<id>/screenshots/0"` returned by the screenshots endpoint),
  /// paths with a leading slash, and full `http`/`https` URLs.
  Uri resolveUri(String path, [Map<String, String>? queryParameters]) {
    final trimmed = path.trim();
    final parsed = Uri.parse(trimmed);
    final resolved = parsed.hasScheme
        ? parsed
        : _baseUri.resolve(
            trimmed.startsWith("/") ? trimmed.substring(1) : trimmed,
          );
    if (queryParameters == null || queryParameters.isEmpty) {
      return resolved;
    }
    return resolved.replace(
      queryParameters: {...resolved.queryParameters, ...queryParameters},
    );
  }

  /// `GET /api/v1/health`
  Future<HealthStatus> getHealth() async {
    final payload = await _getJsonObject("api/v1/health");
    return _decodeModel<HealthStatus>(
      payload,
      HealthStatus.fromJson,
      "HealthStatus",
    );
  }

  /// `GET /api/v1/categories/`
  Future<List<AppCategory>> getCategories() async {
    final payload = await _getJsonList("api/v1/categories/");
    return List.unmodifiableOf([
      for (final item in payload)
        _decodeModel(
          _requireJsonObject(item, "AppCategory"),
          AppCategory.fromJson,
          "AppCategory",
        ),
    ]);
  }

  /// `GET /api/v1/apps/`
  Future<PaginatedList<AppInfo>> getApps({
    int limit = 20,
    int offset = 0,
    String? categorySlug,
    String? searchQuery,
    bool useVectorSearch = true,
  }) async {
    _validatePagination(limit: limit, offset: offset);
    final query = <String, String>{"limit": "$limit", "offset": "$offset"};
    final normalizedCategorySlug = categorySlug?.trim();
    if (normalizedCategorySlug != null && normalizedCategorySlug.isNotEmpty) {
      query["category"] = normalizedCategorySlug;
    }
    final normalizedSearchQuery = searchQuery?.trim();
    if (normalizedSearchQuery != null && normalizedSearchQuery.isNotEmpty) {
      query["search"] = normalizedSearchQuery;
      query["vector"] = "$useVectorSearch";
    }
    final payload = await _getJsonObject("api/v1/apps/", query);
    return _decodeModel<PaginatedList<AppInfo>>(
      payload,
      (json) => PaginatedList.fromJson(
        json,
        (item) => AppInfo.fromJson(_requireJsonObject(item, "AppInfo")),
      ),
      "PaginatedList<AppInfo>",
    );
  }

  /// `GET /api/v1/apps/{app_id}`
  Future<AppInfo> getAppById(String appId) async {
    final encodedId = _encodePathId(appId, "appId");
    final payload = await _getJsonObject("api/v1/apps/$encodedId");
    return _decodeModel<AppInfo>(payload, AppInfo.fromJson, "AppInfo");
  }

  /// Builds the absolute icon URL for `GET /api/v1/apps/{app_id}/icon/`.
  Uri getIconUri(String appId) =>
      resolveUri("api/v1/apps/${_encodePathId(appId, "appId")}/icon/");

  /// `HEAD /api/v1/apps/{app_id}/icon/`
  ///
  /// Returns `true` when the app icon exists, or `false` on HTTP 404.
  Future<bool> hasIcon(String appId) async {
    final uri = getIconUri(appId);
    final response = await _execute(
      () => _httpClient.head(uri, headers: _headers()),
    );
    if (_isSuccess(response.statusCode)) return true;
    if (response.statusCode == 404) return false;
    throw _mapStatusException(
      statusCode: response.statusCode,
      bodyBytes: response.bodyBytes,
      reasonPhrase: response.reasonPhrase,
    );
  }

  /// `GET /api/v1/apps/{app_id}/screenshots/`
  ///
  /// Resolves every returned server path (for example
  /// `"api/v1/apps/{app_id}/screenshots/0"`) against [baseUri].
  Future<List<Uri>> getScreenshotUris(String appId) async {
    final encodedId = _encodePathId(appId, "appId");
    final payload = await _getJsonList("api/v1/apps/$encodedId/screenshots/");
    final uris = <Uri>[];
    for (final item in payload) {
      if (item is! String) {
        throw VendingDeserializationException(
          message: "Expected screenshot path string, got ${item.runtimeType}.",
        );
      }
      try {
        uris.add(resolveUri(item));
      } on FormatException catch (error, stackTrace) {
        throw VendingDeserializationException(
          message: "Invalid screenshot URI '$item': ${error.message}",
          cause: error,
          stackTrace: stackTrace,
        );
      }
    }
    return List.unmodifiableOf(uris);
  }

  /// Builds the absolute screenshot URL for
  /// `GET /api/v1/apps/{app_id}/screenshots/{screenshot_id}`.
  Uri getScreenshotUri(String appId, int screenshotId) {
    RangeError.checkNotNegative(screenshotId, "screenshotId");
    return resolveUri(
      "api/v1/apps/${_encodePathId(appId, "appId")}/screenshots/$screenshotId",
    );
  }

  /// `GET /api/v1/builds/{build_id}`
  Future<AppBuild> getBuildById(String buildId) async {
    final encodedId = _encodePathId(buildId, "buildId");
    final payload = await _getJsonObject("api/v1/builds/$encodedId");
    return _decodeModel<AppBuild>(payload, AppBuild.fromJson, "AppBuild");
  }

  /// `GET /api/v1/builds/apps/{app_id}`
  Future<PaginatedList<AppBuild>> getBuildsForApp(
    String appId, {
    String? architecture,
    bool onlyLatest = false,
    int limit = 20,
    int offset = 0,
  }) async {
    _validatePagination(limit: limit, offset: offset);
    final encodedId = _encodePathId(appId, "appId");
    final query = <String, String>{"limit": "$limit", "offset": "$offset"};
    final normalizedArchitecture = architecture?.trim();
    if (normalizedArchitecture != null && normalizedArchitecture.isNotEmpty) {
      query["architecture"] = normalizedArchitecture;
    }
    if (onlyLatest) {
      query["only_latest"] = "true";
    }
    final payload = await _getJsonObject(
      "api/v1/builds/apps/$encodedId",
      query,
    );
    return _decodeModel<PaginatedList<AppBuild>>(
      payload,
      (json) => PaginatedList.fromJson(
        json,
        (item) => AppBuild.fromJson(_requireJsonObject(item, "AppBuild")),
      ),
      "PaginatedList<AppBuild>",
    );
  }

  /// Builds the absolute download URL for
  /// `GET /api/v1/builds/{build_id}/download`.
  Uri getBuildDownloadUri(String buildId) =>
      resolveUri("api/v1/builds/${_encodePathId(buildId, "buildId")}/download");

  /// `GET /api/v1/builds/{build_id}/download`
  ///
  /// Opens a streaming APK download so callers can write chunks directly to
  /// disk and report progress without buffering the entire APK in memory.
  Future<BuildDownload> downloadBuild(String buildId) async {
    final uri = getBuildDownloadUri(buildId);
    final request = http.Request("GET", uri)..headers.addAll(_defaultHeaders);
    final response = await _execute(() => _httpClient.send(request));
    if (!_isSuccess(response.statusCode)) {
      final bodyBytes = await _execute(response.stream.toBytes);
      throw _mapStatusException(
        statusCode: response.statusCode,
        bodyBytes: bodyBytes,
        reasonPhrase: response.reasonPhrase,
      );
    }
    return BuildDownload(
      bytes: response.stream,
      contentLength: response.contentLength,
      contentType: response.headers["content-type"],
      fileName: _parseContentDispositionFileName(
        response.headers["content-disposition"],
      ),
    );
  }

  /// Closes the underlying [http.Client] if this client created it.
  void close() {
    if (_ownsHttpClient) {
      _httpClient.close();
    }
  }

  Future<Map<String, Object?>> _getJsonObject(
    String path, [
    Map<String, String>? queryParameters,
  ]) async {
    final decoded = await _getJson(path, queryParameters);
    return _requireJsonObject(decoded, path);
  }

  Future<List<Object?>> _getJsonList(
    String path, [
    Map<String, String>? queryParameters,
  ]) async {
    final decoded = await _getJson(path, queryParameters);
    if (decoded is List<Object?>) return decoded;
    throw VendingDeserializationException(
      message: "Expected JSON array from '$path', got ${decoded.runtimeType}.",
    );
  }

  Future<Object?> _getJson(
    String path, [
    Map<String, String>? queryParameters,
  ]) async {
    final uri = resolveUri(path, queryParameters);
    final response = await _execute(
      () => _httpClient.get(uri, headers: _headers(acceptJson: true)),
    );
    if (!_isSuccess(response.statusCode)) {
      throw _mapStatusException(
        statusCode: response.statusCode,
        bodyBytes: response.bodyBytes,
        reasonPhrase: response.reasonPhrase,
      );
    }
    try {
      // Decode response bytes explicitly as UTF-8 because FastAPI JSON responses
      // omit `; charset=utf-8` and `http.Response.body` falls back to Latin-1.
      final text = utf8.decode(response.bodyBytes);
      return jsonDecode(text);
    } on FormatException catch (error, stackTrace) {
      throw VendingDeserializationException(
        message: "Invalid JSON response from '$path': ${error.message}",
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<T> _execute<T extends Object?>(Future<T> Function() action) async {
    try {
      return await action().timeout(timeout);
    } on VendingException {
      rethrow;
    } on TimeoutException catch (error, stackTrace) {
      throw VendingTimeoutException(
        message:
            "Превышено время ожидания ответа сервера (${timeout.inSeconds} с).",
        cause: error,
        stackTrace: stackTrace,
      );
    } on http.ClientException catch (error, stackTrace) {
      throw VendingNetworkException(
        message: error.message,
        cause: error,
        stackTrace: stackTrace,
      );
    } on Exception catch (error, stackTrace) {
      throw VendingNetworkException(
        message: "Ошибка сетевого запроса: $error",
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  Map<String, String> _headers({bool acceptJson = false}) => {
    if (acceptJson) "accept": "application/json",
    ..._defaultHeaders,
  };

  static bool _isSuccess(int statusCode) =>
      statusCode >= 200 && statusCode < 300;

  static void _validatePagination({required int limit, required int offset}) {
    RangeError.checkValueInInterval(limit, 1, 100, "limit");
    RangeError.checkNotNegative(offset, "offset");
  }

  static String _encodePathId(String value, String name) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(value, name, "Must not be empty.");
    }
    return Uri.encodeComponent(trimmed);
  }

  static Uri _normalizeBaseUri(Uri baseUri) {
    if (!baseUri.hasScheme ||
        (baseUri.scheme != "http" && baseUri.scheme != "https") ||
        baseUri.host.isEmpty) {
      throw ArgumentError.value(
        baseUri,
        "baseUri",
        "Must be an absolute http or https URI with a non-empty host.",
      );
    }
    final normalizedPath = baseUri.path.endsWith("/")
        ? baseUri.path
        : "${baseUri.path}/";
    return Uri(
      scheme: baseUri.scheme,
      userInfo: baseUri.userInfo,
      host: baseUri.host,
      port: baseUri.hasPort ? baseUri.port : null,
      path: normalizedPath,
    );
  }

  static Map<String, Object?> _requireJsonObject(
    Object? value,
    String targetName,
  ) {
    if (value is Map<Object?, Object?>) {
      final result = <String, Object?>{};
      for (final MapEntry(:key, :value) in value.entries) {
        if (key is! String) {
          throw VendingDeserializationException(
            message:
                "Expected string keys in $targetName JSON object, got ${key.runtimeType}.",
          );
        }
        result[key] = value;
      }
      return result;
    }
    throw VendingDeserializationException(
      message:
          "Expected JSON object for $targetName, got ${value.runtimeType}.",
    );
  }

  static T _decodeModel<T extends Object>(
    Map<String, Object?> json,
    T Function(Map<String, Object?>) decoder,
    String modelName,
  ) {
    try {
      return decoder(json);
    } on VendingException {
      rethrow;
    } on CheckedFromJsonException catch (error, stackTrace) {
      throw VendingDeserializationException(
        message: "Failed to decode $modelName: ${error.message ?? error}",
        cause: error,
        stackTrace: stackTrace,
      );
    } on FormatException catch (error, stackTrace) {
      throw VendingDeserializationException(
        message: "Failed to decode $modelName: ${error.message}",
        cause: error,
        stackTrace: stackTrace,
      );
    } on TypeError catch (error, stackTrace) {
      throw VendingDeserializationException(
        message: "Failed to decode $modelName: $error",
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  static VendingStatusException _mapStatusException({
    required int statusCode,
    required List<int> bodyBytes,
    String? reasonPhrase,
  }) {
    final parsed = _parseErrorBody(bodyBytes);
    final fallbackMessage = reasonPhrase != null && reasonPhrase.isNotEmpty
        ? "HTTP $statusCode $reasonPhrase"
        : "HTTP $statusCode";
    final message = parsed.message ?? fallbackMessage;

    return switch (statusCode) {
      400 || 422 => VendingValidationException(
        statusCode: statusCode,
        message: message,
        errors: parsed.validationErrors,
      ),
      401 || 403 => VendingUnauthorizedException(
        statusCode: statusCode,
        message: message,
      ),
      404 => VendingNotFoundException(message: message),
      409 => VendingConflictException(message: message),
      >= 500 && < 600 => VendingServerException(
        statusCode: statusCode,
        message: message,
      ),
      _ => VendingHttpException(statusCode: statusCode, message: message),
    };
  }

  static ({String? message, List<ApiValidationError> validationErrors})
  _parseErrorBody(List<int> bodyBytes) {
    if (bodyBytes.isEmpty) {
      return (message: null, validationErrors: const []);
    }
    try {
      final decoded = jsonDecode(utf8.decode(bodyBytes, allowMalformed: true));
      if (decoded is! Map<Object?, Object?>) {
        return (message: null, validationErrors: const []);
      }
      final detail = decoded["detail"];
      if (detail is String && detail.isNotEmpty) {
        return (message: detail, validationErrors: const []);
      }
      if (detail is List<Object?>) {
        final errors = <ApiValidationError>[];
        for (final entry in detail) {
          if (entry is Map<Object?, Object?>) {
            try {
              errors.add(
                ApiValidationError.fromJson(
                  _requireJsonObject(entry, "ApiValidationError"),
                ),
              );
            } on Object {
              // Ignore malformed individual validation items.
            }
          }
        }
        final summary = errors.isEmpty
            ? null
            : errors
                  .map((error) => "${error.locationPath}: ${error.message}")
                  .join("; ");
        return (
          message: summary,
          validationErrors: List.unmodifiableOf(errors),
        );
      }
    } on FormatException {
      // Non-JSON error body (for example an HTML proxy error page).
    }
    return (message: null, validationErrors: const []);
  }

  static String? _parseContentDispositionFileName(String? header) {
    if (header == null || header.isEmpty) return null;
    final utf8Match = RegExp(
      r"filename\*=utf-8''([^;]+)",
      caseSensitive: false,
    ).firstMatch(header);
    if (utf8Match != null) {
      try {
        return Uri.decodeComponent(utf8Match.group(1)!.trim());
      } on ArgumentError {
        return utf8Match.group(1)!.trim();
      }
    }
    final quotedMatch = RegExp(
      r'filename="([^"]+)"',
      caseSensitive: false,
    ).firstMatch(header);
    if (quotedMatch != null) return quotedMatch.group(1);

    final unquotedMatch = RegExp(
      r'filename=([^;\s]+)',
      caseSensitive: false,
    ).firstMatch(header);
    return unquotedMatch?.group(1);
  }
}
