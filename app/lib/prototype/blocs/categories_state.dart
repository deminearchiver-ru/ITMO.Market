part of 'categories_cubit.dart';

/// Loading lifecycle for [CategoriesCubit].
enum CategoriesStatus { initial, loading, refreshing, success, failure }

/// State managed by [CategoriesCubit].
@freezed
abstract class CategoriesState with _$CategoriesState {
  const new _();

  const factory({
    @Default(CategoriesStatus.initial) CategoriesStatus status,
    @Default(<AppCategory>[]) List<AppCategory> categories,
    @Default("") String filterQuery,
    VendingException? error,
  }) = _CategoriesState;

  /// Whether the initial category fetch is in progress.
  bool get isLoading => status == .loading;

  /// Whether a pull-to-refresh reload is in progress.
  bool get isRefreshing => status == .refreshing;

  /// Categories filtered locally by [filterQuery] against `name` and `slug`.
  List<AppCategory> get filteredCategories {
    final normalized = filterQuery.trim().toLowerCase();
    if (normalized.isEmpty) return categories;
    return [
      for (final category in categories)
        if (category.name.toLowerCase().contains(normalized) ||
            category.slug.toLowerCase().contains(normalized))
          category,
    ];
  }

  /// Looks up a loaded category by its UUID [id], or returns `null`.
  AppCategory? categoryById(String id) {
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  /// Looks up a loaded category by its URL [slug], or returns `null`.
  AppCategory? categoryBySlug(String slug) {
    for (final category in categories) {
      if (category.slug == slug) return category;
    }
    return null;
  }
}
