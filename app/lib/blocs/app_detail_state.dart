part of 'app_detail_bloc.dart';

/// Loading lifecycle for [AppDetailBloc].
enum AppDetailStatus { initial, loading, refreshing, success, failure }

/// State managed by [AppDetailBloc].
@freezed
abstract class AppDetailState with _$AppDetailState {
  const new _();

  const factory({
    @Default(AppDetailStatus.initial) AppDetailStatus status,
    String? appId,
    AppInfo? app,
    AppCategory? category,
    Uri? iconUri,
    @Default(false) bool hasIcon,
    @Default(<Uri>[]) List<Uri> screenshotUris,
    @Default(<AppBuild>[]) List<AppBuild> latestBuilds,
    AppBuild? recommendedBuild,
    @Default(<AppInfo>[]) List<AppInfo> similarApps,
    VendingException? error,
  }) = _AppDetailState;

  /// Whether the initial detail load is in progress.
  bool get isLoading => status == .loading;

  /// Whether a pull-to-refresh reload is in progress.
  bool get isRefreshing => status == .refreshing;
}
