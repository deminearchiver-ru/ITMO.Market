import 'package:app/data/data.dart';
import 'package:app/features/search/bloc/event_transformers.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_search_bloc.freezed.dart';
part 'app_search_event.dart';
part 'app_search_state.dart';

/// Manages server-backed semantic vector (and FTS5 fallback) application search
/// (global or scoped to a category slug) with debounce, stale-request
/// cancellation, pagination, and in-session recent search history.
class AppSearchBloc extends Bloc<AppSearchEvent, AppSearchState> {
  new({
    required this._appRepository,
    required this._categoryRepository,
    String? categorySlug,
    this._useVectorSearch = true,
    Duration debounceDuration = const Duration(milliseconds: 300),
    this._pageSize = 20,
    this._maximumRecentQueries = 10,
  }) : assert(_pageSize >= 1 && _pageSize <= 100, "pageSize must be in 1..100"),
       assert(
         _maximumRecentQueries >= 0,
         "maximumRecentQueries must be non-negative",
       ),
       super(AppSearchState(categorySlug: _normalizeOptional(categorySlug))) {
    on<AppSearchQueryEvent>(
      _onQueryEvent,
      transformer: debounceRestartable(
        debounceDuration,
        shouldSkipDebounce: (event) =>
            event is! AppSearchQueryChanged || event.query.trim().isEmpty,
      ),
    );
    on<AppSearchNextPageRequested>(
      _onNextPageRequested,
      transformer: droppable(),
    );
    on<AppSearchRecentQueryRemoved>(_onRecentQueryRemoved);
    on<AppSearchRecentQueriesCleared>(_onRecentQueriesCleared);
  }

  final AppRepository _appRepository;
  final CategoryRepository _categoryRepository;
  final bool _useVectorSearch;
  final int _pageSize;
  final int _maximumRecentQueries;
  int _generation = 0;

  Future<void> _onQueryEvent(
    AppSearchQueryEvent event,
    Emitter<AppSearchState> emit,
  ) async {
    switch (event) {
      case AppSearchCleared():
        _generation += 1;
        final cleared = state.copyWith(
          status: .initial,
          query: "",
          results: const [],
          totalCount: 0,
          nextOffset: 0,
          hasMore: false,
          isLoadingMore: false,
          error: null,
          paginationError: null,
        );
        if (cleared != state) emit(cleared);
      case AppSearchQueryChanged(:final query):
        await _executeSearch(emit, query: query, recordRecent: false);
      case AppSearchSubmitted(:final query):
        await _executeSearch(emit, query: query, recordRecent: true);
      case AppSearchRetried():
        await _executeSearch(emit, query: state.query, recordRecent: false);
    }
  }

  Future<void> _executeSearch(
    Emitter<AppSearchState> emit, {
    required String query,
    required bool recordRecent,
  }) async {
    _generation += 1;
    final generation = _generation;
    final trimmed = query.trim();

    if (trimmed.isEmpty) {
      final cleared = state.copyWith(
        status: .initial,
        query: "",
        results: const [],
        totalCount: 0,
        nextOffset: 0,
        hasMore: false,
        isLoadingMore: false,
        error: null,
        paginationError: null,
      );
      if (cleared != state) emit(cleared);
      return;
    }

    final updatedRecentQueries = recordRecent
        ? _addRecentQuery(state.recentQueries, trimmed)
        : state.recentQueries;

    emit(
      state.copyWith(
        status: .loading,
        query: trimmed,
        results: const [],
        totalCount: 0,
        nextOffset: 0,
        hasMore: false,
        isLoadingMore: false,
        error: null,
        paginationError: null,
        recentQueries: updatedRecentQueries,
      ),
    );

    final categoriesFuture = _loadCategoriesBestEffort();

    try {
      final page = await _appRepository.getApps(
        limit: _pageSize,
        offset: 0,
        categorySlug: state.categorySlug,
        searchQuery: trimmed,
        useVectorSearch: _useVectorSearch,
      );
      final categories = await categoriesFuture;
      if (emit.isDone || generation != _generation) return;

      emit(
        state.copyWith(
          status: .success,
          query: trimmed,
          results: page.items,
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
          query: trimmed,
          categories: categories ?? state.categories,
          isLoadingMore: false,
          error: error,
        ),
      );
    }
  }

  Future<void> _onNextPageRequested(
    AppSearchNextPageRequested event,
    Emitter<AppSearchState> emit,
  ) async {
    if (state.status != .success ||
        !state.hasQuery ||
        !state.hasMore ||
        state.isLoadingMore) {
      return;
    }

    final generation = _generation;
    emit(state.copyWith(isLoadingMore: true, paginationError: null));

    try {
      final page = await _appRepository.getApps(
        limit: _pageSize,
        offset: state.nextOffset,
        categorySlug: state.categorySlug,
        searchQuery: state.query,
        useVectorSearch: _useVectorSearch,
      );
      if (emit.isDone || generation != _generation) return;

      final seen = {for (final app in state.results) app.id};
      final merged = [
        ...state.results,
        for (final app in page.items)
          if (seen.add(app.id)) app,
      ];

      emit(
        state.copyWith(
          results: merged,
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

  void _onRecentQueryRemoved(
    AppSearchRecentQueryRemoved event,
    Emitter<AppSearchState> emit,
  ) {
    final next = [
      for (final item in state.recentQueries)
        if (item != event.query) item,
    ];
    emit(state.copyWith(recentQueries: next));
  }

  void _onRecentQueriesCleared(
    AppSearchRecentQueriesCleared event,
    Emitter<AppSearchState> emit,
  ) {
    if (state.recentQueries.isEmpty) return;
    emit(state.copyWith(recentQueries: const []));
  }

  Future<List<AppCategory>?> _loadCategoriesBestEffort() async {
    if (state.categories.isNotEmpty) return state.categories;
    try {
      return await _categoryRepository.getCategories();
    } on VendingException {
      return null;
    }
  }

  List<String> _addRecentQuery(List<String> existing, String query) {
    if (_maximumRecentQueries == 0) return const [];
    final normalized = query.toLowerCase();
    final updated = <String>[
      query,
      for (final item in existing)
        if (item.toLowerCase() != normalized) item,
    ];
    return updated.length > _maximumRecentQueries
        ? updated.sublist(0, _maximumRecentQueries)
        : updated;
  }

  static String? _normalizeOptional(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
