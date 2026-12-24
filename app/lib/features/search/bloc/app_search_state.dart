part of 'app_search_bloc.dart';

/// Loading lifecycle for [AppSearchBloc].
enum AppSearchStatus { initial, loading, success, failure }

/// State managed by [AppSearchBloc].
@freezed
abstract class AppSearchState with _$AppSearchState {
  const new _();

  const factory({
    @Default(AppSearchStatus.initial) AppSearchStatus status,
    @Default("") String query,
    String? categorySlug,
    @Default(<AppInfo>[]) List<AppInfo> results,
    @Default(<AppCategory>[]) List<AppCategory> categories,
    @Default(0) int totalCount,
    @Default(0) int nextOffset,
    @Default(false) bool hasMore,
    @Default(false) bool isLoadingMore,
    VendingException? error,
    VendingException? paginationError,
    @Default(<String>[]) List<String> recentQueries,
  }) = _AppSearchState;

  /// Whether a non-blank query is currently active.
  bool get hasQuery => query.trim().isNotEmpty;

  /// Whether a fresh search request is in progress.
  bool get isLoading => status == .loading;

  /// Whether the search completed cleanly with zero matches.
  bool get isEmpty => status == .success && results.isEmpty;

  /// Looks up a loaded category by its UUID [id], or returns `null`.
  AppCategory? categoryById(String id) {
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }
}
