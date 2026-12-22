import 'dart:async';

import 'package:app/flutter.dart';
import 'package:app/prototype/app_detail/app_detail.dart';
import 'package:app/prototype/poc/poc.dart';
import 'package:app/prototype/search/search_widgets.dart';
import 'package:app/prototype/shared/shared.dart';

class PocAppSearchScreen extends StatefulWidget {
  const new({super.key, this.category});

  final PrototypeCategory? category;

  @override
  State<PocAppSearchScreen> createState() => _PocAppSearchScreenState();
}

class _PocAppSearchScreenState extends State<PocAppSearchScreen> {
  static const _pageSize = 5;
  static const _maximumRecentQueries = 10;

  final _searchController = TextEditingController();
  String _inputText = "";
  String _committedQuery = "";
  late List<String> _recentQueries;
  ScreenState _screenState = .content;
  bool _isSearching = false;
  int _loadedCount = _pageSize;
  bool _isLoadingMore = false;
  Timer? _debounceTimer;
  Timer? _paginationTimer;

  @override
  void initState() {
    super.initState();
    _recentQueries = switch (widget.category) {
      final category? =>
        pocApps
            .where((app) => app.categoryId == category.id)
            .map((app) => app.name)
            .take(2)
            .toList(),
      null => ["ITMO", "Finance", "Maps"],
    };
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _paginationTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  List<PrototypeAppItem> get _scopedApps => switch (widget.category) {
    final category? =>
      pocApps.where((app) => app.categoryId == category.id).toList(),
    null => pocApps,
  };

  List<PrototypeAppItem> get _allResults {
    final q = _committedQuery.trim().toLowerCase();
    if (q.isEmpty || _screenState == .empty) return const [];
    return _scopedApps.where((app) {
      final category = pocCategoryById(app.categoryId);
      return app.name.toLowerCase().contains(q) ||
          app.developer.toLowerCase().contains(q) ||
          app.packageName.toLowerCase().contains(q) ||
          app.shortDescription.toLowerCase().contains(q) ||
          app.fullDescription.toLowerCase().contains(q) ||
          category.name.toLowerCase().contains(q);
    }).toList();
  }

  List<PrototypeAppItem> get _pagedResults =>
      _allResults.take(_loadedCount).toList();

  bool get _hasMore => _loadedCount < _allResults.length;

  void _recordRecentQuery(String query) {
    final normalized = query.toLowerCase();
    final updated = <String>[
      query,
      for (final item in _recentQueries)
        if (item.toLowerCase() != normalized) item,
    ];
    _recentQueries = updated.length > _maximumRecentQueries
        ? updated.sublist(0, _maximumRecentQueries)
        : updated;
  }

  void _onQueryChanged(String value) {
    _debounceTimer?.cancel();
    _paginationTimer?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _inputText = value;
        _committedQuery = "";
        _isSearching = false;
        _isLoadingMore = false;
        _loadedCount = _pageSize;
        if (_screenState == .paginationError) {
          _screenState = .content;
        }
      });
      return;
    }

    setState(() {
      _inputText = value;
      _isSearching = true;
      _isLoadingMore = false;
    });
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        _committedQuery = trimmed;
        _loadedCount = _pageSize;
        _isSearching = false;
      });
    });
  }

  void _submitQuery(String value) {
    _debounceTimer?.cancel();
    _paginationTimer?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _clearQuery();
      return;
    }
    _searchController
      ..text = trimmed
      ..selection = TextSelection.collapsed(offset: trimmed.length);
    setState(() {
      _inputText = trimmed;
      _committedQuery = trimmed;
      _loadedCount = _pageSize;
      _isSearching = false;
      _isLoadingMore = false;
      if (_screenState == .error || _screenState == .paginationError) {
        _screenState = .content;
      }
      _recordRecentQuery(trimmed);
    });
  }

  void _clearQuery() {
    _debounceTimer?.cancel();
    _paginationTimer?.cancel();
    _searchController.clear();
    setState(() {
      _inputText = "";
      _committedQuery = "";
      _loadedCount = _pageSize;
      _isSearching = false;
      _isLoadingMore = false;
      if (_screenState == .paginationError) {
        _screenState = .content;
      }
    });
  }

  void _removeRecentQuery(String query) {
    setState(() {
      _recentQueries = [
        for (final item in _recentQueries)
          if (item != query) item,
      ];
    });
  }

  void _clearRecentQueries() {
    setState(() => _recentQueries = const []);
  }

  void _loadNextPage() {
    if (_isLoadingMore || !_hasMore) return;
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
        _loadedCount = (_loadedCount + _pageSize).clamp(0, _allResults.length);
        _isLoadingMore = false;
      });
    });
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (_screenState == .content &&
        !_isSearching &&
        !_isLoadingMore &&
        _hasMore &&
        notification.metrics.pixels >=
            notification.metrics.maxScrollExtent - 160.0) {
      _loadNextPage();
    }
    return false;
  }

  void _openAppDetail(PrototypeAppItem app) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => AppDetailScreen(app: app)));
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final trimmedQuery = _committedQuery.trim();
    final hasQuery = _inputText.trim().isNotEmpty;
    final allResults = _allResults;
    final results = _pagedResults;
    final isLoading = _screenState == .loading || _isSearching;

    return Scaffold(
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
            trailingMenu: ScreenStateMenu(
              current: _screenState,
              states: const [
                .content,
                .loading,
                .empty,
                .paginationError,
                .error,
              ],
              extraActions: [switchDataSourceMenuAction(context)],
              onChanged: (state) {
                _debounceTimer?.cancel();
                _paginationTimer?.cancel();
                setState(() {
                  _screenState = state;
                  _isSearching = false;
                  _isLoadingMore = false;
                  if (state == .paginationError) {
                    _loadedCount = _pageSize;
                  }
                });
              },
            ),
          ),
          Flexible.tight(
            child: switch (_screenState) {
              .error => ErrorStateView(
                onRetry: () {
                  setState(() => _screenState = .content);
                  if (trimmedQuery.isNotEmpty) {
                    _submitQuery(trimmedQuery);
                  }
                },
              ),
              _ when isLoading => const SearchSkeletonView(),
              _ when !hasQuery =>
                _recentQueries.isEmpty || _screenState == .empty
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
                        recentQueries: _recentQueries,
                        onSelectQuery: _submitQuery,
                        onRemoveQuery: _removeRecentQuery,
                        onClearAll: _clearRecentQueries,
                      ),
              _ when results.isEmpty => SearchPromptEmptyView(
                message: 'No apps found for "$trimmedQuery".',
              ),
              _ => NotificationListener<ScrollNotification>(
                onNotification: _onScrollNotification,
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
                          allResults.length == 1
                              ? "1 result"
                              : "${allResults.length} results",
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
                        itemCount: results.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 2.0),
                        itemBuilder: (context, index) {
                          final app = results[index];
                          return PocAppListItem(
                            key: ValueKey(app.id),
                            app: app,
                            isFirst: index == 0,
                            isLast: index == results.length - 1,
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
                          isLoadingMore: _isLoadingMore,
                          hasError: _screenState == .paginationError,
                          hasMore: _hasMore,
                          onLoadMore: _loadNextPage,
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
    );
  }
}
