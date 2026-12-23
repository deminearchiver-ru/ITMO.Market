import 'package:app/data/api/vending_exception.dart';
import 'package:app/data/models/models.dart';
import 'package:app/prototype/repositories/repositories.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_detail_bloc.freezed.dart';
part 'app_detail_event.dart';
part 'app_detail_state.dart';

/// Coordinates loading an application's full detail view across
/// [AppRepository], [CategoryRepository], and [BuildRepository].
class AppDetailBloc extends Bloc<AppDetailEvent, AppDetailState> {
  new({
    required this._appRepository,
    required this._categoryRepository,
    required this._buildRepository,
    this._maximumSimilarApps = 5,
  }) : assert(
         _maximumSimilarApps >= 0,
         "maximumSimilarApps must be non-negative",
       ),
       super(const AppDetailState()) {
    on<AppDetailEvent>(_onEvent, transformer: restartable());
  }

  final AppRepository _appRepository;
  final CategoryRepository _categoryRepository;
  final BuildRepository _buildRepository;
  final int _maximumSimilarApps;

  List<String> _preferredArchitectures = const [];

  Future<void> _onEvent(
    AppDetailEvent event,
    Emitter<AppDetailState> emit,
  ) async {
    switch (event) {
      case AppDetailStarted(
        :final appId,
        :final initialApp,
        :final preferredArchitectures,
      ):
        _preferredArchitectures = List.unmodifiable(preferredArchitectures);
        await _load(
          emit,
          appId: appId,
          initialApp: initialApp,
          isRefresh: false,
        );
      case AppDetailRefreshed():
        final appId = state.appId;
        if (appId == null) return;
        await _load(emit, appId: appId, initialApp: state.app, isRefresh: true);
    }
  }

  Future<void> _load(
    Emitter<AppDetailState> emit, {
    required String appId,
    required AppInfo? initialApp,
    required bool isRefresh,
  }) async {
    final iconUri = _appRepository.getIconUri(appId);
    emit(
      state.copyWith(
        status: isRefresh && state.app != null ? .refreshing : .loading,
        appId: appId,
        app: initialApp ?? (isRefresh ? state.app : null),
        iconUri: iconUri,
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

    // Load secondary metadata in parallel; soft-fail optional sections so a
    // missing icon or empty screenshot directory does not fail the screen.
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
        fallback: null,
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

    final similarApps = category != null && _maximumSimilarApps > 0
        ? await _loadSimilarApps(appId: app.id, categorySlug: category.slug)
        : const <AppInfo>[];
    if (emit.isDone) return;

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
        similarApps: similarApps,
        error: null,
      ),
    );
  }

  Future<List<AppInfo>> _loadSimilarApps({
    required String appId,
    required String categorySlug,
  }) => _softLoad(() async {
    final page = await _appRepository.getApps(
      categorySlug: categorySlug,
      limit: (_maximumSimilarApps + 1).clamp(1, 100),
    );
    return page.items
        .where((item) => item.id != appId)
        .take(_maximumSimilarApps)
        .toList();
  }, fallback: const <AppInfo>[]);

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
