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
    @Default(0) int totalCount,
    @Default(0) int nextOffset,
    @Default(true) bool hasMore,
    @Default(false) bool isLoadingMore,
    VendingException? error,
    VendingException? paginationError,
  }) = _AppsState;

  /// Whether the initial page load is in progress.
  bool get isLoading => status == .loading;

  /// Whether a pull-to-refresh reload is in progress.
  bool get isRefreshing => status == .refreshing;

  /// Whether the feed loaded cleanly with zero applications.
  bool get isEmpty => status == .success && apps.isEmpty;
}
