import 'package:app/data/api/vending_exception.dart';
import 'package:app/data/models/models.dart';
import 'package:app/prototype/repositories/repositories.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'apps_bloc.freezed.dart';
part 'apps_event.dart';
part 'apps_state.dart';

/// Manages a paginated catalog of applications, optionally filtered by a
/// category slug, supporting pull-to-refresh and infinite scroll pagination.
class AppsBloc extends Bloc<AppsEvent, AppsState> {
  new({required this._appRepository, String? categorySlug, this._pageSize = 20})
    : assert(_pageSize >= 1 && _pageSize <= 100, "pageSize must be in 1..100"),
      super(AppsState(categorySlug: _normalizeSlug(categorySlug))) {
    on<AppsLoadEvent>(_onLoadEvent, transformer: restartable());
    on<AppsNextPageRequested>(_onNextPageRequested, transformer: droppable());
  }

  final AppRepository _appRepository;
  final int _pageSize;
  int _generation = 0;

  Future<void> _onLoadEvent(AppsLoadEvent event, Emitter<AppsState> emit) =>
      switch (event) {
        AppsStarted(:final categorySlug) => _loadFirstPage(
          emit,
          categorySlug: categorySlug != null
              ? _normalizeSlug(categorySlug)
              : state.categorySlug,
          preserveItems: false,
        ),
        AppsRefreshed() => _loadFirstPage(
          emit,
          categorySlug: state.categorySlug,
          preserveItems: state.apps.isNotEmpty,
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
    await _loadFirstPage(emit, categorySlug: nextSlug, preserveItems: false);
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

  Future<void> _loadFirstPage(
    Emitter<AppsState> emit, {
    required String? categorySlug,
    required bool preserveItems,
  }) async {
    _generation += 1;
    final generation = _generation;

    emit(
      state.copyWith(
        status: preserveItems ? .refreshing : .loading,
        categorySlug: categorySlug,
        apps: preserveItems ? state.apps : const [],
        isLoadingMore: false,
        error: null,
        paginationError: null,
      ),
    );

    try {
      final page = await _appRepository.getApps(
        limit: _pageSize,
        offset: 0,
        categorySlug: categorySlug,
      );
      if (emit.isDone || generation != _generation) return;

      emit(
        state.copyWith(
          status: .success,
          categorySlug: categorySlug,
          apps: page.items,
          totalCount: page.totalCount,
          nextOffset: page.nextOffset,
          hasMore: page.hasMore,
          isLoadingMore: false,
          error: null,
          paginationError: null,
        ),
      );
    } on VendingException catch (error) {
      if (emit.isDone || generation != _generation) return;
      emit(
        state.copyWith(
          status: .failure,
          categorySlug: categorySlug,
          isLoadingMore: false,
          error: error,
        ),
      );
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
