import 'dart:async';

import 'package:app/prototype/blocs/blocs.dart';
import 'package:app/flutter.dart';
import 'package:app/prototype/models/models.dart';
import 'package:app/prototype/config/config.dart';
import 'package:app/prototype/poc/poc.dart';
import 'package:app/prototype/shared/shared.dart';
import 'package:app/prototype/store/store.dart';
import 'package:app/prototype/view_models/view_models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';

class const CategoriesScreen({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      switch (PrototypeConfigScope.of(context).dataSource) {
        .poc => const _PocCategoriesScreen(),
        .backend => const _BackendCategoriesScreen(),
      };
}

class const _CategoryListSliver({
  required final List<CategoryViewData> categories,
  required final ValueChanged<CategoryViewData> onCategoryTap,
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
                supporting: Text(count == 1 ? "1 app" : "$count apps"),
                trailing: const Skeleton.ignore(
                  child: Icon(MaterialSymbols.chevron_right_rounded),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class const _PocCategoriesScreen() extends StatefulWidget {
  @override
  State<_PocCategoriesScreen> createState() => _PocCategoriesScreenState();
}

class _PocCategoriesScreenState extends State<_PocCategoriesScreen> {
  ScreenState _screenState = .content;

  List<PrototypeCategory> get _visibleCategories =>
      _screenState == .empty ? const [] : pocCategories;

  Future<void> _onRefresh() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _screenState = .content);
    }
  }

  void _openCategory(PrototypeCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => StoreScreen(category: category)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final categories = _visibleCategories;

    return Scaffold(
      body: DefaultPullToRefresh(
        onRefresh: _onRefresh,
        builder: (context, controller) => CustomScrollView(
          physics: AlwaysScrollableScrollPhysics(
            parent: controller.createScrollPhysics(),
          ),
          slivers: [
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) => PrototypeAppBar(
                leading: BackIconButton(
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text(
                  "Categories",
                  style: typescaleTheme.titleLarge.toTextStyle(
                    color: colorTheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
                actions: [
                  ScreenStateMenu(
                    current: _screenState,
                    states: const [.content, .loading, .empty, .error],
                    extraActions: [switchDataSourceMenuAction(context)],
                    onChanged: (state) => setState(() => _screenState = state),
                  ),
                ],
                bottom: buildPullToRefreshBottom(context, controller),
              ),
            ),
            ...switch (_screenState) {
              .error => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorStateView(
                    onRetry: () => setState(() => _screenState = .content),
                  ),
                ),
              ],
              .content || .loading || .empty || .paginationError => [
                ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) {
                    final isLoading =
                        _screenState == .loading || controller.isRefreshing;
                    if (!isLoading && categories.isEmpty) {
                      return SliverFillRemaining(
                        hasScrollBody: false,
                        child: Align.center(
                          child: Text(
                            "No categories available.",
                            style: typescaleTheme.bodyLarge.toTextStyle(
                              color: colorTheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      );
                    }
                    final display = isLoading ? pocCategories : categories;
                    return SliverSkeletonizer(
                      enabled: isLoading,
                      child: _CategoryListSliver(
                        categories: [
                          for (final c in display) CategoryViewData.fromPoc(c),
                        ],
                        onCategoryTap: (viewData) =>
                            _openCategory(pocCategoryById(viewData.id)),
                      ),
                    );
                  },
                ),
              ],
            },
          ],
        ),
      ),
    );
  }
}

class const _BackendCategoriesScreen() extends StatefulWidget {
  @override
  State<_BackendCategoriesScreen> createState() =>
      _BackendCategoriesScreenState();
}

class _BackendCategoriesScreenState extends State<_BackendCategoriesScreen> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<CategoriesCubit>();
    if (cubit.state.status == .initial) {
      unawaited(cubit.load());
    }
  }

  Future<void> _onRefresh() => context.read<CategoriesCubit>().refresh();

  void _openCategory(AppCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StoreScreen(backendCategory: category),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final state = context.watch<CategoriesCubit>().state;
    final isInitialLoading = state.status == .initial || state.isLoading;
    final isHardFailure = state.status == .failure && state.categories.isEmpty;

    return Scaffold(
      body: DefaultPullToRefresh(
        onRefresh: _onRefresh,
        builder: (context, controller) => CustomScrollView(
          physics: AlwaysScrollableScrollPhysics(
            parent: controller.createScrollPhysics(),
          ),
          slivers: [
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) => PrototypeAppBar(
                leading: BackIconButton(
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text(
                  "Categories",
                  style: typescaleTheme.titleLarge.toTextStyle(
                    color: colorTheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
                actions: [
                  ActionMenu(
                    actions: [
                      serverUrlMenuAction(context),
                      switchDataSourceMenuAction(context),
                    ],
                  ),
                ],
                bottom: buildPullToRefreshBottom(context, controller),
              ),
            ),
            if (isHardFailure)
              SliverFillRemaining(
                hasScrollBody: false,
                child: ErrorStateView(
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
                    child: InlineErrorBanner(
                      message:
                          state.error?.message ??
                          "Couldn't refresh categories.",
                      onRetry: () =>
                          unawaited(context.read<CategoriesCubit>().refresh()),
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
                          "No categories available.",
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
                        categories: skeletonCategoryPlaceholders,
                        onCategoryTap: (_) {},
                      ),
                    );
                  }
                  final byId = {for (final c in state.categories) c.id: c};
                  return SliverSkeletonizer(
                    enabled: showSkeleton,
                    child: _CategoryListSliver(
                      categories: [
                        for (final c in state.categories)
                          CategoryViewData.fromBackend(c),
                      ],
                      onCategoryTap: (viewData) {
                        if (byId[viewData.id] case final category?) {
                          _openCategory(category);
                        }
                      },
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
