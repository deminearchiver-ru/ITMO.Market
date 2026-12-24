import 'package:app/data/data.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_detail_bloc.freezed.dart';
part 'app_detail_event.dart';
part 'app_detail_state.dart';

/// Coordinates loading an application's full detail view across
/// [AppRepository], [CategoryRepository], [BuildRepository], and
/// [PackageManagerRepository].
///
/// Resolves device ABI preferences automatically via
/// [PackageManagerRepository.supportedArchitectures] when none are explicitly
/// provided on [AppDetailStarted].
class AppDetailBloc extends Bloc<AppDetailEvent, AppDetailState> {
  new({
    required this._appRepository,
    required this._categoryRepository,
    required this._buildRepository,
    this._packageManagerRepository,
  }) : super(const AppDetailState()) {
    on<AppDetailLoadEvent>(_onLoadEvent, transformer: restartable());
    on<AppDetailBuildSelected>(_onBuildSelected);
  }

  final AppRepository _appRepository;
  final CategoryRepository _categoryRepository;
  final BuildRepository _buildRepository;
  final PackageManagerRepository? _packageManagerRepository;

  List<String> _preferredArchitectures = const [];

  Future<void> _onLoadEvent(
    AppDetailLoadEvent event,
    Emitter<AppDetailState> emit,
  ) => switch (event) {
    AppDetailStarted(
      :final appId,
      :final initialApp,
      :final initialCategory,
      :final preferredArchitectures,
    ) =>
      _handleStarted(
        emit,
        appId: appId,
        initialApp: initialApp,
        initialCategory: initialCategory,
        preferredArchitectures: preferredArchitectures,
      ),
    AppDetailRefreshed() => _handleRefreshed(emit),
  };

  Future<void> _handleStarted(
    Emitter<AppDetailState> emit, {
    required String appId,
    required AppInfo? initialApp,
    required AppCategory? initialCategory,
    required List<String> preferredArchitectures,
  }) {
    final effectiveAbis = preferredArchitectures.isNotEmpty
        ? preferredArchitectures
        : (_packageManagerRepository?.supportedArchitectures ?? const []);
    _preferredArchitectures = List.unmodifiable(effectiveAbis);
    return _load(
      emit,
      appId: appId,
      initialApp: initialApp,
      initialCategory: initialCategory,
      isRefresh: false,
    );
  }

  Future<void> _handleRefreshed(Emitter<AppDetailState> emit) async {
    final appId = state.appId;
    if (appId == null) return;
    await _load(
      emit,
      appId: appId,
      initialApp: state.app,
      initialCategory: state.category,
      isRefresh: true,
    );
  }

  void _onBuildSelected(
    AppDetailBuildSelected event,
    Emitter<AppDetailState> emit,
  ) {
    final exists = state.latestBuilds.any((build) => build.id == event.buildId);
    if (!exists || state.selectedBuildId == event.buildId) return;
    emit(state.copyWith(selectedBuildId: event.buildId));
  }

  Future<void> _load(
    Emitter<AppDetailState> emit, {
    required String appId,
    required AppInfo? initialApp,
    required AppCategory? initialCategory,
    required bool isRefresh,
  }) async {
    final isSameApp = state.appId == appId;
    final iconUri = _appRepository.getIconUri(appId);

    emit(
      state.copyWith(
        status: isRefresh && state.app != null ? .refreshing : .loading,
        appId: appId,
        app: initialApp ?? (isRefresh && isSameApp ? state.app : null),
        category:
            initialCategory ?? (isRefresh && isSameApp ? state.category : null),
        iconUri: iconUri,
        hasIcon: isRefresh && isSameApp && state.hasIcon,
        screenshotUris: isRefresh && isSameApp
            ? state.screenshotUris
            : const [],
        latestBuilds: isRefresh && isSameApp ? state.latestBuilds : const [],
        recommendedBuild: isRefresh && isSameApp
            ? state.recommendedBuild
            : null,
        selectedBuildId: isRefresh && isSameApp ? state.selectedBuildId : null,
        error: null,
      ),
    );

    final AppInfo app;
    try {
      app = await _appRepository.getAppById(appId);
    } on VendingException catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(status: .failure, error: error));
      return;
    }
    if (emit.isDone) return;

    // Load secondary metadata in parallel; soft-fail optional endpoints so a
    // missing icon or empty screenshot directory does not break the screen.
    final (hasIcon, screenshotUris, category, latestBuilds) = await (
      _softLoad(() => _appRepository.hasIcon(appId), fallback: false),
      _softLoad(
        () => _appRepository.getScreenshotUris(appId),
        fallback: const <Uri>[],
      ),
      _softLoad(
        () => _categoryRepository.getCategoryById(
          app.categoryId,
          forceRefresh: isRefresh,
        ),
        fallback: isRefresh ? state.category : initialCategory,
      ),
      _softLoad(
        () => _buildRepository.getLatestBuildsForApp(appId),
        fallback: const <AppBuild>[],
      ),
    ).wait;

    if (emit.isDone) return;

    final recommendedBuild = BuildRepository.selectBestBuild(
      latestBuilds,
      preferredArchitectures: _preferredArchitectures,
    );

    final retainedSelectedId =
        state.selectedBuildId != null &&
            latestBuilds.any((build) => build.id == state.selectedBuildId)
        ? state.selectedBuildId
        : null;

    emit(
      state.copyWith(
        status: .success,
        appId: appId,
        app: app,
        category: category,
        iconUri: iconUri,
        hasIcon: hasIcon,
        screenshotUris: screenshotUris,
        latestBuilds: latestBuilds,
        recommendedBuild: recommendedBuild,
        selectedBuildId: retainedSelectedId,
        error: null,
      ),
    );
  }

  static Future<T> _softLoad<T extends Object?>(
    Future<T> Function() loader, {
    required T fallback,
  }) async {
    try {
      return await loader();
    } on VendingException {
      return fallback;
    }
  }
}
