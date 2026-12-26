import 'package:app/data/data.dart';
import 'package:app/features/install/install.dart';
import 'package:app/features/search/bloc/app_search_bloc.dart';
import 'package:app/features/search/presentation/search_widgets.dart';
import 'package:app/flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

String _formatResultCount(int count) {
  final abs = count.abs();
  final mod100 = abs % 100;
  if (mod100 >= 11 && mod100 <= 19) return "$count результатов";
  return switch (abs % 10) {
    1 => "$count результат",
    2 || 3 || 4 => "$count результата",
    _ => "$count результатов",
  };
}

/// Server-backed semantic vector application search screen matching the
/// prototype's expanded search view design.
class const AppSearchPage({
  super.key,
  final AppCategory? category,
  final ValueChanged<AppInfo>? onAppSelected,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => BlocProvider<AppSearchBloc>(
    create: (context) => AppSearchBloc(
      appRepository: context.read<AppRepository>(),
      categoryRepository: context.read<CategoryRepository>(),
      categorySlug: category?.slug,
    ),
    child: _AppSearchView(category: category, onAppSelected: onAppSelected),
  );
}

class const _AppSearchView({
  final AppCategory? category,
  final ValueChanged<AppInfo>? onAppSelected,
}) extends StatefulWidget {
  @override
  State<_AppSearchView> createState() => _AppSearchViewState();
}

class _AppSearchViewState extends State<_AppSearchView> {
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

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final searchState = context.watch<AppSearchBloc>().state;
    final appRepository = context.read<AppRepository>();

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
                final category? => "Поиск в «${category.name}»",
                null => "Поиск приложений",
              },
              showClearButton: _inputText.isNotEmpty,
              onChanged: _onQueryChanged,
              onSubmitted: _submitQuery,
              onClear: _clearQuery,
            ),
            Flexible.tight(
              child: switch (searchState.status) {
                .failure => SearchErrorStateView(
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
                              "Ищите в «${category.name}» по названию, "
                                  "разработчику или описанию.",
                            null =>
                              "Ищите приложения по названию, разработчику "
                                  "или описанию.",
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
                  message:
                      "По запросу «${searchState.query}» ничего не найдено.",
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
                            _formatResultCount(searchState.totalCount),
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
                                searchState
                                    .categoryById(app.categoryId)
                                    ?.name ??
                                widget.category?.name ??
                                "";
                            return SearchResultListItem(
                              key: ValueKey(app.id),
                              app: app,
                              categoryName: categoryName,
                              iconUri: appRepository.getIconUri(app.id),
                              isFirst: index == 0,
                              isLast: index == searchState.results.length - 1,
                              onTap: () => widget.onAppSelected?.call(app),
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
                          child: SearchPaginationFooter(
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
