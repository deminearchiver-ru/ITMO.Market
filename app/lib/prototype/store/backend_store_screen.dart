import 'dart:async';

import 'package:app/prototype/blocs/blocs.dart';
import 'package:app/flutter.dart';
import 'package:app/prototype/models/models.dart';
import 'package:app/prototype/app_detail/app_detail.dart';
import 'package:app/prototype/categories/categories.dart';
import 'package:app/prototype/config/config.dart';
import 'package:app/prototype/search/search.dart';
import 'package:app/prototype/shared/shared.dart';
import 'package:app/prototype/view_models/view_models.dart';
import 'package:app/prototype/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';

class const BackendStoreScreen({super.key, final AppCategory? category})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => BlocProvider<AppsBloc>(
    create: (context) => AppsBloc(
      appRepository: context.read<AppRepository>(),
      categorySlug: category?.slug,
    )..add(AppsStarted(categorySlug: category?.slug)),
    child: _BackendStoreView(category: category),
  );
}

class const _BackendStoreView({final AppCategory? category})
    extends StatefulWidget {
  @override
  State<_BackendStoreView> createState() => _BackendStoreViewState();
}

class _BackendStoreViewState extends State<_BackendStoreView> {
  int _appBarRestartCount = 0;

  @override
  void initState() {
    super.initState();
    final categoriesCubit = context.read<CategoriesCubit>();
    if (categoriesCubit.state.status == .initial) {
      unawaited(categoriesCubit.load());
    }
  }

  bool _onScrollNotification(ScrollNotification notification, AppsState state) {
    if (state.status == .success &&
        !state.isLoadingMore &&
        state.hasMore &&
        state.paginationError == null &&
        notification.metrics.pixels >=
            notification.metrics.maxScrollExtent - 160.0) {
      context.read<AppsBloc>().add(const AppsNextPageRequested());
    }
    return false;
  }

  Future<void> _onRefresh() async {
    final appsBloc = context.read<AppsBloc>();
    final categoriesCubit = context.read<CategoriesCubit>();
    final appsDone = appsBloc.stream
        .firstWhere((state) => !state.isRefreshing && !state.isLoading)
        .then<void>((_) {}, onError: (_, _) {});
    appsBloc.add(const AppsRefreshed());
    await Future.wait<void>([
      appsDone,
      if (widget.category == null) categoriesCubit.refresh(),
    ]);
  }

  void _openSearch(AppCategory? activeCategory) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AppSearchScreen(backendCategory: activeCategory),
      ),
    );
  }

  void _openCategories() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const CategoriesScreen()));
  }

  void _openAppDetail(AppInfo app) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => AppDetailScreen(backendApp: app)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final appsState = context.watch<AppsBloc>().state;
    final categoriesState = context.watch<CategoriesCubit>().state;
    final activeCategory =
        widget.category ??
        (appsState.categorySlug != null
            ? categoriesState.categoryBySlug(appsState.categorySlug!)
            : null);

    final isInitialLoading =
        appsState.status == .initial || appsState.isLoading;
    final isHardFailure =
        appsState.status == .failure && appsState.apps.isEmpty;

    Widget buildSkeletonList() {
      final placeholders = skeletonAppPlaceholders;
      return SliverPadding(
        padding: .fromLTRB(
          padding.left + 8.0,
          widget.category == null ? 0.0 : 4.0,
          padding.right + 8.0,
          0.0,
        ),
        sliver: SliverPassthrough(
          child: Surface(
            clipBehavior: .antiAlias,
            shape: shapeTheme.applyCorner(corner: shapeTheme.cornerLarge),
            child: BoxToSliverPassthrough(
              sliver: SliverList.separated(
                itemCount: placeholders.length,
                separatorBuilder: (_, _) => const SizedBox(height: 2.0),
                itemBuilder: (context, index) => AppListItem(
                  app: placeholders[index],
                  installState: const InstallViewNotInstalled(),
                  installActions: InstallActions.empty,
                  isFirst: index == 0,
                  isLast: index == placeholders.length - 1,
                  onTap: () {},
                ),
              ),
            ),
          ),
        ),
      );
    }

    Widget buildRealList() {
      final apps = appsState.apps;
      return SliverPadding(
        padding: .fromLTRB(
          padding.left + 8.0,
          widget.category == null ? 0.0 : 4.0,
          padding.right + 8.0,
          0.0,
        ),
        sliver: SliverPassthrough(
          child: Surface(
            clipBehavior: .antiAlias,
            shape: shapeTheme.applyCorner(corner: shapeTheme.cornerLarge),
            child: BoxToSliverPassthrough(
              sliver: SliverList.separated(
                itemCount: apps.length,
                separatorBuilder: (_, _) => const SizedBox(height: 2.0),
                itemBuilder: (context, index) {
                  final app = apps[index];
                  final categoryName =
                      categoriesState.categoryById(app.categoryId)?.name ??
                      widget.category?.name ??
                      "";
                  return BackendAppListItem(
                    key: ValueKey(app.id),
                    app: app,
                    categoryName: categoryName,
                    isFirst: index == 0,
                    isLast: index == apps.length - 1,
                    onTap: () => _openAppDetail(app),
                  );
                },
              ),
            ),
          ),
        ),
      );
    }

    return BlocListener<AppsBloc, AppsState>(
      listenWhen: (previous, current) =>
          previous.apps != current.apps && current.apps.isNotEmpty,
      listener: (context, state) {
        context.read<AppInstallBloc>().add(
          AppInstallPackagesSynced(
            packageNames: [for (final app in state.apps) app.packageName],
          ),
        );
      },
      child: Scaffold(
        body: Padding(
          padding: .fromLTRB(0.0, 0.0, 0.0, padding.bottom + 8.0),
          child: DefaultPullToRefresh(
            onRefresh: _onRefresh,
            builder: (context, controller) =>
                NotificationListener<ScrollNotification>(
                  onNotification: (notification) =>
                      _onScrollNotification(notification, appsState),
                  child: CustomScrollView(
                    physics: AlwaysScrollableScrollPhysics(
                      parent: controller.createScrollPhysics(),
                    ),
                    slivers: [
                      ListenableBuilder(
                        listenable: controller,
                        builder: (context, _) {
                          final appBarActions = <Widget>[
                            SearchButton(
                              onPressed: () => _openSearch(activeCategory),
                            ),
                            ActionMenu(
                              actions: [
                                if (widget.category == null)
                                  (
                                    label: "Restart app bar animation",
                                    icon: MaterialSymbols.replay_rounded,
                                    onPressed: () => setState(
                                      () => _appBarRestartCount += 1,
                                    ),
                                  ),
                                serverUrlMenuAction(context),
                                switchDataSourceMenuAction(context),
                              ],
                            ),
                          ];
                          final bottom = buildPullToRefreshBottom(
                            context,
                            controller,
                          );
                          return switch (widget.category) {
                            final category? => PrototypeAppBar(
                              leading: BackIconButton(
                                onPressed: () => Navigator.pop(context),
                              ),
                              title: Text(
                                category.name,
                                style: typescaleTheme.titleLarge.toTextStyle(
                                  color: colorTheme.onSurface,
                                ),
                                maxLines: 1,
                                overflow: .ellipsis,
                              ),
                              actions: appBarActions,
                              bottom: bottom,
                            ),
                            null => AnimatedHomeAppBar(
                              restartTrigger: _appBarRestartCount,
                              actions: appBarActions,
                              bottom: bottom,
                            ),
                          };
                        },
                      ),
                      if (widget.category == null)
                        const SliverToBoxAdapter(child: DataSourceBar()),
                      if (isHardFailure)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: ErrorStateView(
                            message: appsState.error?.message,
                            onRetry: () {
                              context.read<AppsBloc>().add(
                                AppsStarted(
                                  categorySlug: appsState.categorySlug,
                                ),
                              );
                              if (widget.category == null &&
                                  categoriesState.categories.isEmpty) {
                                unawaited(
                                  context.read<CategoriesCubit>().refresh(),
                                );
                              }
                            },
                          ),
                        )
                      else ...[
                        if (widget.category == null) ...[
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: .fromLTRB(
                                padding.left + 16.0,
                                4.0,
                                padding.right + 16.0,
                                4.0,
                              ),
                              child: Flex.horizontal(
                                spacing: 12.0,
                                children: [
                                  Flexible.tight(
                                    child: Text(
                                      isInitialLoading
                                          ? "Apps"
                                          : "Apps · ${appsState.totalCount}",
                                      style: typescaleTheme
                                          .titleMediumEmphasized
                                          .toTextStyle(
                                            color: colorTheme.onSurface,
                                          ),
                                    ),
                                  ),
                                  SizedTouchTarget(
                                    minimumSize: const .square(48.0),
                                    child: TextButton(
                                      style:
                                          LegacyThemeFactory.createButtonStyle(
                                            colorTheme: colorTheme,
                                            elevationTheme: elevationTheme,
                                            shapeTheme: shapeTheme,
                                            stateTheme: stateTheme,
                                            typescaleTheme: typescaleTheme,
                                            size: .extraSmall,
                                            color: .text,
                                            tapTargetSize: .shrinkWrap,
                                          ),
                                      onPressed: _openCategories,
                                      child: const Flex.horizontal(
                                        mainAxisSize: .min,
                                        spacing: 4.0,
                                        children: [
                                          Icon(
                                            MaterialSymbols.category_rounded,
                                            fill: 1.0,
                                            opticalSize: 20.0,
                                            size: 20.0,
                                          ),
                                          Text("Categories"),
                                          Icon(
                                            MaterialSymbols
                                                .chevron_forward_rounded,
                                            opticalSize: 20.0,
                                            size: 20.0,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (categoriesState.categories.isNotEmpty)
                            SliverToBoxAdapter(
                              child: SizedBox(
                                height: 44.0,
                                child: ListView(
                                  scrollDirection: .horizontal,
                                  padding: .fromLTRB(
                                    padding.left + 12.0,
                                    0.0,
                                    padding.right + 12.0,
                                    8.0,
                                  ),
                                  children: [
                                    CategoryFilterChip(
                                      label: "All",
                                      selected: appsState.categorySlug == null,
                                      onPressed: () =>
                                          context.read<AppsBloc>().add(
                                            const AppsCategoryChanged(
                                              categorySlug: null,
                                            ),
                                          ),
                                    ),
                                    for (final category
                                        in categoriesState.categories) ...[
                                      const SizedBox(width: 8.0),
                                      CategoryFilterChip(
                                        label: category.name,
                                        selected:
                                            appsState.categorySlug ==
                                            category.slug,
                                        onPressed: () =>
                                            context.read<AppsBloc>().add(
                                              AppsCategoryChanged(
                                                categorySlug: category.slug,
                                              ),
                                            ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                        ],
                        if (appsState.status == .failure &&
                            appsState.apps.isNotEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: .fromLTRB(
                                padding.left + 8.0,
                                0.0,
                                padding.right + 8.0,
                                8.0,
                              ),
                              child: InlineErrorBanner(
                                message:
                                    appsState.error?.message ??
                                    "Couldn't refresh apps.",
                                onRetry: () => context.read<AppsBloc>().add(
                                  const AppsRefreshed(),
                                ),
                              ),
                            ),
                          ),
                        if (appsState.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Align.center(
                              child: Text(
                                "No apps found.",
                                style: typescaleTheme.bodyLarge.toTextStyle(
                                  color: colorTheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          )
                        else if (isInitialLoading)
                          SliverSkeletonizer(
                            enabled: true,
                            child: buildSkeletonList(),
                          )
                        else ...[
                          ListenableBuilder(
                            listenable: controller,
                            builder: (context, _) => SliverSkeletonizer(
                              enabled:
                                  appsState.isRefreshing ||
                                  controller.isRefreshing,
                              child: buildRealList(),
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: .fromLTRB(
                                padding.left,
                                0.0,
                                padding.right,
                                0.0,
                              ),
                              child: PaginationFooter(
                                isLoadingMore: appsState.isLoadingMore,
                                hasError: appsState.paginationError != null,
                                errorMessage:
                                    appsState.paginationError?.message,
                                hasMore: appsState.hasMore,
                                onLoadMore: () => context.read<AppsBloc>().add(
                                  const AppsNextPageRequested(),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
          ),
        ),
      ),
    );
  }
}
