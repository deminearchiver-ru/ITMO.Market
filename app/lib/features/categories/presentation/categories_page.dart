import 'dart:async';

import 'package:app/data/data.dart';
import 'package:app/features/categories/bloc/categories_cubit.dart';
import 'package:app/flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';

const List<AppCategory> _skeletonCategories = [
  AppCategory(id: "skeleton-0", name: "Образование", slug: "education", appsCount: 8),
  AppCategory(id: "skeleton-1", name: "Инструменты", slug: "tools", appsCount: 6),
  AppCategory(id: "skeleton-2", name: "Транспорт", slug: "transport", appsCount: 4),
  AppCategory(id: "skeleton-3", name: "Финансы", slug: "finance", appsCount: 3),
  AppCategory(id: "skeleton-4", name: "Игры", slug: "games", appsCount: 5),
];

String _formatAppCount(int count) {
  final abs = count.abs();
  final mod100 = abs % 100;
  if (mod100 >= 11 && mod100 <= 19) return "$count приложений";
  return switch (abs % 10) {
    1 => "$count приложение",
    2 || 3 || 4 => "$count приложения",
    _ => "$count приложений",
  };
}

/// Maps a category slug to a Material Symbol icon.
IconData categoryIconForSlug(String slug) => switch (slug.trim().toLowerCase()) {
  "campus" => MaterialSymbols.apartment_rounded,
  "education" => MaterialSymbols.school_rounded,
  "finance" => MaterialSymbols.account_balance_wallet_rounded,
  "games" => MaterialSymbols.sports_esports_rounded,
  "government" => MaterialSymbols.account_balance_rounded,
  "tools" => MaterialSymbols.build_rounded,
  "transport" => MaterialSymbols.directions_transit_rounded,
  _ => MaterialSymbols.category_rounded,
};

/// Categories picker screen displaying all available store categories.
class const CategoriesPage({
  super.key,
  final ValueChanged<AppCategory>? onCategorySelected,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => BlocProvider<CategoriesCubit>(
    create: (context) {
      final cubit = CategoriesCubit(
        categoryRepository: context.read<CategoryRepository>(),
      );
      unawaited(cubit.load());
      return cubit;
    },
    child: _CategoriesView(onCategorySelected: onCategorySelected),
  );
}

class const _CategoriesView({
  final ValueChanged<AppCategory>? onCategorySelected,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final state = context.watch<CategoriesCubit>().state;
    final isInitialLoading = state.status == .initial || state.isLoading;
    final isHardFailure = state.status == .failure && state.categories.isEmpty;

    return Scaffold(
      body: DefaultPullToRefresh(
        onRefresh: () => context.read<CategoriesCubit>().refresh(),
        builder: (context, controller) => CustomScrollView(
          physics: AlwaysScrollableScrollPhysics(
            parent: controller.createScrollPhysics(),
          ),
          slivers: [
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) => SliverAppBar.mediumFlexible(
                leading: AppBarBackButton(
                  onPressed: () => Navigator.pop(context),
                ),
                title: const Text("Категории"),
                bottom: buildDefaultPullToRefreshBottom(context, controller),
              ),
            ),
            if (isHardFailure)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _CategoriesErrorView(
                  message: state.error?.message,
                  onRetry: () =>
                      unawaited(context.read<CategoriesCubit>().refresh()),
                ),
              )
            else ...[
              if (state.status == .failure && state.categories.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: .fromLTRB(
                      padding.left + 8.0,
                      4.0,
                      padding.right + 8.0,
                      4.0,
                    ),
                    child: Surface(
                      clipBehavior: .antiAlias,
                      shape: shapeTheme.applyCorner(
                        corner: shapeTheme.cornerLarge,
                      ),
                      color: colorTheme.errorContainer,
                      child: Padding(
                        padding: const .symmetric(
                          horizontal: 16.0,
                          vertical: 12.0,
                        ),
                        child: Flex.horizontal(
                          spacing: 12.0,
                          children: [
                            Icon(
                              MaterialSymbols.error_rounded,
                              size: 20.0,
                              opticalSize: 20.0,
                              color: colorTheme.onErrorContainer,
                            ),
                            Flexible.tight(
                              child: Text(
                                state.error?.message ??
                                    "Не удалось обновить категории.",
                                style: typescaleTheme.bodyMedium.toTextStyle(
                                  color: colorTheme.onErrorContainer,
                                ),
                              ),
                            ),
                            SizedTouchTarget(
                              minimumSize: const .square(48.0),
                              child: FilledButton(
                                style: LegacyThemeFactory.createButtonStyle(
                                  colorTheme: colorTheme,
                                  elevationTheme: elevationTheme,
                                  shapeTheme: shapeTheme,
                                  stateTheme: stateTheme,
                                  typescaleTheme: typescaleTheme,
                                  size: .extraSmall,
                                  color: .filled,
                                  containerColor: colorTheme.error,
                                  contentColor: colorTheme.onError,
                                  tapTargetSize: .shrinkWrap,
                                ),
                                onPressed: () => unawaited(
                                  context.read<CategoriesCubit>().refresh(),
                                ),
                                child: const Text("Повторить"),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) {
                  final showSkeleton =
                      isInitialLoading ||
                      state.isRefreshing ||
                      controller.isRefreshing;
                  if (!showSkeleton && state.categories.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: Align.center(
                        child: Text(
                          "Категории отсутствуют.",
                          style: typescaleTheme.bodyLarge.toTextStyle(
                            color: colorTheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  }
                  if (isInitialLoading && state.categories.isEmpty) {
                    return SliverSkeletonizer(
                      enabled: true,
                      child: _CategoryListSliver(
                        categories: _skeletonCategories,
                        onCategoryTap: (_) {},
                      ),
                    );
                  }
                  return SliverSkeletonizer(
                    enabled: showSkeleton,
                    child: _CategoryListSliver(
                      categories: state.categories,
                      onCategoryTap: (category) =>
                          onCategorySelected?.call(category),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class const _CategoryListSliver({
  required final List<AppCategory> categories,
  required final ValueChanged<AppCategory> onCategoryTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    return SliverPadding(
      padding: .fromLTRB(
        padding.left + 8.0,
        4.0,
        padding.right + 8.0,
        padding.bottom + 16.0,
      ),
      sliver: SliverList.separated(
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(height: 2.0),
        itemBuilder: (context, index) {
          final category = categories[index];
          final count = category.appsCount;
          return ListItemContainer(
            isFirst: index == 0,
            isLast: index == categories.length - 1,
            child: ListItemInteraction(
              onTap: () => onCategoryTap(category),
              child: ListItemLayout(
                leading: Skeleton.unite(
                  child: SizedBox.square(
                    dimension: 40.0,
                    child: Surface(
                      clipBehavior: .antiAlias,
                      shape: shapeTheme.applyCorner(
                        corner: shapeTheme.cornerFull,
                      ),
                      color: colorTheme.secondaryContainer,
                      child: Align.center(
                        child: Icon(
                          categoryIconForSlug(category.slug),
                          size: 20.0,
                          opticalSize: 20.0,
                          color: colorTheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ),
                ),
                label: Text(category.name),
                supporting: Text(_formatAppCount(count)),
                trailing: const Skeleton.ignore(child: ChevronForwardIcon()),
              ),
            ),
          );
        },
      ),
    );
  }
}

class const _CategoriesErrorView({
  required final VoidCallback onRetry,
  final String? message,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return Align.center(
      child: Padding(
        padding: const .all(24.0),
        child: Flex.vertical(
          mainAxisSize: .min,
          crossAxisAlignment: .center,
          spacing: 12.0,
          children: [
            SizedBox.square(
              dimension: 64.0,
              child: Surface(
                clipBehavior: .antiAlias,
                shape: shapeTheme.applyCorner(corner: shapeTheme.cornerFull),
                color: colorTheme.errorContainer,
                child: Align.center(
                  child: Icon(
                    MaterialSymbols.error_rounded,
                    size: 32.0,
                    opticalSize: 32.0,
                    color: colorTheme.onErrorContainer,
                  ),
                ),
              ),
            ),
            Text(
              "Не удалось загрузить категории",
              style: typescaleTheme.titleMedium.toTextStyle(
                color: colorTheme.onSurface,
              ),
              textAlign: .center,
            ),
            Text(
              message ?? "Что-то пошло не так. Попробуйте снова.",
              style: typescaleTheme.bodyMedium.toTextStyle(
                color: colorTheme.onSurfaceVariant,
              ),
              textAlign: .center,
            ),
            const SizedBox(height: 4.0),
            SizedTouchTarget(
              minimumSize: const .square(48.0),
              child: FilledButton(
                style: LegacyThemeFactory.createButtonStyle(
                  colorTheme: colorTheme,
                  elevationTheme: elevationTheme,
                  shapeTheme: shapeTheme,
                  stateTheme: stateTheme,
                  typescaleTheme: typescaleTheme,
                  size: .small,
                  color: .tonal,
                  tapTargetSize: .shrinkWrap,
                ),
                onPressed: onRetry,
                child: const Text("Повторить"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
