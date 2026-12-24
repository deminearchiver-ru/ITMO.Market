import 'package:app/data/data.dart';
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'categories_cubit.freezed.dart';
part 'categories_state.dart';

/// Manages the application categories list for the Categories picker screen.
class CategoriesCubit extends Cubit<CategoriesState> {
  new({required this._categoryRepository}) : super(const CategoriesState());

  final CategoryRepository _categoryRepository;

  /// Loads categories using the repository cache when available.
  Future<void> load() async {
    if (state.isLoading || state.isRefreshing) return;
    await _fetch(forceRefresh: false);
  }

  /// Forces a fresh reload of categories from the server.
  Future<void> refresh() async {
    if (state.isRefreshing) return;
    await _fetch(forceRefresh: true);
  }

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
