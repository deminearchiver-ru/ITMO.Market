import 'dart:async';

import 'package:app/flutter.dart';
import 'package:app/prototype/app_detail/app_detail.dart';
import 'package:app/prototype/categories/categories.dart';
import 'package:app/prototype/config/config.dart';
import 'package:app/prototype/poc/poc.dart';
import 'package:app/prototype/search/search.dart';
import 'package:app/prototype/shared/shared.dart';
import 'package:skeletonizer/skeletonizer.dart';

class PocStoreScreen extends StatefulWidget {
  const new({super.key, this.category});

  final PrototypeCategory? category;

  @override
  State<PocStoreScreen> createState() => _PocStoreScreenState();
}

class _PocStoreScreenState extends State<PocStoreScreen> {
  static const _pageSize = 6;

  ScreenState _screenState = .content;
  String? _selectedCategorySlug;
  int _appBarRestartCount = 0;
  int _loadedCount = _pageSize;
  bool _isLoadingMore = false;
  Timer? _paginationTimer;

  @override
  void dispose() {
    _paginationTimer?.cancel();
    super.dispose();
  }

  PrototypeCategory? get _activeCategory =>
      widget.category ??
      switch (_selectedCategorySlug) {
        final slug? => pocCategoryBySlug(slug),
        null => null,
      };

  List<PrototypeAppItem> get _allMatchingApps => switch (_activeCategory) {
    final category? =>
      pocApps.where((app) => app.categoryId == category.id).toList(),
    null => pocApps,
  };

  List<PrototypeAppItem> get _pagedApps {
    final all = _allMatchingApps;
    if (_screenState == .empty) return const [];
    return all.take(_loadedCount).toList();
  }

  bool get _hasMore =>
      _screenState != .empty && _loadedCount < _allMatchingApps.length;

  void _selectCategorySlug(String? slug) {
    if (_selectedCategorySlug == slug) return;
    _paginationTimer?.cancel();
    setState(() {
      _selectedCategorySlug = slug;
      _loadedCount = _pageSize;
      _isLoadingMore = false;
      if (_screenState == .paginationError) {
        _screenState = .content;
      }
    });
  }

  void _loadNextPage() {
    if (_isLoadingMore || !_hasMore || _screenState == .loading) return;
    _paginationTimer?.cancel();
    setState(() {
      _isLoadingMore = true;
      if (_screenState == .paginationError) {
        _screenState = .content;
      }
    });
    _paginationTimer = Timer(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() {
        _loadedCount = (_loadedCount + _pageSize).clamp(
          0,
          _allMatchingApps.length,
        );
        _isLoadingMore = false;
      });
    });
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (_screenState == .content &&
        !_isLoadingMore &&
        _hasMore &&
        notification.metrics.pixels >=
            notification.metrics.maxScrollExtent - 160.0) {
      _loadNextPage();
    }
    return false;
  }

  Future<void> _onRefresh() async {
    _paginationTimer?.cancel();
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {
        _screenState = .content;
        _loadedCount = _pageSize;
        _isLoadingMore = false;
      });
    }
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AppSearchScreen(category: _activeCategory),
      ),
    );
  }

  void _openCategories() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const CategoriesScreen()));
  }

  void _openAppDetail(PrototypeAppItem app) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => AppDetailScreen(app: app)));
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final allApps = _allMatchingApps;
    final apps = _screenState == .loading ? allApps : _pagedApps;
    final totalCount = _screenState == .empty ? 0 : allApps.length;
    final hasPaginationError = _screenState == .paginationError;

    final Widget list = SliverPadding(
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
                return PocAppListItem(
                  key: ValueKey(app.id),
                  app: app,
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

    return Scaffold(
      body: Padding(
        padding: .fromLTRB(0.0, 0.0, 0.0, padding.bottom + 8.0),
        child: DefaultPullToRefresh(
          onRefresh: _onRefresh,
          builder: (context, controller) =>
              NotificationListener<ScrollNotification>(
                onNotification: _onScrollNotification,
                child: CustomScrollView(
                  physics: AlwaysScrollableScrollPhysics(
                    parent: controller.createScrollPhysics(),
                  ),
                  slivers: [
                    ListenableBuilder(
                      listenable: controller,
                      builder: (context, _) {
                        final appBarActions = <Widget>[
                          SearchButton(onPressed: _openSearch),
                          ScreenStateMenu(
                            current: _screenState,
                            states: const [
                              .content,
                              .loading,
                              .empty,
                              .paginationError,
                              .error,
                            ],
                            extraActions: [
                              if (widget.category == null)
                                (
                                  label: "Restart app bar animation",
                                  icon: MaterialSymbols.replay_rounded,
                                  onPressed: () =>
                                      setState(() => _appBarRestartCount += 1),
                                ),
                              switchDataSourceMenuAction(context),
                            ],
                            onChanged: (state) {
                              _paginationTimer?.cancel();
                              setState(() {
                                _screenState = state;
                                _isLoadingMore = false;
                                if (state == .paginationError) {
                                  _loadedCount = _pageSize;
                                }
                              });
                            },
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
                    ...switch (_screenState) {
                      .error => [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: ErrorStateView(
                            onRetry: () =>
                                setState(() => _screenState = .content),
                          ),
                        ),
                      ],
                      .content || .loading || .empty || .paginationError => [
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
                                      _screenState == .loading
                                          ? "Apps"
                                          : "Apps · $totalCount",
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
                                    selected: _selectedCategorySlug == null,
                                    onPressed: () => _selectCategorySlug(null),
                                  ),
                                  for (final category in pocCategories) ...[
                                    const SizedBox(width: 8.0),
                                    CategoryFilterChip(
                                      label: category.name,
                                      selected:
                                          _selectedCategorySlug ==
                                          category.slug,
                                      onPressed: () =>
                                          _selectCategorySlug(category.slug),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                        if (apps.isEmpty && _screenState != .loading)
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
                        else ...[
                          ListenableBuilder(
                            listenable: controller,
                            builder: (context, _) => SliverSkeletonizer(
                              enabled:
                                  _screenState == .loading ||
                                  controller.isRefreshing,
                              child: list,
                            ),
                          ),
                          if (_screenState != .loading)
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: .fromLTRB(
                                  padding.left,
                                  0.0,
                                  padding.right,
                                  0.0,
                                ),
                                child: PaginationFooter(
                                  isLoadingMore: _isLoadingMore,
                                  hasError: hasPaginationError,
                                  hasMore: _hasMore,
                                  onLoadMore: _loadNextPage,
                                ),
                              ),
                            ),
                        ],
                      ],
                    },
                  ],
                ),
              ),
        ),
      ),
    );
  }
}
