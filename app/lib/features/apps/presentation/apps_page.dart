import 'dart:async';

import 'package:app/data/data.dart';
import 'package:app/features/apps/bloc/apps_bloc.dart';
import 'package:app/features/apps/presentation/app_list_item.dart';
import 'package:app/features/apps/presentation/apps_app_bar.dart';
import 'package:app/features/apps/presentation/apps_widgets.dart';
import 'package:app/flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Main catalog listing screen for ITMO.Market.
///
/// When [category] is omitted, renders the full store feed with the animated
/// home app bar, category filter chips, and optional navigation actions.
/// When [category] is provided, locks the feed to that category with a classic
/// back-button app bar.
class const AppsPage({
  super.key,
  final AppCategory? category,
  final ValueChanged<AppInfo>? onAppSelected,
  final ValueChanged<AppCategory?>? onSearchPressed,
  final VoidCallback? onCategoriesPressed,
  final VoidCallback? onSettingsPressed,
  final List<AppsMenuAction> extraMenuActions = const [],
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => BlocProvider<AppsBloc>(
    create: (context) => AppsBloc(
      appRepository: context.read<AppRepository>(),
      categoryRepository: context.read<CategoryRepository>(),
      categorySlug: category?.slug,
    )..add(AppsStarted(categorySlug: category?.slug)),
    child: _AppsView(
      category: category,
      onAppSelected: onAppSelected,
      onSearchPressed: onSearchPressed,
      onCategoriesPressed: onCategoriesPressed,
      onSettingsPressed: onSettingsPressed,
      extraMenuActions: extraMenuActions,
    ),
  );
}

class const _AppsView({
  final AppCategory? category,
  final ValueChanged<AppInfo>? onAppSelected,
  final ValueChanged<AppCategory?>? onSearchPressed,
  final VoidCallback? onCategoriesPressed,
  final VoidCallback? onSettingsPressed,
  final List<AppsMenuAction> extraMenuActions = const [],
}) extends StatefulWidget {
  @override
  State<_AppsView> createState() => _AppsViewState();
}

class _AppsViewState extends State<_AppsView> {
  final Set<String> _expandedAppIds = {};
  StreamSubscription<AppSettings>? _settingsSubscription;
  Uri? _lastCustomServerUri;

  @override
  void initState() {
    super.initState();
    try {
      final settingsRepo = context.read<SettingsRepository>();
      _lastCustomServerUri = settingsRepo.currentSettings.activeCustomServerUri;
      _settingsSubscription = settingsRepo.watchSettings().listen((settings) {
        final nextUri = settings.activeCustomServerUri;
        if (nextUri == _lastCustomServerUri || !mounted) return;
        _lastCustomServerUri = nextUri;
        _expandedAppIds.clear();
        context.read<AppsBloc>().add(
          AppsStarted(categorySlug: widget.category?.slug, forceRefresh: true),
        );
      });
    } on ProviderNotFoundException {
      // Standalone widget tests may mount AppsPage without SettingsRepository.
    }
  }

  @override
  void dispose() {
    unawaited(_settingsSubscription?.cancel());
    super.dispose();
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
    final done = appsBloc.stream
        .firstWhere((state) => !state.isRefreshing && !state.isLoading)
        .then<void>((_) {}, onError: (_, _) {});
    appsBloc.add(const AppsRefreshed());
    await done;
  }

  Widget _buildSkeletonList(EdgeInsets padding, ColorThemeData colorTheme, ShapeThemeData shapeTheme) =>
      SliverPadding(
        padding: .fromLTRB(
          padding.left,
          widget.category == null ? 0.0 : 4.0,
          padding.right,
          0.0,
        ),
        sliver: SliverPassthrough(
          child: Surface(
            clipBehavior: .antiAlias,
            color: colorTheme.surface,
            shape: shapeTheme.applyCorner(corner: shapeTheme.cornerExtraLarge),
            child: BoxToSliverPassthrough(
              sliver: SliverPadding(
                padding: const .symmetric(vertical: 8.0),
                sliver: SliverList.separated(
                  itemCount: skeletonApps.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 2.0),
                  itemBuilder: (context, index) => AppListItem(
                    app: skeletonApps[index],
                    categoryName: "Образование",
                    expandable: false,
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Widget _buildRealList(
    BuildContext context, {
    required AppsState state,
    required EdgeInsets padding,
    required ColorThemeData colorTheme,
    required ShapeThemeData shapeTheme,
  }) {
    final apps = state.apps;
    final appRepository = context.read<AppRepository>();
    return SliverPadding(
      padding: .fromLTRB(
        padding.left,
        widget.category == null ? 0.0 : 4.0,
        padding.right,
        0.0,
      ),
      sliver: SliverPassthrough(
        child: Surface(
          clipBehavior: .antiAlias,
          color: colorTheme.surface,
          shape: shapeTheme.applyCorner(corner: shapeTheme.cornerExtraLarge),
          child: BoxToSliverPassthrough(
            sliver: SliverPadding(
              padding: const .symmetric(vertical: 8.0),
              sliver: SliverList.separated(
                itemCount: apps.length,
                separatorBuilder: (_, _) => const SizedBox(height: 2.0),
                itemBuilder: (context, index) {
                  final app = apps[index];
                  final category = state.categoryById(app.categoryId);
                  final categoryName =
                      category?.name ?? widget.category?.name ?? "";
                  return AppListItem(
                    key: ValueKey(app.id),
                    app: app,
                    categoryName: categoryName,
                    iconUri: appRepository.getIconUri(app.id),
                    screenshots: state.screenshotsFor(app.id),
                    isLoadingScreenshots: state.isLoadingScreenshots(app.id),
                    initiallyExpanded: _expandedAppIds.contains(app.id),
                    onTap: widget.onAppSelected != null
                        ? () => widget.onAppSelected!(app)
                        : null,
                    onExpanded: () => context.read<AppsBloc>().add(
                      AppsScreenshotsRequested(appId: app.id),
                    ),
                    onExpandedChanged: (expanded) {
                      if (expanded) {
                        _expandedAppIds.add(app.id);
                      } else {
                        _expandedAppIds.remove(app.id);
                      }
                    },
                    onCategoryTap: widget.category == null && category != null
                        ? () => context.read<AppsBloc>().add(
                            AppsCategoryChanged(categorySlug: category.slug),
                          )
                        : null,
                  );
                },
              ),
            ),
          ),
        ),
      ),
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
    final activeCategory =
        widget.category ??
        (appsState.categorySlug != null
            ? appsState.categoryBySlug(appsState.categorySlug!)
            : null);

    final isInitialLoading =
        appsState.status == .initial || appsState.isLoading;
    final isHardFailure =
        appsState.status == .failure && appsState.apps.isEmpty;

    final menuActions = <AppsMenuAction>[
      if (widget.onSettingsPressed case final onSettingsPressed?)
        (
          label: "Настройки",
          icon: const Icon(MaterialSymbols.settings_rounded),
          onPressed: onSettingsPressed,
        ),
      ...widget.extraMenuActions,
    ];

    return Scaffold(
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
                          if (widget.onSearchPressed
                              case final onSearchPressed?)
                            AppsSearchButton(
                              onPressed: () => onSearchPressed(activeCategory),
                            ),
                          if (menuActions.isNotEmpty)
                            AppsActionMenu(actions: menuActions),
                        ];
                        final bottom = buildDefaultPullToRefreshBottom(
                          context,
                          controller,
                        );
                        return switch (widget.category) {
                          final category? => SliverAppBar.mediumFlexible(
                            leading: AppBarBackButton(
                              onPressed: () => Navigator.pop(context),
                            ),
                            title: Text(category.name),
                            actions: appBarActions,
                            bottom: bottom,
                          ),
                          null => AnimatedHomeAppBar(
                            actions: appBarActions,
                            bottom: bottom,
                          ),
                        };
                      },
                    ),
                    if (isHardFailure)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: AppsErrorStateView(
                          message: appsState.error?.message,
                          onRetry: () => context.read<AppsBloc>().add(
                            AppsStarted(categorySlug: appsState.categorySlug),
                          ),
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
                                        ? "Приложения"
                                        : "Приложения · ${appsState.totalCount}",
                                    style: typescaleTheme.titleMediumEmphasized
                                        .toTextStyle(
                                          color: colorTheme.onSurface,
                                        ),
                                  ),
                                ),
                                if (widget.onCategoriesPressed
                                    case final onCategoriesPressed?)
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
                                      onPressed: onCategoriesPressed,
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
                                          Text("Категории"),
                                          ChevronForwardIcon(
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
                        if (appsState.categories.isNotEmpty)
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
                                    label: "Все",
                                    selected: appsState.categorySlug == null,
                                    onPressed: () =>
                                        context.read<AppsBloc>().add(
                                          const AppsCategoryChanged(
                                            categorySlug: null,
                                          ),
                                        ),
                                  ),
                                  for (final category
                                      in appsState.categories) ...[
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
                            child: AppsInlineErrorBanner(
                              message:
                                  appsState.error?.message ??
                                  "Не удалось обновить список приложений.",
                              onRetry: () => context.read<AppsBloc>().add(
                                const AppsRefreshed(),
                              ),
                            ),
                          ),
                        ),
                      if (appsState.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: AppsEmptyStateView(
                            onResetFilter:
                                widget.category == null &&
                                    appsState.categorySlug != null
                                ? () => context.read<AppsBloc>().add(
                                    const AppsCategoryChanged(
                                      categorySlug: null,
                                    ),
                                  )
                                : null,
                          ),
                        )
                      else if (isInitialLoading)
                        SliverSkeletonizer(
                          enabled: true,
                          child: _buildSkeletonList(
                            padding,
                            colorTheme,
                            shapeTheme,
                          ),
                        )
                      else ...[
                        ListenableBuilder(
                          listenable: controller,
                          builder: (context, _) => SliverSkeletonizer(
                            enabled:
                                appsState.isRefreshing ||
                                controller.isRefreshing,
                            child: _buildRealList(
                              context,
                              state: appsState,
                              padding: padding,
                              colorTheme: colorTheme,
                              shapeTheme: shapeTheme,
                            ),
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
                            child: AppsPaginationFooter(
                              isLoadingMore: appsState.isLoadingMore,
                              hasError: appsState.paginationError != null,
                              errorMessage: appsState.paginationError?.message,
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
    );
  }
}
