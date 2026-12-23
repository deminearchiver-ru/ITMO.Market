import 'package:app/data/api/vending_exception.dart';
import 'package:app/data/models/models.dart';
import 'package:app/prototype/repositories/repositories.dart';
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'categories_cubit.freezed.dart';
part 'categories_state.dart';

/// Manages the application categories catalog and local client-side category
/// filtering.
///
/// Provide near the root of the widget tree so both the Categories screen and
/// app list/detail screens can resolve `AppInfo.categoryId` without duplicate
/// network requests.
class CategoriesCubit extends Cubit<CategoriesState> {
  new({required this._categoryRepository}) : super(const CategoriesState());

  final CategoryRepository _categoryRepository;

  /// Loads categories using the repository's cache when available.
  Future<void> load() async {
    if (state.isLoading || state.isRefreshing) return;
    await _fetch(forceRefresh: false);
  }

  /// Forces a fresh reload of categories from the server.
  Future<void> refresh() async {
    if (state.isRefreshing) return;
    await _fetch(forceRefresh: true);
  }

  /// Updates the local client-side filter query (does not query the server).
  void setFilterQuery(String query) {
    if (query == state.filterQuery) return;
    emit(state.copyWith(filterQuery: query));
  }

  /// Clears the local category filter query.
  void clearFilter() => setFilterQuery("");

  Future<void> _fetch({required bool forceRefresh}) async {
    emit(
      state.copyWith(
        status: state.categories.isEmpty ? .loading : .refreshing,
        error: null,
      ),
    );
    try {
      final categories = await _categoryRepository.getCategories(
        forceRefresh: forceRefresh,
      );
      if (isClosed) return;
      emit(
        state.copyWith(status: .success, categories: categories, error: null),
      );
    } on VendingException catch (error) {
      if (isClosed) return;
      emit(state.copyWith(status: .failure, error: error));
    }
  }
}
