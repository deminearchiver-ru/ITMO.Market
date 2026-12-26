import 'package:app/data/api/vending_api_client.dart';
import 'package:app/data/models/models.dart';

/// Repository for querying the application catalog, semantic/full-text search,
/// details, icons, and screenshots.
///
/// Provide this repository via `RepositoryProvider<AppRepository>` for BLoCs
/// powering the home feed, category listings, search, and app details screens.
class const AppRepository({required final VendingApiClient _apiClient}) {
  /// Fetches a paginated slice of applications, optionally filtered by
  /// [categorySlug] (matching `Category.slug` on the server) and/or
  /// [searchQuery] (using semantic vector search when [useVectorSearch] is
  /// `true`, or FTS5 full-text search when `false`).
  Future<PaginatedList<AppInfo>> getApps({
    int limit = 20,
    int offset = 0,
    String? categorySlug,
    String? searchQuery,
    bool useVectorSearch = true,
  }) => _apiClient.getApps(
    limit: limit,
    offset: offset,
    categorySlug: categorySlug,
    searchQuery: searchQuery,
    useVectorSearch: useVectorSearch,
  );

  /// Fetches a single application by its UUID [id].
  Future<AppInfo> getAppById(String id) => _apiClient.getAppById(id);

  /// Returns the absolute URL of the application's PNG icon.
  Uri getIconUri(String appId) => _apiClient.getIconUri(appId);

  /// Checks whether the application has an uploaded icon via `HEAD`.
  Future<bool> hasIcon(String appId) => _apiClient.hasIcon(appId);

  /// Fetches the ordered list of absolute screenshot URLs for [appId].
  Future<List<Uri>> getScreenshotUris(String appId) =>
      _apiClient.getScreenshotUris(appId);

  /// Returns the absolute URL for a specific screenshot index.
  Uri getScreenshotUri(String appId, int screenshotId) =>
      _apiClient.getScreenshotUri(appId, screenshotId);

  /// Checks server health via `GET /api/v1/health`.
  Future<HealthStatus> checkHealth() => _apiClient.getHealth();
}
