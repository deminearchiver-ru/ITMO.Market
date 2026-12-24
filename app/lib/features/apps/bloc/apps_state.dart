part of 'apps_bloc.dart';

/// Loading lifecycle for [AppsBloc].
enum AppsStatus { initial, loading, refreshing, success, failure }

/// State managed by [AppsBloc].
@freezed
abstract class AppsState with _$AppsState {
  const new _();

  const factory({
    @Default(AppsStatus.initial) AppsStatus status,
    String? categorySlug,
    @Default(<AppInfo>[]) List<AppInfo> apps,
    @Default(<AppCategory>[]) List<AppCategory> categories,
    @Default(0) int totalCount,
    @Default(0) int nextOffset,
    @Default(true) bool hasMore,
    @Default(false) bool isLoadingMore,
    VendingException? error,
    VendingException? paginationError,
    @Default(<String, List<Uri>>{}) Map<String, List<Uri>> screenshotsByAppId,
    @Default(<String>{}) Set<String> loadingScreenshotAppIds,
  }) = _AppsState;

  /// Whether the initial page load is in progress.
  bool get isLoading => status == .loading;

  /// Whether a pull-to-refresh reload is in progress.
  bool get isRefreshing => status == .refreshing;

  /// Whether the feed loaded cleanly with zero applications.
  bool get isEmpty => status == .success && apps.isEmpty;

  /// Looks up a loaded category by its UUID [id], or returns `null`.
  AppCategory? categoryById(String id) {
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  /// Looks up a loaded category by its URL [slug], or returns `null`.
  AppCategory? categoryBySlug(String slug) {
    for (final category in categories) {
      if (category.slug == slug) return category;
    }
    return null;
  }

  /// Cached screenshot URLs for [appId], or `null` if not yet loaded.
  List<Uri>? screenshotsFor(String appId) => screenshotsByAppId[appId];

  /// Whether screenshot URLs for [appId] are currently being fetched.
  bool isLoadingScreenshots(String appId) =>
      loadingScreenshotAppIds.contains(appId);
}
