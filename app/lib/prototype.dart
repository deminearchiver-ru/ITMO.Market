import 'dart:async';

import 'package:material_ui/material_ui.dart';

void main() => runApp(const PrototypeApp());

class PrototypeApp extends StatefulWidget {
  const new({super.key});

  @override
  State<PrototypeApp> createState() => _PrototypeAppState();
}

class _PrototypeAppState extends State<PrototypeApp> {
  final _installStore = _InstallStore();

  @override
  void dispose() {
    _installStore.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _InstallStoreScope(
    notifier: _installStore,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "ITMO.Market",
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0277FF)),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0277FF),
          brightness: .dark,
        ),
      ),
      home: const OnboardingScreen(),
    ),
  );
}

// ---------------------------------------------------------------------------
// Simple data models (mirrors server/src/main.py) & static prototype data
// ---------------------------------------------------------------------------

class const _Category({
  required final int id,
  required final String name,
  required final String slug,
  required final IconData icon,
});

class const _AppItem({
  required final int id,
  required final String name,
  required final String developer,
  required final String categorySlug,
  required final String shortDescription,
  required final String fullDescription,
  required final int ageRating,
  required final String versionName,
  required final int sizeKb,
  required final int screenshotCount,
  required final Color color,
  required final IconData icon,
});

const _categories = <_Category>[
  _Category(
    id: 1,
    name: "Finance",
    slug: "finance",
    icon: Icons.account_balance_wallet_outlined,
  ),
  _Category(
    id: 2,
    name: "Tools",
    slug: "tools",
    icon: Icons.build_outlined,
  ),
  _Category(
    id: 3,
    name: "Games",
    slug: "games",
    icon: Icons.sports_esports_outlined,
  ),
  _Category(
    id: 4,
    name: "Government",
    slug: "government",
    icon: Icons.account_balance_outlined,
  ),
  _Category(
    id: 5,
    name: "Transport",
    slug: "transport",
    icon: Icons.directions_transit_outlined,
  ),
];

const _apps = <_AppItem>[
  _AppItem(
    id: 1,
    name: "PayFlow",
    developer: "PayFlow LLC",
    categorySlug: "finance",
    shortDescription: "Instant transfers, cards, and spending insights.",
    fullDescription:
        "Manage everyday payments, virtual cards, and monthly budgets in one place. "
        "Track expenses by category, split bills with friends, and receive real-time "
        "notifications for every transaction.",
    ageRating: 6,
    versionName: "4.2.0",
    sizeKb: 48200,
    screenshotCount: 4,
    color: Color(0xFF0F766E),
    icon: Icons.credit_card,
  ),
  _AppItem(
    id: 2,
    name: "CoinVault",
    developer: "Nordic FinTech",
    categorySlug: "finance",
    shortDescription: "Savings goals and currency converter.",
    fullDescription:
        "Set automatic savings targets, monitor exchange rates, and plan recurring "
        "payments with a clean, distraction-free interface.",
    ageRating: 12,
    versionName: "2.8.1",
    sizeKb: 31500,
    screenshotCount: 3,
    color: Color(0xFFB45309),
    icon: Icons.savings,
  ),
  _AppItem(
    id: 3,
    name: "ITMO.Campus",
    developer: "ITMO University",
    categorySlug: "tools",
    shortDescription: "Schedule, campus map, and digital student ID.",
    fullDescription:
        "Everything needed for campus life: up-to-date class timetables, building "
        "navigation, exam grades, and quick digital pass access.",
    ageRating: 0,
    versionName: "3.5.0",
    sizeKb: 26400,
    screenshotCount: 4,
    color: Color(0xFF1D4ED8),
    icon: Icons.school,
  ),
  _AppItem(
    id: 4,
    name: "QuickScan",
    developer: "ToolBox Studio",
    categorySlug: "tools",
    shortDescription: "Fast QR, barcode, and document scanner.",
    fullDescription:
        "Scan QR codes, Wi-Fi credentials, and paper documents directly to PDF. "
        "Works completely offline with automatic edge detection.",
    ageRating: 0,
    versionName: "1.9.4",
    sizeKb: 14800,
    screenshotCount: 3,
    color: Color(0xFF4338CA),
    icon: Icons.qr_code_scanner,
  ),
  _AppItem(
    id: 5,
    name: "Pixel Quest",
    developer: "PixelForge Games",
    categorySlug: "games",
    shortDescription: "Turn-based dungeon crawler with procedural floors.",
    fullDescription:
        "Explore randomly generated dungeons, collect relics, and master tactical "
        "turn-based combat across dozens of hand-crafted biomes.",
    ageRating: 12,
    versionName: "1.4.2",
    sizeKb: 89300,
    screenshotCount: 5,
    color: Color(0xFF7E22CE),
    icon: Icons.castle,
  ),
  _AppItem(
    id: 6,
    name: "Block 2048",
    developer: "SimplePlay",
    categorySlug: "games",
    shortDescription: "Minimalist number puzzle with daily boards.",
    fullDescription:
        "Slide matching tiles to reach 2048 and beyond. Includes undo support, "
        "daily leaderboards, and multiple grid sizes.",
    ageRating: 0,
    versionName: "2.1.0",
    sizeKb: 12100,
    screenshotCount: 3,
    color: Color(0xFFC2410C),
    icon: Icons.grid_view_rounded,
  ),
  _AppItem(
    id: 7,
    name: "CivicHub",
    developer: "Digital Services Agency",
    categorySlug: "government",
    shortDescription: "Digital documents, appointments, and public forms.",
    fullDescription:
        "Book municipal appointments, store verified digital certificates, and track "
        "application statuses securely from your phone.",
    ageRating: 6,
    versionName: "6.0.3",
    sizeKb: 54700,
    screenshotCount: 4,
    color: Color(0xFF0066CC),
    icon: Icons.verified_user,
  ),
  _AppItem(
    id: 8,
    name: "TaxBuddy",
    developer: "Public Finance Lab",
    categorySlug: "government",
    shortDescription: "Simple receipts and self-employed tax reminders.",
    fullDescription:
        "Issue digital receipts in seconds, view annual income summaries, and get "
        "timely reminders before filing deadlines.",
    ageRating: 16,
    versionName: "2.3.0",
    sizeKb: 22900,
    screenshotCount: 3,
    color: Color(0xFF0369A1),
    icon: Icons.receipt_long,
  ),
  _AppItem(
    id: 9,
    name: "CityRoute",
    developer: "MetroMaps Inc.",
    categorySlug: "transport",
    shortDescription: "Live transit arrivals, offline maps, and routing.",
    fullDescription:
        "Plan bus, metro, and walking trips with real-time arrival estimates. "
        "Download city maps for reliable offline navigation anywhere.",
    ageRating: 0,
    versionName: "5.1.2",
    sizeKb: 63400,
    screenshotCount: 4,
    color: Color(0xFF15803D),
    icon: Icons.map,
  ),
  _AppItem(
    id: 10,
    name: "RailPass",
    developer: "Transit Tickets Corp.",
    categorySlug: "transport",
    shortDescription: "Train timetables, seat maps, and mobile tickets.",
    fullDescription:
        "Search suburban and intercity rail routes, pick seats on interactive car "
        "diagrams, and keep boarding passes ready offline.",
    ageRating: 8,
    versionName: "3.0.7",
    sizeKb: 37600,
    screenshotCount: 3,
    color: Color(0xFFB91C1C),
    icon: Icons.train,
  ),
];

_Category _categoryBySlug(String slug) => _categories.firstWhere(
  (category) => category.slug == slug,
  orElse: () => _categories.first,
);

int _appCountForCategory(String slug) =>
    _apps.where((app) => app.categorySlug == slug).length;

List<_AppItem> _similarAppsFor(_AppItem current) {
  final sameCategory = _apps.where(
    (app) => app.id != current.id && app.categorySlug == current.categorySlug,
  );
  final others = _apps.where(
    (app) => app.id != current.id && app.categorySlug != current.categorySlug,
  );
  return [...sameCategory, ...others].take(5).toList();
}

// ---------------------------------------------------------------------------
// Shared in-memory UI state for Download / Cancel / Install / Open / Uninstall
// ---------------------------------------------------------------------------

enum _InstallStatus { notInstalled, downloading, downloaded, installed }

class _InstallStore extends ChangeNotifier {
  final Map<int, _InstallStatus> _statuses = {};
  final Map<int, Timer> _timers = {};

  _InstallStatus statusOf(int appId) => _statuses[appId] ?? .notInstalled;

  void startDownload(int appId) {
    _timers[appId]?.cancel();
    _statuses[appId] = .downloading;
    notifyListeners();
    _timers[appId] = Timer(const Duration(seconds: 3), () {
      _timers.remove(appId);
      if (_statuses[appId] == .downloading) {
        _statuses[appId] = .downloaded;
        notifyListeners();
      }
    });
  }

  void cancelDownload(int appId) {
    _timers.remove(appId)?.cancel();
    _statuses[appId] = .notInstalled;
    notifyListeners();
  }

  void install(int appId) {
    _timers.remove(appId)?.cancel();
    _statuses[appId] = .installed;
    notifyListeners();
  }

  void uninstall(int appId) {
    _timers.remove(appId)?.cancel();
    _statuses[appId] = .notInstalled;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    super.dispose();
  }
}

class _InstallStoreScope extends InheritedNotifier<_InstallStore> {
  const new({required super.notifier, required super.child});

  static _InstallStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InstallStoreScope>()!.notifier!;
}

// ---------------------------------------------------------------------------
// Shared screen-state helpers (Content / Loading / Error)
// ---------------------------------------------------------------------------

enum _ScreenState { content, loading, error }

class _ScreenStateMenu extends StatelessWidget {
  const new({required this.current, required this.onChanged});

  final _ScreenState current;
  final ValueChanged<_ScreenState> onChanged;

  @override
  Widget build(BuildContext context) => PopupMenuButton<_ScreenState>(
    tooltip: "Preview screen state",
    icon: const Icon(Icons.tune),
    initialValue: current,
    onSelected: onChanged,
    itemBuilder: (context) => const [
      PopupMenuItem(value: .content, child: Text("State: Content")),
      PopupMenuItem(value: .loading, child: Text("State: Loading")),
      PopupMenuItem(value: .error, child: Text("State: Error")),
    ],
  );
}

class _LoadingStateView extends StatelessWidget {
  const new({this.label = "Loading..."});

  final String label;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: .min,
      spacing: 16.0,
      children: [
        const CircularProgressIndicator(),
        Text(label),
      ],
    ),
  );
}

class _ErrorStateView extends StatelessWidget {
  const new({
    required this.onRetry,
    this.message = "Something went wrong. Please try again.",
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const .all(24.0),
        child: Column(
          mainAxisSize: .min,
          spacing: 12.0,
          children: [
            Icon(Icons.error_outline, size: 48.0, color: colorScheme.error),
            Text(
              "Failed to load data",
              style: textTheme.titleMedium,
              textAlign: .center,
            ),
            Text(
              message,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: .center,
            ),
            const SizedBox(height: 4.0),
            FilledButton.tonal(
              onPressed: onRetry,
              child: const Text("Retry"),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 1. Onboarding Screen
// ---------------------------------------------------------------------------

class OnboardingScreen extends StatelessWidget {
  const new({super.key});

  void _openStore(BuildContext context) {
    unawaited(
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const StoreScreen()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const .all(24.0),
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              const Spacer(),
              Center(
                child: Container(
                  width: 96.0,
                  height: 96.0,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: .circular(28.0),
                  ),
                  child: Icon(
                    Icons.storefront_rounded,
                    size: 52.0,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: 24.0),
              Text(
                "Welcome to ITMO.Market",
                style: textTheme.headlineMedium?.copyWith(fontWeight: .bold),
                textAlign: .center,
              ),
              const SizedBox(height: 12.0),
              Text(
                "Discover, download, and manage Android apps across Finance, "
                "Tools, Games, Government, and Transport.",
                style: textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: .center,
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => _openStore(context),
                child: const Padding(
                  padding: .symmetric(vertical: 12.0),
                  child: Text("Explore Apps"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. App Showcase Screen (all apps or filtered by category)
// ---------------------------------------------------------------------------

class StoreScreen extends StatefulWidget {
  const new({super.key, this.category});

  final _Category? category;

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  _ScreenState _screenState = .content;
  String _searchQuery = "";

  List<_AppItem> get _filteredApps => _apps.where((app) {
    if (widget.category case final category?
        when app.categorySlug != category.slug) {
      return false;
    }
    if (_searchQuery.trim().isEmpty) return true;
    final q = _searchQuery.trim().toLowerCase();
    return app.name.toLowerCase().contains(q) ||
        app.shortDescription.toLowerCase().contains(q);
  }).toList();

  Future<void> _onRefresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (mounted) {
      setState(() => _screenState = .content);
    }
  }

  void _openCategories() {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const CategoriesScreen()),
      ),
    );
  }

  void _openAppDetail(_AppItem app) {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => AppDetailScreen(app: app)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final apps = _filteredApps;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category?.name ?? "ITMO.Market"),
        actions: [
          if (widget.category == null)
            TextButton.icon(
              onPressed: _openCategories,
              icon: const Icon(Icons.category_outlined),
              label: const Text("Categories"),
            ),
          _ScreenStateMenu(
            current: _screenState,
            onChanged: (state) => setState(() => _screenState = state),
          ),
        ],
      ),
      body: switch (_screenState) {
        .loading => const _LoadingStateView(label: "Loading apps..."),
        .error => _ErrorStateView(
          onRetry: () => setState(() => _screenState = .content),
        ),
        .content => RefreshIndicator(
          onRefresh: _onRefresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const .fromLTRB(16.0, 8.0, 16.0, 8.0),
                  child: SearchBar(
                    hintText: "Search apps",
                    leading: const Icon(Icons.search),
                    elevation: const WidgetStatePropertyAll(0.0),
                    onChanged: (value) => setState(() => _searchQuery = value),
                  ),
                ),
              ),
              if (apps.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text("No apps found.")),
                )
              else
                SliverPadding(
                  padding: const .fromLTRB(16.0, 4.0, 16.0, 24.0),
                  sliver: SliverList.separated(
                    itemCount: apps.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8.0),
                    itemBuilder: (context, index) {
                      final app = apps[index];
                      return _AppListCard(
                        app: app,
                        onTap: () => _openAppDetail(app),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      },
    );
  }
}

class _AppListCard extends StatelessWidget {
  const new({required this.app, required this.onTap});

  final _AppItem app;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final category = _categoryBySlug(app.categorySlug);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Card.filled(
      clipBehavior: .antiAlias,
      margin: .zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const .all(12.0),
          child: Row(
            spacing: 12.0,
            children: [
              _AppIconTile(app: app, size: 56.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  spacing: 2.0,
                  children: [
                    Text(
                      category.name,
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                      ),
                      maxLines: 1,
                      overflow: .ellipsis,
                    ),
                    Text(
                      app.name,
                      style: textTheme.titleMedium,
                      maxLines: 1,
                      overflow: .ellipsis,
                    ),
                    Text(
                      app.shortDescription,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: .ellipsis,
                    ),
                  ],
                ),
              ),
              _InstallActionButton(app: app, compact: true),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Categories Screen
// ---------------------------------------------------------------------------

class CategoriesScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  _ScreenState _screenState = .content;

  Future<void> _onRefresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (mounted) {
      setState(() => _screenState = .content);
    }
  }

  void _openCategory(_Category category) {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => StoreScreen(category: category),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text("Categories"),
      actions: [
        _ScreenStateMenu(
          current: _screenState,
          onChanged: (state) => setState(() => _screenState = state),
        ),
      ],
    ),
    body: switch (_screenState) {
      .loading => const _LoadingStateView(label: "Loading categories..."),
      .error => _ErrorStateView(
        onRetry: () => setState(() => _screenState = .content),
      ),
      .content => RefreshIndicator(
        onRefresh: _onRefresh,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const .all(16.0),
          itemCount: _categories.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8.0),
          itemBuilder: (context, index) {
            final category = _categories[index];
            final count = _appCountForCategory(category.slug);
            return Card.filled(
              clipBehavior: .antiAlias,
              margin: .zero,
              child: ListTile(
                leading: CircleAvatar(child: Icon(category.icon)),
                title: Text(category.name),
                subtitle: Text(count == 1 ? "1 app" : "$count apps"),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openCategory(category),
              ),
            );
          },
        ),
      ),
    },
  );
}

// ---------------------------------------------------------------------------
// 4. App Detail Screen
// ---------------------------------------------------------------------------

class AppDetailScreen extends StatefulWidget {
  const new({super.key, required this.app});

  final _AppItem app;

  @override
  State<AppDetailScreen> createState() => _AppDetailScreenState();
}

class _AppDetailScreenState extends State<AppDetailScreen> {
  _ScreenState _screenState = .content;

  Future<void> _onRefresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (mounted) {
      setState(() => _screenState = .content);
    }
  }

  void _openScreenshots(int initialIndex) {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => FullscreenScreenshotsScreen(
            app: widget.app,
            initialIndex: initialIndex,
          ),
        ),
      ),
    );
  }

  void _openSimilarApp(_AppItem app) {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => AppDetailScreen(app: app)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final category = _categoryBySlug(app.categorySlug);
    final similarApps = _similarAppsFor(app);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final sizeMb = (app.sizeKb / 1024.0).toStringAsFixed(1);

    return Scaffold(
      appBar: AppBar(
        title: Text(app.name),
        actions: [
          _ScreenStateMenu(
            current: _screenState,
            onChanged: (state) => setState(() => _screenState = state),
          ),
        ],
      ),
      body: switch (_screenState) {
        .loading => const _LoadingStateView(label: "Loading app details..."),
        .error => _ErrorStateView(
          onRetry: () => setState(() => _screenState = .content),
        ),
        .content => RefreshIndicator(
          onRefresh: _onRefresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const .only(bottom: 32.0),
            children: [
              Padding(
                padding: const .fromLTRB(16.0, 12.0, 16.0, 0.0),
                child: Row(
                  crossAxisAlignment: .start,
                  spacing: 16.0,
                  children: [
                    _AppIconTile(app: app, size: 76.0),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: .start,
                        spacing: 4.0,
                        children: [
                          Text(app.name, style: textTheme.headlineSmall),
                          Text(
                            app.developer,
                            style: textTheme.titleSmall?.copyWith(
                              color: colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 4.0),
                          Wrap(
                            spacing: 8.0,
                            runSpacing: 6.0,
                            children: [
                              _MetaBadge(label: category.name),
                              _MetaBadge(label: "${app.ageRating}+"),
                              _MetaBadge(label: "v${app.versionName}"),
                              _MetaBadge(label: "$sizeMb MB"),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const .all(16.0),
                child: _InstallActionButton(app: app, compact: false),
              ),
              Padding(
                padding: const .symmetric(horizontal: 16.0),
                child: Text("Screenshots", style: textTheme.titleMedium),
              ),
              const SizedBox(height: 12.0),
              SizedBox(
                height: 220.0,
                child: ListView.separated(
                  scrollDirection: .horizontal,
                  padding: const .symmetric(horizontal: 16.0),
                  itemCount: app.screenshotCount,
                  separatorBuilder: (_, _) => const SizedBox(width: 12.0),
                  itemBuilder: (context, index) => _ScreenshotPreviewCard(
                    app: app,
                    index: index,
                    onTap: () => _openScreenshots(index),
                  ),
                ),
              ),
              const SizedBox(height: 20.0),
              Padding(
                padding: const .symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: .start,
                  spacing: 8.0,
                  children: [
                    Text("About this app", style: textTheme.titleMedium),
                    Text(
                      app.fullDescription,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24.0),
              Padding(
                padding: const .symmetric(horizontal: 16.0),
                child: Text("Similar apps", style: textTheme.titleMedium),
              ),
              const SizedBox(height: 12.0),
              SizedBox(
                height: 184.0,
                child: ListView.separated(
                  scrollDirection: .horizontal,
                  padding: const .symmetric(horizontal: 16.0),
                  itemCount: similarApps.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12.0),
                  itemBuilder: (context, index) {
                    final similar = similarApps[index];
                    return _SimilarAppCard(
                      app: similar,
                      onTap: () => _openSimilarApp(similar),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      },
    );
  }
}

class _MetaBadge extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: .circular(8.0),
      ),
      child: Padding(
        padding: const .symmetric(horizontal: 8.0, vertical: 4.0),
        child: Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _ScreenshotPreviewCard extends StatelessWidget {
  const new({required this.app, required this.index, required this.onTap});

  final _AppItem app;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SizedBox(
      width: 132.0,
      child: Material(
        color: app.color.withValues(alpha: 0.14),
        borderRadius: .circular(16.0),
        clipBehavior: .antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const .all(12.0),
            child: Column(
              mainAxisAlignment: .center,
              spacing: 8.0,
              children: [
                Icon(app.icon, size: 36.0, color: app.color),
                Text(
                  "Screenshot ${index + 1}",
                  style: textTheme.labelMedium?.copyWith(color: app.color),
                  textAlign: .center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SimilarAppCard extends StatelessWidget {
  const new({required this.app, required this.onTap});

  final _AppItem app;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final category = _categoryBySlug(app.categorySlug);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return SizedBox(
      width: 152.0,
      child: Card.filled(
        clipBehavior: .antiAlias,
        margin: .zero,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const .all(12.0),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                _AppIconTile(app: app, size: 48.0),
                const SizedBox(height: 10.0),
                Text(
                  app.name,
                  style: textTheme.titleSmall,
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
                Text(
                  category.name,
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
                const Spacer(),
                SizedBox(
                  width: .infinity,
                  child: _InstallActionButton(app: app, compact: true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5. Fullscreen Screenshots Screen (horizontal swipe + pinch/button zoom)
// ---------------------------------------------------------------------------

class FullscreenScreenshotsScreen extends StatefulWidget {
  const new({super.key, required this.app, required this.initialIndex});

  final _AppItem app;
  final int initialIndex;

  @override
  State<FullscreenScreenshotsScreen> createState() =>
      _FullscreenScreenshotsScreenState();
}

class _FullscreenScreenshotsScreenState
    extends State<FullscreenScreenshotsScreen> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text("${_currentIndex + 1} / ${app.screenshotCount}"),
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: app.screenshotCount,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemBuilder: (context, index) => _ZoomableScreenshotPage(
          app: app,
          index: index,
        ),
      ),
    );
  }
}

class _ZoomableScreenshotPage extends StatefulWidget {
  const new({required this.app, required this.index});

  final _AppItem app;
  final int index;

  @override
  State<_ZoomableScreenshotPage> createState() =>
      _ZoomableScreenshotPageState();
}

class _ZoomableScreenshotPageState extends State<_ZoomableScreenshotPage> {
  final _transformController = TransformationController();
  double _scale = 1.0;

  void _setScale(double next) {
    final clamped = next.clamp(1.0, 4.0);
    setState(() {
      _scale = clamped;
      _transformController.value = Matrix4.diagonal3Values(
        clamped,
        clamped,
        1.0,
      );
    });
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final textTheme = Theme.of(context).textTheme;
    return Stack(
      children: [
        Center(
          child: InteractiveViewer(
            transformationController: _transformController,
            minScale: 1.0,
            maxScale: 4.0,
            onInteractionEnd: (_) => setState(
              () => _scale = _transformController.value.getMaxScaleOnAxis(),
            ),
            child: AspectRatio(
              aspectRatio: 9.0 / 16.0,
              child: Container(
                margin: const .all(24.0),
                decoration: BoxDecoration(
                  color: app.color,
                  borderRadius: .circular(24.0),
                ),
                child: Column(
                  mainAxisAlignment: .center,
                  spacing: 12.0,
                  children: [
                    Icon(app.icon, size: 72.0, color: Colors.white),
                    Text(
                      app.name,
                      style: textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      "Screenshot ${widget.index + 1}",
                      style: textTheme.titleMedium?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: 16.0,
          bottom: 24.0,
          child: Row(
            spacing: 8.0,
            children: [
              IconButton.filledTonal(
                tooltip: "Zoom out",
                onPressed: _scale > 1.0 ? () => _setScale(_scale - 0.5) : null,
                icon: const Icon(Icons.zoom_out),
              ),
              IconButton.filledTonal(
                tooltip: "Zoom in",
                onPressed: _scale < 4.0 ? () => _setScale(_scale + 0.5) : null,
                icon: const Icon(Icons.zoom_in),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Reusable UI components (App icon + 5-state Download/Install button)
// ---------------------------------------------------------------------------

class _AppIconTile extends StatelessWidget {
  const new({required this.app, required this.size});

  final _AppItem app;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: app.color,
      borderRadius: .circular(size * 0.24),
    ),
    child: Icon(app.icon, size: size * 0.52, color: Colors.white),
  );
}

class _InstallActionButton extends StatelessWidget {
  const new({required this.app, required this.compact});

  final _AppItem app;
  final bool compact;

  void _showOpenSnackBar(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text("Opening ${app.name}...")));
  }

  @override
  Widget build(BuildContext context) {
    final store = _InstallStoreScope.of(context);
    final status = store.statusOf(app.id);

    if (compact) {
      return switch (status) {
        .notInstalled => FilledButton.tonal(
          onPressed: () => store.startDownload(app.id),
          child: const Text("Download"),
        ),
        .downloading => OutlinedButton(
          onPressed: () => store.cancelDownload(app.id),
          child: const Text("Cancel"),
        ),
        .downloaded => FilledButton(
          onPressed: () => store.install(app.id),
          child: const Text("Install"),
        ),
        .installed => FilledButton.tonal(
          onPressed: () => _showOpenSnackBar(context),
          child: const Text("Open"),
        ),
      };
    }

    return switch (status) {
      .notInstalled => FilledButton.icon(
        onPressed: () => store.startDownload(app.id),
        icon: const Icon(Icons.download),
        label: const Text("Download"),
      ),
      .downloading => OutlinedButton.icon(
        onPressed: () => store.cancelDownload(app.id),
        icon: const SizedBox.square(
          dimension: 16.0,
          child: CircularProgressIndicator(strokeWidth: 2.0),
        ),
        label: const Text("Cancel"),
      ),
      .downloaded => FilledButton.icon(
        onPressed: () => store.install(app.id),
        icon: const Icon(Icons.install_mobile),
        label: const Text("Install"),
      ),
      .installed => Row(
        spacing: 12.0,
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => store.uninstall(app.id),
              child: const Text("Uninstall"),
            ),
          ),
          Expanded(
            child: FilledButton(
              onPressed: () => _showOpenSnackBar(context),
              child: const Text("Open"),
            ),
          ),
        ],
      ),
    };
  }
}
