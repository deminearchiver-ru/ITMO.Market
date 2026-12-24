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
    String? selectedBuildId,
    VendingException? error,
  }) = _AppDetailState;

  /// Whether the initial detail load is in progress.
  bool get isLoading => status == .loading;

  /// Whether a pull-to-refresh reload is in progress.
  bool get isRefreshing => status == .refreshing;

  /// The currently selected build, falling back to [recommendedBuild] when no
  /// explicit selection has been made or the previously selected build is no
  /// longer present.
  AppBuild? get activeBuild {
    if (selectedBuildId case final selectedId?) {
      for (final build in latestBuilds) {
        if (build.id == selectedId) return build;
      }
    }
    return recommendedBuild;
  }
}
