import 'package:app/prototype/models/models.dart';
import 'package:app/prototype/repositories/vending_api_client.dart';

/// Repository for querying the application catalog, full-text search, details,
/// icons, and screenshots.
///
/// Provide this repository via `RepositoryProvider<AppRepository>` for BLoCs
/// powering the home feed, category listings, search, and app details screens.
class const AppRepository({required final VendingApiClient _apiClient}) {
  /// Fetches a paginated slice of applications, optionally filtered by
  /// [categorySlug] (matching `Category.slug` on the server) and/or full-text
  /// [searchQuery].
  Future<PaginatedList<AppInfo>> getApps({
    int limit = 20,
    int offset = 0,
    String? categorySlug,
    String? searchQuery,
  }) => _apiClient.getApps(
    limit: limit,
    offset: offset,
    categorySlug: categorySlug,
    searchQuery: searchQuery,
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
