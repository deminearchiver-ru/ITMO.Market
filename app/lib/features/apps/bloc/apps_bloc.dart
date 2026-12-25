import 'package:app/data/data.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'apps_bloc.freezed.dart';
part 'apps_event.dart';
part 'apps_state.dart';

/// Manages the paginated catalog of applications, category filtering, and
/// on-demand screenshot loading for expandable list items.
class AppsBloc extends Bloc<AppsEvent, AppsState> {
  new({
    required this._appRepository,
    required this._categoryRepository,
    String? categorySlug,
    this._pageSize = 20,
  }) : assert(_pageSize >= 1 && _pageSize <= 100, "pageSize must be in 1..100"),
       super(AppsState(categorySlug: _normalizeSlug(categorySlug))) {
    on<AppsLoadEvent>(_onLoadEvent, transformer: restartable());
    on<AppsNextPageRequested>(_onNextPageRequested, transformer: droppable());
    on<AppsScreenshotsRequested>(
      _onScreenshotsRequested,
      transformer: concurrent(),
    );
  }

  final AppRepository _appRepository;
  final CategoryRepository _categoryRepository;
  final int _pageSize;
  int _generation = 0;

  Future<void> _onLoadEvent(AppsLoadEvent event, Emitter<AppsState> emit) =>
      switch (event) {
        AppsStarted(:final categorySlug, :final forceRefresh) => _loadFirstPage(
          emit,
          categorySlug: forceRefresh
              ? _normalizeSlug(categorySlug)
              : (categorySlug != null
                    ? _normalizeSlug(categorySlug)
                    : state.categorySlug),
          preserveItems: false,
          refreshCategories: forceRefresh,
        ),
        AppsRefreshed() => _loadFirstPage(
          emit,
          categorySlug: state.categorySlug,
          preserveItems: state.apps.isNotEmpty,
          refreshCategories: true,
        ),
        AppsCategoryChanged(:final categorySlug) => _handleCategoryChanged(
          emit,
          categorySlug: categorySlug,
        ),
      };

  Future<void> _handleCategoryChanged(
    Emitter<AppsState> emit, {
    required String? categorySlug,
  }) async {
    final nextSlug = _normalizeSlug(categorySlug);
    if (nextSlug == state.categorySlug && state.status == .success) return;
    await _loadFirstPage(
      emit,
      categorySlug: nextSlug,
      preserveItems: false,
      refreshCategories: false,
    );
  }

  Future<void> _onNextPageRequested(
    AppsNextPageRequested event,
    Emitter<AppsState> emit,
  ) async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.isLoading ||
        state.isRefreshing ||
        state.status == .initial) {
      return;
    }

    final generation = _generation;
    emit(state.copyWith(isLoadingMore: true, paginationError: null));

    try {
      final page = await _appRepository.getApps(
        limit: _pageSize,
        offset: state.nextOffset,
        categorySlug: state.categorySlug,
      );
      if (emit.isDone || generation != _generation) return;

      final merged = _mergeUniqueById(state.apps, page.items);
      emit(
        state.copyWith(
          status: .success,
          apps: merged,
          totalCount: page.totalCount,
          nextOffset: page.nextOffset,
          hasMore: page.hasMore,
          isLoadingMore: false,
          paginationError: null,
        ),
      );
    } on VendingException catch (error) {
      if (emit.isDone || generation != _generation) return;
      emit(state.copyWith(isLoadingMore: false, paginationError: error));
    }
  }

  Future<void> _onScreenshotsRequested(
    AppsScreenshotsRequested event,
    Emitter<AppsState> emit,
  ) async {
    final appId = event.appId;
    if (state.screenshotsByAppId.containsKey(appId) ||
        state.loadingScreenshotAppIds.contains(appId)) {
      return;
    }

    emit(
      state.copyWith(
        loadingScreenshotAppIds: {...state.loadingScreenshotAppIds, appId},
      ),
    );

    try {
      final uris = await _appRepository.getScreenshotUris(appId);
      if (emit.isDone) return;
      final nextLoading = {...state.loadingScreenshotAppIds}..remove(appId);
      emit(
        state.copyWith(
          screenshotsByAppId: {...state.screenshotsByAppId, appId: uris},
          loadingScreenshotAppIds: nextLoading,
        ),
      );
    } on VendingException {
      if (emit.isDone) return;
      final nextLoading = {...state.loadingScreenshotAppIds}..remove(appId);
      emit(state.copyWith(loadingScreenshotAppIds: nextLoading));
    }
  }

  Future<void> _loadFirstPage(
    Emitter<AppsState> emit, {
    required String? categorySlug,
    required bool preserveItems,
    required bool refreshCategories,
  }) async {
    _generation += 1;
    final generation = _generation;

    emit(
      state.copyWith(
        status: preserveItems ? .refreshing : .loading,
        categorySlug: categorySlug,
        apps: preserveItems ? state.apps : const [],
        screenshotsByAppId: refreshCategories || !preserveItems
            ? const {}
            : state.screenshotsByAppId,
        loadingScreenshotAppIds: refreshCategories || !preserveItems
            ? const {}
            : state.loadingScreenshotAppIds,
        isLoadingMore: false,
        error: null,
        paginationError: null,
      ),
    );

    final categoriesFuture = _loadCategoriesBestEffort(
      forceRefresh: refreshCategories,
    );

    try {
      final page = await _appRepository.getApps(
        limit: _pageSize,
        offset: 0,
        categorySlug: categorySlug,
      );
      final categories = await categoriesFuture;
      if (emit.isDone || generation != _generation) return;

      emit(
        state.copyWith(
          status: .success,
          categorySlug: categorySlug,
          apps: page.items,
          categories: categories ?? state.categories,
          totalCount: page.totalCount,
          nextOffset: page.nextOffset,
          hasMore: page.hasMore,
          isLoadingMore: false,
          error: null,
          paginationError: null,
        ),
      );
    } on VendingException catch (error) {
      final categories = await categoriesFuture;
      if (emit.isDone || generation != _generation) return;
      emit(
        state.copyWith(
          status: .failure,
          categorySlug: categorySlug,
          categories: categories ?? state.categories,
          isLoadingMore: false,
          error: error,
        ),
      );
    }
  }

  Future<List<AppCategory>?> _loadCategoriesBestEffort({
    required bool forceRefresh,
  }) async {
    if (!forceRefresh && state.categories.isNotEmpty) {
      return state.categories;
    }
    try {
      return await _categoryRepository.getCategories(
        forceRefresh: forceRefresh,
      );
    } on VendingException {
      return null;
    }
  }

  static String? _normalizeSlug(String? slug) {
    final trimmed = slug?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  static List<AppInfo> _mergeUniqueById(
    List<AppInfo> existing,
    List<AppInfo> incoming,
  ) {
    final seen = {for (final app in existing) app.id};
    return [
      ...existing,
      for (final app in incoming)
        if (seen.add(app.id)) app,
    ];
  }
}
