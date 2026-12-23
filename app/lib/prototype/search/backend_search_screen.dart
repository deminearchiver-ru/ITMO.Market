import 'package:app/prototype/blocs/blocs.dart';
import 'package:app/flutter.dart';
import 'package:app/prototype/models/models.dart';
import 'package:app/prototype/app_detail/app_detail.dart';
import 'package:app/prototype/search/search_widgets.dart';
import 'package:app/prototype/shared/shared.dart';
import 'package:app/prototype/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class const BackendAppSearchScreen({super.key, final AppCategory? category})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => BlocProvider<AppSearchBloc>(
    create: (context) => AppSearchBloc(
      appRepository: context.read<AppRepository>(),
      categorySlug: category?.slug,
    ),
    child: _BackendAppSearchView(category: category),
  );
}

class const _BackendAppSearchView({final AppCategory? category})
    extends StatefulWidget {
  @override
  State<_BackendAppSearchView> createState() => _BackendAppSearchViewState();
}

class _BackendAppSearchViewState extends State<_BackendAppSearchView> {
  final _searchController = TextEditingController();
  String _inputText = "";

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() => _inputText = value);
    final bloc = context.read<AppSearchBloc>();
    if (value.trim().isEmpty) {
      bloc.add(const AppSearchCleared());
    } else {
      bloc.add(AppSearchQueryChanged(query: value));
    }
  }

  void _submitQuery(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _clearQuery();
      return;
    }
    _searchController
      ..text = trimmed
      ..selection = TextSelection.collapsed(offset: trimmed.length);
    setState(() => _inputText = trimmed);
    context.read<AppSearchBloc>().add(AppSearchSubmitted(query: trimmed));
  }

  void _clearQuery() {
    _searchController.clear();
    setState(() => _inputText = "");
    context.read<AppSearchBloc>().add(const AppSearchCleared());
  }

  bool _onScrollNotification(
    ScrollNotification notification,
    AppSearchState state,
  ) {
    if (state.status == .success &&
        !state.isLoadingMore &&
        state.hasMore &&
        state.paginationError == null &&
        notification.metrics.pixels >=
            notification.metrics.maxScrollExtent - 160.0) {
      context.read<AppSearchBloc>().add(const AppSearchNextPageRequested());
    }
    return false;
  }

  void _openAppDetail(AppInfo app) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => AppDetailScreen(backendApp: app)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final searchState = context.watch<AppSearchBloc>().state;
    final categoriesState = context.watch<CategoriesCubit>().state;

    return BlocListener<AppSearchBloc, AppSearchState>(
      listenWhen: (previous, current) =>
          previous.results != current.results && current.results.isNotEmpty,
      listener: (context, state) {
        context.read<AppInstallBloc>().add(
          AppInstallPackagesSynced(
            packageNames: [for (final app in state.results) app.packageName],
          ),
        );
      },
      child: Scaffold(
        backgroundColor: colorTheme.surfaceContainerLow,
        body: Flex.vertical(
          crossAxisAlignment: .stretch,
          children: [
            SearchBarHeader(
              controller: _searchController,
              hintText: switch (widget.category) {
                final category? => "Search in ${category.name}",
                null => "Search apps",
              },
              showClearButton: _inputText.isNotEmpty,
              onChanged: _onQueryChanged,
              onSubmitted: _submitQuery,
              onClear: _clearQuery,
              trailingMenu: ActionMenu(
                actions: [
                  serverUrlMenuAction(context),
                  switchDataSourceMenuAction(context),
                ],
              ),
            ),
            Flexible.tight(
              child: switch (searchState.status) {
                .failure => ErrorStateView(
                  message: searchState.error?.message,
                  onRetry: () => context.read<AppSearchBloc>().add(
                    const AppSearchRetried(),
                  ),
                ),
                .loading => const SearchSkeletonView(),
                .initial =>
                  searchState.recentQueries.isEmpty
                      ? SearchPromptEmptyView(
                          message: switch (widget.category) {
                            final category? =>
                              "Search in ${category.name} by name, "
                                  "developer, or description.",
                            null =>
                              "Search apps by name, developer, or description.",
                          },
                        )
                      : RecentSearchesView(
                          recentQueries: searchState.recentQueries,
                          onSelectQuery: _submitQuery,
                          onRemoveQuery: (query) => context
                              .read<AppSearchBloc>()
                              .add(AppSearchRecentQueryRemoved(query: query)),
                          onClearAll: () => context.read<AppSearchBloc>().add(
                            const AppSearchRecentQueriesCleared(),
                          ),
                        ),
                .success when searchState.isEmpty => SearchPromptEmptyView(
                  message: 'No apps found for "${searchState.query}".',
                ),
                .success => NotificationListener<ScrollNotification>(
                  onNotification: (notification) =>
                      _onScrollNotification(notification, searchState),
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: .fromLTRB(
                            padding.left + 16.0,
                            8.0,
                            padding.right + 16.0,
                            8.0,
                          ),
                          child: Text(
                            searchState.totalCount == 1
                                ? "1 result"
                                : "${searchState.totalCount} results",
                            style: typescaleTheme.titleSmall.toTextStyle(
                              color: colorTheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: .fromLTRB(
                          padding.left + 8.0,
                          0.0,
                          padding.right + 8.0,
                          0.0,
                        ),
                        sliver: SliverList.separated(
                          itemCount: searchState.results.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 2.0),
                          itemBuilder: (context, index) {
                            final app = searchState.results[index];
                            final categoryName =
                                categoriesState
                                    .categoryById(app.categoryId)
                                    ?.name ??
                                widget.category?.name ??
                                "";
                            return BackendAppListItem(
                              key: ValueKey(app.id),
                              app: app,
                              categoryName: categoryName,
                              isFirst: index == 0,
                              isLast: index == searchState.results.length - 1,
                              onTap: () => _openAppDetail(app),
                            );
                          },
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: .fromLTRB(
                            padding.left,
                            0.0,
                            padding.right,
                            8.0 + padding.bottom,
                          ),
                          child: PaginationFooter(
                            isLoadingMore: searchState.isLoadingMore,
                            hasError: searchState.paginationError != null,
                            errorMessage: searchState.paginationError?.message,
                            hasMore: searchState.hasMore,
                            onLoadMore: () => context.read<AppSearchBloc>().add(
                              const AppSearchNextPageRequested(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}
