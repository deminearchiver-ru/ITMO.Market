import 'dart:async';

import 'package:app/flutter.dart';
import 'package:dynamic_color_ffi/dynamic_color.dart' as dynamic_color;
import 'package:flutter/gestures.dart';
import 'package:material/material.dart' show MaterialSymbols;
import 'package:skeletonizer/skeletonizer.dart';
import 'package:toast/toast.dart';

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

  SingleChildWidget _buildTypefaceTheme(BuildContext context) =>
      TypefaceTheme.mergeWithData(data: _typography.typeface);

  List<SingleChildWidget> _buildReferenceThemes(BuildContext context) => [
    _buildTypefaceTheme(context),
  ];

  SingleChildWidget _buildColorTheme(BuildContext context) =>
      SingleChildBuilder(
        builder: (_, child) {
          final brightness = MediaQuery.platformBrightnessOf(context);
          final highContrast = MediaQuery.highContrastOf(context);
          final contrastLevel = highContrast ? 1.0 : 0.0;

          final colorTheme =
              dynamic_color.DynamicColor.dynamicColorSchemeWithFallback(
                .withDefaults(
                  sourceColor: .fromArgb(0xFF0277FF),
                  isDark: brightness == .dark,
                  contrastLevel: contrastLevel,
                  variant: _variant,
                  platform: _platform,
                  specVersion: _specVersion,
                ),
              ).toColorTheme();

          return ColorTheme.replaceWithData(
            data: colorTheme,
            child: child ?? const SizedBox.shrink(),
          );
        },
      );

  SingleChildWidget _buildSpringTheme(BuildContext context) =>
      SingleChildBuilder(
        builder: (context, child) => SpringTheme(
          data: const .defaultsExpressive(),
          child: child ?? const SizedBox.shrink(),
        ),
      );

  SingleChildWidget _buildTypescaleTheme(BuildContext context) =>
      TypescaleTheme.mergeWithData(data: _typography.typescale);

  List<SingleChildWidget> _buildSystemThemes(BuildContext context) => [
    _buildColorTheme(context),
    _buildSpringTheme(context),
    _buildTypescaleTheme(context),
  ];

  List<SingleChildWidget> _buildComponentThemes(BuildContext context) => [];

  List<SingleChildWidget> _buildLegacyThemes(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return [
      SingleChildBuilder(
        builder: (context, child) => Theme(
          data: LegacyThemeFactory.createTheme(
            colorTheme: colorTheme,
            elevationTheme: elevationTheme,
            shapeTheme: shapeTheme,
            stateTheme: stateTheme,
            typescaleTheme: typescaleTheme,
            scaffoldBackgroundColor: colorTheme.surfaceContainer,
          ),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    ];
  }

  Widget _buildThemes(BuildContext context, Widget child) {
    final builders = <List<SingleChildWidget> Function(BuildContext context)>[
      _buildReferenceThemes,
      _buildSystemThemes,
      _buildComponentThemes,
      _buildLegacyThemes,
    ];
    return Nested(
      children: [
        for (final builder in builders)
          SingleChildBuilder(
            builder: (context, child) =>
                Nested(children: builder(context), child: child),
          ),
      ],
      child: child,
    );
  }

  Widget _buildNavigatorWrapper(BuildContext context, Widget? child) {
    if (child == null) return const SizedBox.shrink();
    final colorTheme = ColorTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return DefaultLocalizedTextStyle(
      style: typescaleTheme.bodyLarge.toTextStyle(color: colorTheme.onSurface),
      child: TouchGroup(child: child),
    );
  }

  Widget _buildApp(BuildContext context) => _InstallStoreScope(
    notifier: _installStore,
    child: RawMaterialApp(
      // Debugging
      debugShowCheckedModeBanner: false,
      scrollBehavior: kDebugMode
          ? const MaterialScrollBehavior().copyWith(
              dragDevices: PointerDeviceKind.values.toSet(),
            )
          : null,

      // Localization
      title: "ITMO.Market",

      // Navigation
      builder: _buildNavigatorWrapper,
      home: const OnboardingScreen(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final appBuilder = Builder(key: GlobalObjectKey(this), builder: _buildApp);
    return _buildThemes(context, appBuilder);
  }

  static const _variant = DynamicSchemeVariant.vibrant;
  static const _platform = DynamicSchemePlatform.phone;
  static const _specVersion = DynamicSchemeSpecVersion.spec2026;
  static const _typography = TypographyDefaults.expressive2026;
}

// ---------------------------------------------------------------------------
// Simple data models (mirrors server/src/main.py) & static prototype data
// ---------------------------------------------------------------------------

class const PrototypeCategory({
  required final int id,
  required final String name,
  required final String slug,
  required final IconData icon,
});

class const PrototypeAppItem({
  required final int id,
  required final String name,
  required final String developer,
  required final String categorySlug,
  required final String shortDescription,
  required final String fullDescription,
  required final int ageRating,
  required final double rating,
  required final String downloads,
  required final String versionName,
  required final int sizeKb,
  required final int screenshotCount,
  required final Color color,
  required final IconData icon,
});

const _categories = <PrototypeCategory>[
  PrototypeCategory(
    id: 1,
    name: "Finance",
    slug: "finance",
    icon: MaterialSymbols.account_balance_wallet_rounded,
  ),
  PrototypeCategory(
    id: 2,
    name: "Tools",
    slug: "tools",
    icon: MaterialSymbols.build_rounded,
  ),
  PrototypeCategory(
    id: 3,
    name: "Games",
    slug: "games",
    icon: MaterialSymbols.sports_esports_rounded,
  ),
  PrototypeCategory(
    id: 4,
    name: "Government",
    slug: "government",
    icon: MaterialSymbols.account_balance_rounded,
  ),
  PrototypeCategory(
    id: 5,
    name: "Transport",
    slug: "transport",
    icon: MaterialSymbols.directions_transit_rounded,
  ),
];

const _apps = <PrototypeAppItem>[
  PrototypeAppItem(
    id: 1,
    name: "PayFlow",
    developer: "PayFlow LLC",
    categorySlug: "finance",
    shortDescription: "Instant transfers, cards, and spending insights.",
    fullDescription:
        "Manage everyday payments, virtual cards, and monthly budgets in one "
        "place. Track expenses by category, split bills with friends, and "
        "receive real-time notifications for every transaction.",
    ageRating: 6,
    rating: 4.8,
    downloads: "10M+",
    versionName: "4.2.0",
    sizeKb: 48200,
    screenshotCount: 4,
    color: Color(0xFF0F766E),
    icon: MaterialSymbols.credit_card_rounded,
  ),
  PrototypeAppItem(
    id: 2,
    name: "CoinVault",
    developer: "Nordic FinTech",
    categorySlug: "finance",
    shortDescription: "Savings goals and currency converter.",
    fullDescription:
        "Set automatic savings targets, monitor exchange rates, and plan "
        "recurring payments with a clean, distraction-free interface.",
    ageRating: 12,
    rating: 4.6,
    downloads: "1M+",
    versionName: "2.8.1",
    sizeKb: 31500,
    screenshotCount: 3,
    color: Color(0xFFB45309),
    icon: MaterialSymbols.savings_rounded,
  ),
  PrototypeAppItem(
    id: 3,
    name: "ITMO.Campus",
    developer: "ITMO University",
    categorySlug: "tools",
    shortDescription: "Schedule, campus map, and digital student ID.",
    fullDescription:
        "Everything needed for campus life: up-to-date class timetables, "
        "building navigation, exam grades, and quick digital pass access.",
    ageRating: 0,
    rating: 4.9,
    downloads: "100K+",
    versionName: "3.5.0",
    sizeKb: 26400,
    screenshotCount: 4,
    color: Color(0xFF1D4ED8),
    icon: MaterialSymbols.school_rounded,
  ),
  PrototypeAppItem(
    id: 4,
    name: "QuickScan",
    developer: "ToolBox Studio",
    categorySlug: "tools",
    shortDescription: "Fast QR, barcode, and document scanner.",
    fullDescription:
        "Scan QR codes, Wi-Fi credentials, and paper documents directly to "
        "PDF. Works completely offline with automatic edge detection.",
    ageRating: 0,
    rating: 4.7,
    downloads: "500K+",
    versionName: "1.9.4",
    sizeKb: 14800,
    screenshotCount: 3,
    color: Color(0xFF4338CA),
    icon: MaterialSymbols.qr_code_scanner_rounded,
  ),
  PrototypeAppItem(
    id: 5,
    name: "Pixel Quest",
    developer: "PixelForge Games",
    categorySlug: "games",
    shortDescription: "Turn-based dungeon crawler with procedural floors.",
    fullDescription:
        "Explore randomly generated dungeons, collect relics, and master "
        "tactical turn-based combat across dozens of hand-crafted biomes.",
    ageRating: 12,
    rating: 4.5,
    downloads: "1M+",
    versionName: "1.4.2",
    sizeKb: 89300,
    screenshotCount: 5,
    color: Color(0xFF7E22CE),
    icon: MaterialSymbols.castle_rounded,
  ),
  PrototypeAppItem(
    id: 6,
    name: "Block 2048",
    developer: "SimplePlay",
    categorySlug: "games",
    shortDescription: "Minimalist number puzzle with daily boards.",
    fullDescription:
        "Slide matching tiles to reach 2048 and beyond. Includes undo support, "
        "daily leaderboards, and multiple grid sizes.",
    ageRating: 0,
    rating: 4.4,
    downloads: "5M+",
    versionName: "2.1.0",
    sizeKb: 12100,
    screenshotCount: 3,
    color: Color(0xFFC2410C),
    icon: MaterialSymbols.grid_view_rounded,
  ),
  PrototypeAppItem(
    id: 7,
    name: "CivicHub",
    developer: "Digital Services Agency",
    categorySlug: "government",
    shortDescription: "Digital documents, appointments, and public forms.",
    fullDescription:
        "Book municipal appointments, store verified digital certificates, and "
        "track application statuses securely from your phone.",
    ageRating: 6,
    rating: 4.7,
    downloads: "50M+",
    versionName: "6.0.3",
    sizeKb: 54700,
    screenshotCount: 4,
    color: Color(0xFF0066CC),
    icon: MaterialSymbols.verified_user_rounded,
  ),
  PrototypeAppItem(
    id: 8,
    name: "TaxBuddy",
    developer: "Public Finance Lab",
    categorySlug: "government",
    shortDescription: "Simple receipts and self-employed tax reminders.",
    fullDescription:
        "Issue digital receipts in seconds, view annual income summaries, and "
        "get timely reminders before filing deadlines.",
    ageRating: 16,
    rating: 4.6,
    downloads: "5M+",
    versionName: "2.3.0",
    sizeKb: 22900,
    screenshotCount: 3,
    color: Color(0xFF0369A1),
    icon: MaterialSymbols.receipt_long_rounded,
  ),
  PrototypeAppItem(
    id: 9,
    name: "CityRoute",
    developer: "MetroMaps Inc.",
    categorySlug: "transport",
    shortDescription: "Live transit arrivals, offline maps, and routing.",
    fullDescription:
        "Plan bus, metro, and walking trips with real-time arrival estimates. "
        "Download city maps for reliable offline navigation anywhere.",
    ageRating: 0,
    rating: 4.8,
    downloads: "10M+",
    versionName: "5.1.2",
    sizeKb: 63400,
    screenshotCount: 4,
    color: Color(0xFF15803D),
    icon: MaterialSymbols.map_rounded,
  ),
  PrototypeAppItem(
    id: 10,
    name: "RailPass",
    developer: "Transit Tickets Corp.",
    categorySlug: "transport",
    shortDescription: "Train timetables, seat maps, and mobile tickets.",
    fullDescription:
        "Search suburban and intercity rail routes, pick seats on interactive "
        "car diagrams, and keep boarding passes ready offline.",
    ageRating: 8,
    rating: 4.5,
    downloads: "1M+",
    versionName: "3.0.7",
    sizeKb: 37600,
    screenshotCount: 3,
    color: Color(0xFFB91C1C),
    icon: MaterialSymbols.train_rounded,
  ),
];

PrototypeCategory _categoryBySlug(String slug) => _categories.firstWhere(
  (category) => category.slug == slug,
  orElse: () => _categories.first,
);

int _appCountForCategory(String slug) =>
    _apps.where((app) => app.categorySlug == slug).length;

List<PrototypeAppItem> _similarAppsFor(PrototypeAppItem current) {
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

  static _InstallStore of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_InstallStoreScope>()!
      .notifier!;
}

// ---------------------------------------------------------------------------
// Shared screen-state helpers (Content / Loading / Error) + MenuAnchor
// ---------------------------------------------------------------------------

enum _ScreenState(final String label) {
  content("State: Content"),
  loading("State: Loading"),
  error("State: Error"),
}

class const _ScreenStateMenu({
  required final _ScreenState current,
  required final ValueChanged<_ScreenState> onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    return MenuAnchor(
      animated: true,
      style: LegacyThemeFactory.createMenuStyle(
        colorTheme: colorTheme,
        elevationTheme: elevationTheme,
        shapeTheme: shapeTheme,
      ),
      builder: (context, controller, child) => SizedTouchTarget(
        minimumSize: const .square(48.0),
        child: IconButton(
          style: LegacyThemeFactory.createIconButtonStyle(
            colorTheme: colorTheme,
            elevationTheme: elevationTheme,
            shapeTheme: shapeTheme,
            stateTheme: stateTheme,
            color: .standard,
            tapTargetSize: .shrinkWrap,
          ),
          tooltip: "Preview screen state",
          onPressed: () {
            if (controller.isOpen) {
              controller.close();
            } else {
              controller.open();
            }
          },
          icon: const MoreVertIcon(),
        ),
      ),
      menuChildren: [
        for (var i = 0; i < _ScreenState.values.length; i++)
          MenuItemButton(
            style: LegacyThemeFactory.createMenuButtonStyle(
              colorTheme: colorTheme,
              elevationTheme: elevationTheme,
              shapeTheme: shapeTheme,
              stateTheme: stateTheme,
              typescaleTheme: typescaleTheme,
              isFirst: i == 0,
              isLast: i == _ScreenState.values.length - 1,
              isSelected: _ScreenState.values[i] == current,
            ),
            onPressed: () => onChanged(_ScreenState.values[i]),
            leadingIcon: _ScreenState.values[i] == current
                ? const Icon(MaterialSymbols.check_rounded)
                : const SizedBox.square(dimension: 24.0),
            child: Text(_ScreenState.values[i].label),
          ),
      ],
    );
  }
}

class const _ErrorStateView({required final VoidCallback onRetry})
    extends StatelessWidget {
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
              "Failed to load data",
              style: typescaleTheme.titleMedium.toTextStyle(
                color: colorTheme.onSurface,
              ),
              textAlign: .center,
            ),
            Text(
              "Something went wrong. Please try again.",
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
                child: const Text("Retry"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reusable Sliver App Bar (wired to SliverHeader + pull-to-refresh bottom)
// ---------------------------------------------------------------------------

class const _PrototypeAppBar({
  required final Widget title,
  final Widget? leading,
  final List<Widget> actions = const [],
  final PreferredSizeWidget? bottom,
}) extends StatefulWidget {
  @override
  State<_PrototypeAppBar> createState() => _PrototypeAppBarState();
}

class _PrototypeAppBarState extends State<_PrototypeAppBar> {
  late EdgeInsets _padding;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _padding = MediaQuery.paddingOf(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomHeight = widget.bottom?.preferredSize.height ?? 0.0;
    final extent = _padding.top + _height + bottomHeight;
    return SliverHeader(
      minExtent: extent,
      maxExtent: extent,
      pinned: true,
      builder: (context, shrinkOffset, overlapsContent) {
        final colorTheme = ColorTheme.of(context);
        return SizedBox(
          width: .infinity,
          height: extent,
          child: Surface(
            color: colorTheme.surfaceContainer,
            child: Padding(
              padding: .fromLTRB(
                _padding.left,
                _padding.top,
                _padding.right,
                0.0,
              ),
              child: Flex.vertical(
                crossAxisAlignment: .stretch,
                children: [
                  SizedBox(
                    height: _height,
                    child: Flex.horizontal(
                      children: [
                        if (widget.leading case final leading?) ...[
                          const SizedBox(width: 8.0),
                          leading,
                          const SizedBox(width: 8.0),
                        ] else
                          const SizedBox(width: 24.0),
                        Flexible.tight(child: widget.title),
                        for (final action in widget.actions) ...[
                          const SizedBox(width: 8.0),
                          action,
                        ],
                        const SizedBox(width: 8.0),
                      ],
                    ),
                  ),
                  if (widget.bottom case final bottom?)
                    SizedBox(
                      width: .infinity,
                      height: bottomHeight,
                      child: bottom,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static const _height = 64.0;
}

class const _SearchSliverAppBar({
  final Widget? leading,
  required final Widget searchBar,
  final Widget? trailing,
  final PreferredSizeWidget? bottom,
}) extends StatefulWidget {
  @override
  State<_SearchSliverAppBar> createState() => _SearchSliverAppBarState();
}

class _SearchSliverAppBarState extends State<_SearchSliverAppBar> {
  late EdgeInsets _padding;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _padding = MediaQuery.paddingOf(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomHeight = widget.bottom?.preferredSize.height ?? 0.0;
    final extent = _padding.top + _height + bottomHeight;
    return SliverHeader(
      minExtent: extent,
      maxExtent: extent,
      pinned: true,
      builder: (context, shrinkOffset, overlapsContent) {
        final colorTheme = ColorTheme.of(context);
        return SizedBox(
          width: .infinity,
          height: extent,
          child: Surface(
            color: colorTheme.surfaceContainer,
            child: Padding(
              padding: .fromLTRB(
                _padding.left + 8.0,
                _padding.top,
                _padding.right + 8.0,
                0.0,
              ),
              child: Flex.vertical(
                crossAxisAlignment: .stretch,
                children: [
                  SizedBox(
                    height: _height,
                    child: SearchAppBarRowLayout(
                      leading: switch (widget.leading) {
                        final leading? => Padding(
                          padding: const .only(right: 8.0),
                          child: leading,
                        ),
                        null => null,
                      },
                      searchBar: widget.searchBar,
                      trailing: switch (widget.trailing) {
                        final trailing? => Padding(
                          padding: const .only(left: 8.0),
                          child: trailing,
                        ),
                        null => null,
                      },
                    ),
                  ),
                  if (widget.bottom case final bottom?)
                    SizedBox(
                      width: .infinity,
                      height: bottomHeight,
                      child: bottom,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static const _height = 64.0;
}

class const _SearchButton({required final VoidCallback onPressed})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return SizedTouchTarget(
      minimumSize: const .square(48.0),
      child: FilledButton(
        style: LegacyThemeFactory.createButtonStyle(
          colorTheme: colorTheme,
          elevationTheme: elevationTheme,
          shapeTheme: shapeTheme,
          stateTheme: stateTheme,
          typescaleTheme: typescaleTheme,
          color: .filled,
          containerColor: colorTheme.surfaceContainerHighest,
          contentColor: colorTheme.onSurfaceVariant,
          tapTargetSize: .shrinkWrap,
        ),
        onPressed: onPressed,
        child: const Flex.horizontal(
          mainAxisSize: .min,
          spacing: 8.0,
          children: [SearchSparkIcon(opticalSize: 20.0), Text("Search")],
        ),
      ),
    );
  }
}

class const _FilterInputBar({
  required final TextEditingController controller,
  required final String query,
  required final String hintText,
  required final ValueChanged<String> onChanged,
  required final VoidCallback onClear,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return SizedBox(
      height: 56.0,
      child: Surface(
        clipBehavior: .antiAlias,
        shape: shapeTheme.applyCorner(corner: shapeTheme.cornerFull),
        color: colorTheme.surfaceContainerHighest,
        child: Flex.horizontal(
          children: [
            const SizedBox(width: 16.0),
            SearchSparkIcon(
              opticalSize: 20.0,
              size: 20.0,
              color: colorTheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12.0),
            Flexible.tight(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                textInputAction: .search,
                style: typescaleTheme.bodyLarge.toTextStyle(
                  color: colorTheme.onSurface,
                ),
                decoration: InputDecoration(
                  border: .none,
                  isDense: true,
                  hintText: hintText,
                  hintStyle: typescaleTheme.bodyLarge.toTextStyle(
                    color: colorTheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            if (query.isNotEmpty) ...[
              SizedTouchTarget(
                minimumSize: const .square(48.0),
                child: IconButton(
                  style: LegacyThemeFactory.createIconButtonStyle(
                    colorTheme: colorTheme,
                    elevationTheme: elevationTheme,
                    shapeTheme: shapeTheme,
                    stateTheme: stateTheme,
                    color: .standard,
                    tapTargetSize: .shrinkWrap,
                  ),
                  tooltip: "Clear filter",
                  onPressed: onClear,
                  icon: const Icon(MaterialSymbols.close_rounded),
                ),
              ),
              const SizedBox(width: 4.0),
            ] else
              const SizedBox(width: 16.0),
          ],
        ),
      ),
    );
  }
}

class const _BackIconButton({required final VoidCallback onPressed})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    return SizedTouchTarget(
      minimumSize: const .square(48.0),
      child: IconButton(
        style: LegacyThemeFactory.createIconButtonStyle(
          colorTheme: colorTheme,
          elevationTheme: elevationTheme,
          shapeTheme: shapeTheme,
          stateTheme: stateTheme,
          color: .standard,
          tapTargetSize: .shrinkWrap,
        ),
        tooltip: "Back",
        onPressed: onPressed,
        icon: const Icon(MaterialSymbols.arrow_back_rounded),
      ),
    );
  }
}

PreferredSizeWidget _buildPullToRefreshBottom(
  BuildContext context,
  DefaultPullToRefreshController controller,
) => buildBottomPullToRefresh(
  context: context,
  states: controller,
  child: Align.center(
    child: PullToRefreshFadeTransition(
      states: controller,
      endFraction: 0.4,
      dismissedScale: 0.4,
      child: PullToRefreshLoadingIndicator(states: controller),
    ),
  ),
);

// ---------------------------------------------------------------------------
// 1. Onboarding Screen
// ---------------------------------------------------------------------------

class OnboardingScreen extends StatelessWidget {
  const new({super.key});

  void _openStore(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const StoreScreen()),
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

    return Scaffold(
      body: Padding(
        padding: .fromLTRB(
          padding.left + 24.0,
          padding.top + 24.0,
          padding.right + 24.0,
          padding.bottom + 24.0,
        ),
        child: Flex.vertical(
          crossAxisAlignment: .stretch,
          children: [
            const Flexible.tight(child: SizedBox.shrink()),
            Align.center(
              child: SizedBox.square(
                dimension: 96.0,
                child: Surface(
                  clipBehavior: .antiAlias,
                  shape: shapeTheme.applyCorner(
                    corner: shapeTheme.cornerExtraLarge,
                  ),
                  color: colorTheme.primaryContainer,
                  child: Align.center(
                    child: Icon(
                      MaterialSymbols.storefront_rounded,
                      size: 48.0,
                      opticalSize: 48.0,
                      color: colorTheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24.0),
            Text(
              "Welcome to ITMO.Market",
              style: typescaleTheme.headlineMediumEmphasized.toTextStyle(
                color: colorTheme.onSurface,
              ),
              textAlign: .center,
            ),
            const SizedBox(height: 12.0),
            Text(
              "Discover, download, and manage Android apps across Finance, "
              "Tools, Games, Government, and Transport.",
              style: typescaleTheme.bodyLarge.toTextStyle(
                color: colorTheme.onSurfaceVariant,
              ),
              textAlign: .center,
            ),
            const Flexible.tight(child: SizedBox.shrink()),
            SizedTouchTarget(
              minimumSize: const .square(48.0),
              child: FilledButton(
                style: LegacyThemeFactory.createButtonStyle(
                  colorTheme: colorTheme,
                  elevationTheme: elevationTheme,
                  shapeTheme: shapeTheme,
                  stateTheme: stateTheme,
                  typescaleTheme: typescaleTheme,
                  size: .medium,
                  color: .filled,
                  tapTargetSize: .shrinkWrap,
                ),
                onPressed: () => _openStore(context),
                child: const Text("Explore Apps"),
              ),
            ),
          ],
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

  final PrototypeCategory? category;

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  _ScreenState _screenState = .content;

  List<PrototypeAppItem> get _visibleApps => switch (widget.category) {
    final category? =>
      _apps.where((app) => app.categorySlug == category.slug).toList(),
    null => _apps,
  };

  Future<void> _onRefresh() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _screenState = .content);
    }
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AppSearchScreen(category: widget.category),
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
    final apps = _visibleApps;
    final Widget list = SliverPadding(
      padding: .fromLTRB(
        padding.left + 8.0,
        widget.category == null ? 0.0 : 4.0,
        padding.right + 8.0,
        padding.bottom + 16.0,
      ),
      sliver: SliverList.separated(
        itemCount: apps.length,
        separatorBuilder: (_, _) => const SizedBox(height: 2.0),
        itemBuilder: (context, index) {
          final app = apps[index];
          return _AppListItem(
            key: ValueKey(app.id),
            app: app,
            isFirst: index == 0,
            isLast: index == apps.length - 1,
            onTap: () => _openAppDetail(app),
          );
        },
      ),
    );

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
              builder: (context, _) => _PrototypeAppBar(
                leading: widget.category != null
                    ? _BackIconButton(onPressed: () => Navigator.pop(context))
                    : null,
                title: switch (widget.category) {
                  final category? => Text(
                    category.name,
                    style: typescaleTheme.titleLarge.toTextStyle(
                      color: colorTheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: .ellipsis,
                  ),
                  null => Text(
                    "ITMO.Market",
                    style: typescaleTheme.titleLargeEmphasized
                        .copyWith(
                          font: ["Google Sans Flex"],
                          wght: 1000.0,
                          wdth: 100.0,
                          rond: 100.0,
                        )
                        .toTextStyle(color: colorTheme.primary),
                  ),
                },
                actions: [
                  _SearchButton(onPressed: _openSearch),
                  _ScreenStateMenu(
                    current: _screenState,
                    onChanged: (state) => setState(() => _screenState = state),
                  ),
                ],
                bottom: _buildPullToRefreshBottom(context, controller),
              ),
            ),
            ...switch (_screenState) {
              .error => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _ErrorStateView(
                    onRetry: () => setState(() => _screenState = .content),
                  ),
                ),
              ],
              .content || .loading => [
                if (widget.category == null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: .fromLTRB(
                        padding.left + 16.0,
                        4.0,
                        padding.right + 16.0,
                        8.0,
                      ),
                      child: Flex.horizontal(
                        spacing: 12.0,
                        children: [
                          Flexible.tight(
                            child: Text(
                              "Apps",
                              style: typescaleTheme.titleMediumEmphasized
                                  .toTextStyle(color: colorTheme.onSurface),
                            ),
                          ),
                          SizedTouchTarget(
                            minimumSize: const .square(48.0),
                            child: TextButton(
                              style: LegacyThemeFactory.createButtonStyle(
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
                                    MaterialSymbols.chevron_forward_rounded,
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
                else
                  ListenableBuilder(
                    listenable: controller,
                    builder: (context, _) => SliverSkeletonizer(
                      enabled:
                          _screenState == .loading || controller.isRefreshing,
                      child: list,
                    ),
                  ),
              ],
            },
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2b. App Search View (opened by tapping the Search button on StoreScreen)
// ---------------------------------------------------------------------------

class AppSearchScreen extends StatefulWidget {
  const new({super.key, this.category});

  final PrototypeCategory? category;

  @override
  State<AppSearchScreen> createState() => _AppSearchScreenState();
}

class _AppSearchScreenState extends State<AppSearchScreen> {
  final _searchController = TextEditingController();
  String _query = "";

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PrototypeAppItem> get _scopedApps => switch (widget.category) {
    final category? =>
      _apps.where((app) => app.categorySlug == category.slug).toList(),
    null => _apps,
  };

  List<String> get _suggestions => switch (widget.category) {
    final category? =>
      _apps
          .where((app) => app.categorySlug == category.slug)
          .map((app) => app.name)
          .toList(),
    null => const ["Finance", "Campus", "Scanner", "Games", "Maps"],
  };

  List<PrototypeAppItem> get _results {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return _scopedApps.where((app) {
      final category = _categoryBySlug(app.categorySlug);
      return app.name.toLowerCase().contains(q) ||
          app.developer.toLowerCase().contains(q) ||
          app.shortDescription.toLowerCase().contains(q) ||
          category.name.toLowerCase().contains(q);
    }).toList();
  }

  void _applySuggestion(String suggestion) {
    _searchController
      ..text = suggestion
      ..selection = TextSelection.collapsed(offset: suggestion.length);
    setState(() => _query = suggestion);
  }

  void _clearQuery() {
    _searchController.clear();
    setState(() => _query = "");
  }

  void _openAppDetail(PrototypeAppItem app) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => AppDetailScreen(app: app)));
  }

  @override
  Widget build(BuildContext context) {
    final defaultTextStyle = DefaultTextStyle.of(context).style;
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final trimmedQuery = _query.trim();
    final results = _results;
    final suggestions = _suggestions;

    const searchBarHeight = 56.0;
    final inputTextStyle = defaultTextStyle.merge(
      typescaleTheme.bodyLarge.toTextStyle(color: colorTheme.onSurface),
    );
    final inputTextLineHeight =
        (inputTextStyle.fontSize ?? 0.0) * (inputTextStyle.height ?? 0.0);
    final inputVerticalPadding = clampDouble(
      (searchBarHeight - inputTextLineHeight) / 2.0,
      0.0,
      searchBarHeight,
    );

    return Scaffold(
      backgroundColor: colorTheme.surfaceContainerLow,
      body: Flex.vertical(
        crossAxisAlignment: .stretch,
        children: [
          Padding(
            padding: .fromLTRB(
              padding.left + 12.0,
              padding.top + 4.0,
              padding.right + 12.0,
              4.0,
            ),
            child: SearchBarContainer(
              height: searchBarHeight,
              color: colorTheme.surfaceContainerHigh,
              child: Flex.horizontal(
                children: [
                  Padding(
                    padding: const .symmetric(horizontal: 8.0),
                    child: SizedTouchTarget(
                      minimumSize: const .square(48.0),
                      child: IconButton(
                        style: LegacyThemeFactory.createIconButtonStyle(
                          colorTheme: colorTheme,
                          elevationTheme: elevationTheme,
                          shapeTheme: shapeTheme,
                          stateTheme: stateTheme,
                          color: .standard,
                          tapTargetSize: .shrinkWrap,
                        ),
                        tooltip: "Back",
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          MaterialSymbols.chevron_backward_rounded,
                        ),
                      ),
                    ),
                  ),
                  Flexible.tight(
                    child: TextField(
                      controller: _searchController,
                      autofocus: true,
                      clipBehavior: .hardEdge,
                      maxLines: 1,
                      style: inputTextStyle,
                      textAlign: .start,
                      textAlignVertical: .center,
                      textInputAction: .search,
                      textCapitalization: .none,
                      keyboardType: .text,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: InputDecoration(
                        border: .none,
                        hintText: switch (widget.category) {
                          final category? => "Search in ${category.name}",
                          null => "Search apps",
                        },
                        hintStyle: typescaleTheme.bodyLarge.toTextStyle(
                          color: colorTheme.onSurfaceVariant,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: .infinity,
                          maxWidth: .infinity,
                          minHeight: searchBarHeight,
                          maxHeight: searchBarHeight,
                        ),
                        contentPadding: EdgeInsetsDirectional.only(
                          top: inputVerticalPadding,
                          bottom: inputVerticalPadding,
                          end: _query.isEmpty ? 16.0 : 0.0,
                        ),
                      ),
                    ),
                  ),
                  if (_query.isNotEmpty)
                    Padding(
                      padding: const .symmetric(horizontal: 8.0),
                      child: SizedTouchTarget(
                        minimumSize: const .square(48.0),
                        child: IconButton(
                          style: LegacyThemeFactory.createIconButtonStyle(
                            colorTheme: colorTheme,
                            elevationTheme: elevationTheme,
                            shapeTheme: shapeTheme,
                            stateTheme: stateTheme,
                            color: .standard,
                            tapTargetSize: .shrinkWrap,
                          ),
                          tooltip: "Clear search",
                          onPressed: _clearQuery,
                          icon: const Icon(MaterialSymbols.clear_rounded),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Flexible.tight(
            child: trimmedQuery.isEmpty
                ? CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: .fromLTRB(
                            padding.left + 24.0,
                            12.0,
                            padding.right + 24.0,
                            4.0,
                          ),
                          child: Text(
                            "Suggestions",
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
                          itemCount: suggestions.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 2.0),
                          itemBuilder: (context, index) {
                            final suggestion = suggestions[index];
                            return ListItemContainer(
                              isFirst: index == 0,
                              isLast: index == suggestions.length - 1,
                              containerColor: const .all(Colors.transparent),
                              child: ListItemInteraction(
                                onTap: () => _applySuggestion(suggestion),
                                child: ListItemLayout(
                                  leading: SizedBox.square(
                                    dimension: 32.0,
                                    child: Surface(
                                      shape: shapeTheme.applyCorner(
                                        corner: shapeTheme.cornerFull,
                                      ),
                                      color: colorTheme.surfaceContainerHigh,
                                      child: const Icon(
                                        MaterialSymbols.search_rounded,
                                        opticalSize: 20.0,
                                        size: 20.0,
                                      ),
                                    ),
                                  ),
                                  label: Text(
                                    suggestion,
                                    maxLines: 1,
                                    overflow: .ellipsis,
                                  ),
                                  trailing: const Icon(
                                    MaterialSymbols.north_west_rounded,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: SizedBox(height: 8.0 + padding.bottom),
                      ),
                    ],
                  )
                : results.isEmpty
                ? Align.center(
                    child: Padding(
                      padding: const .all(24.0),
                      child: Flex.vertical(
                        mainAxisSize: .min,
                        crossAxisAlignment: .center,
                        spacing: 12.0,
                        children: [
                          SearchSparkIcon(
                            opticalSize: 32.0,
                            size: 32.0,
                            color: colorTheme.onSurfaceVariant,
                          ),
                          Text(
                            'No apps found for "$trimmedQuery".',
                            style: typescaleTheme.bodyLarge.toTextStyle(
                              color: colorTheme.onSurfaceVariant,
                            ),
                            textAlign: .center,
                          ),
                        ],
                      ),
                    ),
                  )
                : CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: .fromLTRB(
                          padding.left + 8.0,
                          4.0,
                          padding.right + 8.0,
                          0.0,
                        ),
                        sliver: SliverList.separated(
                          itemCount: results.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 2.0),
                          itemBuilder: (context, index) {
                            final app = results[index];
                            return _AppListItem(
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
                        child: SizedBox(height: 8.0 + padding.bottom),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class const _AppListItem({
  super.key,
  required final PrototypeAppItem app,
  final bool isFirst = false,
  final bool isLast = false,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final category = _categoryBySlug(app.categorySlug);
    final colorTheme = ColorTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return ListItemContainer(
      isFirst: isFirst,
      isLast: isLast,
      child: ListItemInteraction(
        onTap: onTap,
        child: ListItemLayout(
          leading: _AppIconTile(app: app, size: 56.0),
          label: Flex.vertical(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [
              Text(
                app.name,
                style: typescaleTheme.bodyMedium.toTextStyle(
                  color: colorTheme.onSurface,
                ),
                maxLines: 1,
                overflow: .ellipsis,
              ),
              const SizedBox(height: 2.0),
              Text(
                "${app.developer} · ${category.name}",
                style: typescaleTheme.bodySmall.toTextStyle(
                  color: colorTheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: .ellipsis,
              ),
              const SizedBox(height: 6.0),
              Wrap(
                spacing: 4.0,
                runSpacing: 4.0,
                children: [
                  _AppMetricBadge(child: Text("${app.ageRating}+")),
                  _AppMetricBadge(
                    child: Flex.horizontal(
                      mainAxisSize: .min,
                      spacing: 2.0,
                      children: [
                        Text(app.rating.toStringAsFixed(1)),
                        const Icon(MaterialSymbols.star_rounded, fill: 1.0),
                      ],
                    ),
                  ),
                  _AppMetricBadge(
                    child: Flex.horizontal(
                      mainAxisSize: .min,
                      spacing: 2.0,
                      children: [
                        const Icon(MaterialSymbols.download_rounded),
                        Text(app.downloads),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          trailing: Skeleton.ignore(
            child: _InstallActionButton(app: app, compact: true),
          ),
        ),
      ),
    );
  }
}

class const _AppMetricBadge({required final Widget child})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return Skeleton.unite(
      child: SizedBox(
        height: 24.0,
        child: Surface(
          clipBehavior: .antiAlias,
          shape: shapeTheme.applyCorner(corner: shapeTheme.cornerSmall),
          color: colorTheme.surfaceContainerLow,
          child: Padding(
            padding: const .symmetric(horizontal: 6.0),
            child: Align.center(
              widthFactor: 1.0,
              child: DefaultTextStyle.merge(
                style: typescaleTheme.bodySmall.toTextStyle(
                  color: colorTheme.onSurfaceVariant,
                ),
                child: IconTheme.mergeWithData(
                  data: .from(
                    color: colorTheme.onSurfaceVariant,
                    size: 14.0,
                    opticalSize: 20.0,
                  ),
                  child: child,
                ),
              ),
            ),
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
  final _filterController = TextEditingController();
  _ScreenState _screenState = .content;
  String _filterQuery = "";

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  List<PrototypeCategory> get _filteredCategories {
    final q = _filterQuery.trim().toLowerCase();
    if (q.isEmpty) return _categories;
    return _categories
        .where((category) => category.name.toLowerCase().contains(q))
        .toList();
  }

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
    final shapeTheme = ShapeTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final categories = _filteredCategories;

    Widget buildCategoryList(List<PrototypeCategory> items) => SliverPadding(
      padding: .fromLTRB(
        padding.left + 8.0,
        0.0,
        padding.right + 8.0,
        padding.bottom + 16.0,
      ),
      sliver: SliverList.separated(
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 2.0),
        itemBuilder: (context, index) {
          final category = items[index];
          final count = _appCountForCategory(category.slug);
          return ListItemContainer(
            isFirst: index == 0,
            isLast: index == items.length - 1,
            child: ListItemInteraction(
              onTap: () => _openCategory(category),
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
                          category.icon,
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
              builder: (context, _) => _SearchSliverAppBar(
                leading: _BackIconButton(
                  onPressed: () => Navigator.pop(context),
                ),
                searchBar: _FilterInputBar(
                  controller: _filterController,
                  query: _filterQuery,
                  hintText: "Filter categories",
                  onChanged: (value) => setState(() => _filterQuery = value),
                  onClear: () {
                    _filterController.clear();
                    setState(() => _filterQuery = "");
                  },
                ),
                trailing: _ScreenStateMenu(
                  current: _screenState,
                  onChanged: (state) => setState(() => _screenState = state),
                ),
                bottom: _buildPullToRefreshBottom(context, controller),
              ),
            ),
            ...switch (_screenState) {
              .error => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _ErrorStateView(
                    onRetry: () => setState(() => _screenState = .content),
                  ),
                ),
              ],
              .content || .loading => [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: .fromLTRB(
                      padding.left + 16.0,
                      8.0,
                      padding.right + 16.0,
                      12.0,
                    ),
                    child: Text(
                      "Categories",
                      style: typescaleTheme.headlineSmallEmphasized.toTextStyle(
                        color: colorTheme.onSurface,
                      ),
                    ),
                  ),
                ),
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
                            "No matching categories.",
                            style: typescaleTheme.bodyLarge.toTextStyle(
                              color: colorTheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      );
                    }
                    return SliverSkeletonizer(
                      enabled: isLoading,
                      child: buildCategoryList(
                        isLoading ? _categories : categories,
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

// ---------------------------------------------------------------------------
// 4. App Detail Screen
// ---------------------------------------------------------------------------

class AppDetailScreen extends StatefulWidget {
  const new({super.key, required this.app});

  final PrototypeAppItem app;

  @override
  State<AppDetailScreen> createState() => _AppDetailScreenState();
}

class _AppDetailScreenState extends State<AppDetailScreen> {
  _ScreenState _screenState = .content;

  Future<void> _onRefresh() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _screenState = .content);
    }
  }

  void _openScreenshots(int initialIndex) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FullscreenScreenshotsScreen(
          app: widget.app,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  void _openSimilarApp(PrototypeAppItem app) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => AppDetailScreen(app: app)));
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final app = widget.app;
    final category = _categoryBySlug(app.categorySlug);
    final similarApps = _similarAppsFor(app);
    final sizeMb = (app.sizeKb / 1024.0).toStringAsFixed(1);
    final Widget detailContent = SliverList.list(
      children: [
        Padding(
          padding: .fromLTRB(
            padding.left + 8.0,
            4.0,
            padding.right + 8.0,
            16.0,
          ),
          child: Surface(
            clipBehavior: .antiAlias,
            shape: shapeTheme.applyCorner(corner: shapeTheme.cornerLarge),
            color: colorTheme.surface,
            child: Padding(
              padding: const .all(16.0),
              child: Flex.vertical(
                crossAxisAlignment: .stretch,
                spacing: 16.0,
                children: [
                  Flex.horizontal(
                    crossAxisAlignment: .start,
                    spacing: 16.0,
                    children: [
                      _AppIconTile(app: app, size: 76.0),
                      Flexible.tight(
                        child: Flex.vertical(
                          crossAxisAlignment: .start,
                          spacing: 4.0,
                          children: [
                            Text(
                              app.name,
                              style: typescaleTheme.headlineSmallEmphasized
                                  .toTextStyle(color: colorTheme.onSurface),
                            ),
                            Text(
                              app.developer,
                              style: typescaleTheme.titleSmall.toTextStyle(
                                color: colorTheme.primary,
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
                  Skeleton.unite(
                    child: _InstallActionButton(app: app, compact: false),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: .fromLTRB(
            padding.left + 16.0,
            0.0,
            padding.right + 16.0,
            12.0,
          ),
          child: Skeleton.keep(
            child: Text(
              "Screenshots",
              style: typescaleTheme.titleMediumEmphasized.toTextStyle(
                color: colorTheme.onSurface,
              ),
            ),
          ),
        ),
        SizedBox(
          height: 220.0,
          child: ListView.separated(
            scrollDirection: .horizontal,
            padding: .fromLTRB(
              padding.left + 8.0,
              0.0,
              padding.right + 8.0,
              0.0,
            ),
            itemCount: app.screenshotCount,
            separatorBuilder: (_, _) => const SizedBox(width: 8.0),
            itemBuilder: (context, index) => _ScreenshotPreviewCard(
              app: app,
              index: index,
              onTap: () => _openScreenshots(index),
            ),
          ),
        ),
        Padding(
          padding: .fromLTRB(
            padding.left + 8.0,
            16.0,
            padding.right + 8.0,
            16.0,
          ),
          child: Surface(
            clipBehavior: .antiAlias,
            shape: shapeTheme.applyCorner(corner: shapeTheme.cornerLarge),
            color: colorTheme.surface,
            child: Padding(
              padding: const .all(16.0),
              child: Flex.vertical(
                crossAxisAlignment: .start,
                spacing: 8.0,
                children: [
                  Skeleton.keep(
                    child: Text(
                      "About this app",
                      style: typescaleTheme.titleMediumEmphasized.toTextStyle(
                        color: colorTheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    app.fullDescription,
                    style: typescaleTheme.bodyMedium.toTextStyle(
                      color: colorTheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: .fromLTRB(
            padding.left + 16.0,
            0.0,
            padding.right + 16.0,
            12.0,
          ),
          child: Skeleton.keep(
            child: Text(
              "Similar apps",
              style: typescaleTheme.titleMediumEmphasized.toTextStyle(
                color: colorTheme.onSurface,
              ),
            ),
          ),
        ),
        Padding(
          padding: .only(bottom: padding.bottom + 24.0),
          child: SizedBox(
            height: 196.0,
            child: ListView.separated(
              scrollDirection: .horizontal,
              padding: .fromLTRB(
                padding.left + 8.0,
                0.0,
                padding.right + 8.0,
                0.0,
              ),
              itemCount: similarApps.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8.0),
              itemBuilder: (context, index) {
                final similar = similarApps[index];
                return _SimilarAppCard(
                  app: similar,
                  onTap: () => _openSimilarApp(similar),
                );
              },
            ),
          ),
        ),
      ],
    );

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
              builder: (context, _) => _PrototypeAppBar(
                leading: _BackIconButton(
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text(
                  app.name,
                  style: typescaleTheme.titleLarge.toTextStyle(
                    color: colorTheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
                actions: [
                  _ScreenStateMenu(
                    current: _screenState,
                    onChanged: (state) => setState(() => _screenState = state),
                  ),
                ],
                bottom: _buildPullToRefreshBottom(context, controller),
              ),
            ),
            ...switch (_screenState) {
              .error => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _ErrorStateView(
                    onRetry: () => setState(() => _screenState = .content),
                  ),
                ),
              ],
              .content || .loading => [
                ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) => SliverSkeletonizer(
                    enabled:
                        _screenState == .loading || controller.isRefreshing,
                    child: detailContent,
                  ),
                ),
              ],
            },
          ],
        ),
      ),
    );
  }
}

class const _MetaBadge({required final String label}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return Skeleton.unite(
      child: Surface(
        clipBehavior: .antiAlias,
        shape: shapeTheme.applyCorner(corner: shapeTheme.cornerSmall),
        color: colorTheme.surfaceContainerHighest,
        child: Padding(
          padding: const .symmetric(horizontal: 8.0, vertical: 4.0),
          child: Text(
            label,
            style: typescaleTheme.labelSmall.toTextStyle(
              color: colorTheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class const _ScreenshotPreviewCard({
  required final PrototypeAppItem app,
  required final int index,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final shape = shapeTheme.applyCorner(corner: shapeTheme.cornerLarge);
    return Skeleton.unite(
      child: SizedBox(
        width: 132.0,
        child: Surface(
          clipBehavior: .antiAlias,
          shape: shape,
          color: app.color.withValues(alpha: 0.14),
          child: InkWell(
            customBorder: shape,
            overlayColor: WidgetStateLayerColor(
              color: WidgetStatePropertyAll(app.color),
              opacity: stateTheme.asWidgetStateLayerOpacity,
            ),
            onTap: onTap,
            child: Padding(
              padding: const .all(12.0),
              child: Flex.vertical(
                mainAxisAlignment: .center,
                crossAxisAlignment: .center,
                spacing: 8.0,
                children: [
                  Icon(
                    app.icon,
                    size: 36.0,
                    opticalSize: 36.0,
                    color: app.color,
                  ),
                  Text(
                    "Screenshot ${index + 1}",
                    style: typescaleTheme.labelMedium.toTextStyle(
                      color: app.color,
                    ),
                    textAlign: .center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class const _SimilarAppCard({
  required final PrototypeAppItem app,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final category = _categoryBySlug(app.categorySlug);
    final colorTheme = ColorTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final shape = shapeTheme.applyCorner(corner: shapeTheme.cornerLarge);
    return SizedBox(
      width: 160.0,
      child: Surface(
        clipBehavior: .antiAlias,
        shape: shape,
        color: colorTheme.surface,
        child: InkWell(
          customBorder: shape,
          overlayColor: WidgetStateLayerColor(
            color: WidgetStatePropertyAll(colorTheme.onSurface),
            opacity: stateTheme.asWidgetStateLayerOpacity,
          ),
          onTap: onTap,
          child: Padding(
            padding: const .all(12.0),
            child: Flex.vertical(
              crossAxisAlignment: .start,
              children: [
                _AppIconTile(app: app, size: 48.0),
                const SizedBox(height: 10.0),
                Text(
                  app.name,
                  style: typescaleTheme.titleSmall.toTextStyle(
                    color: colorTheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
                Text(
                  category.name,
                  style: typescaleTheme.labelSmall.toTextStyle(
                    color: colorTheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
                const Flexible.tight(child: SizedBox.shrink()),
                Skeleton.ignore(
                  child: SizedBox(
                    width: .infinity,
                    child: _InstallActionButton(app: app, compact: true),
                  ),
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

  final PrototypeAppItem app;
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
    final highContrast = MediaQuery.highContrastOf(context);
    final darkColorTheme = ColorThemeData.fromSeed(
      sourceColor: .fromArgb(0xFF0277FF),
      brightness: .dark,
      contrastLevel: highContrast ? 1.0 : 0.0,
      variant: DynamicSchemeVariant.cmf,
      platform: DynamicSchemePlatform.phone,
      specVersion: DynamicSchemeSpecVersion.spec2026,
    );

    return ColorTheme.replaceWithData(
      data: darkColorTheme,
      child: Builder(
        builder: (context) {
          final colorTheme = ColorTheme.of(context);
          final elevationTheme = ElevationTheme.of(context);
          final shapeTheme = ShapeTheme.of(context);
          final stateTheme = StateTheme.of(context);
          final typescaleTheme = TypescaleTheme.of(context);
          final padding = MediaQuery.paddingOf(context);
          final app = widget.app;
          return Theme(
            data: LegacyThemeFactory.createTheme(
              colorTheme: colorTheme,
              elevationTheme: elevationTheme,
              shapeTheme: shapeTheme,
              stateTheme: stateTheme,
              typescaleTheme: typescaleTheme,
              scaffoldBackgroundColor: colorTheme.surfaceContainerLowest,
            ),
            child: DefaultLocalizedTextStyle(
              style: typescaleTheme.bodyLarge.toTextStyle(
                color: colorTheme.onSurface,
              ),
              child: Scaffold(
                body: Flex.vertical(
                  crossAxisAlignment: .stretch,
                  children: [
                    Padding(
                      padding: .fromLTRB(
                        padding.left + 8.0,
                        padding.top,
                        padding.right + 16.0,
                        0.0,
                      ),
                      child: SizedBox(
                        height: 64.0,
                        child: Flex.horizontal(
                          spacing: 8.0,
                          children: [
                            _BackIconButton(
                              onPressed: () => Navigator.pop(context),
                            ),
                            Flexible.tight(
                              child: Text(
                                "${_currentIndex + 1} / ${app.screenshotCount}",
                                style: typescaleTheme.titleLarge.toTextStyle(
                                  color: colorTheme.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Flexible.tight(
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: app.screenshotCount,
                        onPageChanged: (index) =>
                            setState(() => _currentIndex = index),
                        itemBuilder: (context, index) =>
                            _ZoomableScreenshotPage(app: app, index: index),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ZoomableScreenshotPage extends StatefulWidget {
  const new({required this.app, required this.index});

  final PrototypeAppItem app;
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
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final app = widget.app;

    return Stack(
      children: [
        Align.center(
          child: InteractiveViewer(
            transformationController: _transformController,
            minScale: 1.0,
            maxScale: 4.0,
            onInteractionEnd: (_) => setState(
              () => _scale = _transformController.value.getMaxScaleOnAxis(),
            ),
            child: AspectRatio(
              aspectRatio: 9.0 / 16.0,
              child: Padding(
                padding: const .all(24.0),
                child: Surface(
                  clipBehavior: .antiAlias,
                  shape: shapeTheme.applyCorner(
                    corner: shapeTheme.cornerExtraLarge,
                  ),
                  color: app.color,
                  child: Flex.vertical(
                    mainAxisAlignment: .center,
                    crossAxisAlignment: .center,
                    spacing: 12.0,
                    children: [
                      Icon(
                        app.icon,
                        size: 72.0,
                        opticalSize: 48.0,
                        color: Colors.white,
                      ),
                      Text(
                        app.name,
                        style: typescaleTheme.headlineSmallEmphasized
                            .toTextStyle(color: Colors.white),
                      ),
                      Text(
                        "Screenshot ${widget.index + 1}",
                        style: typescaleTheme.titleMedium.toTextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: padding.right + 16.0,
          bottom: padding.bottom + 24.0,
          child: Flex.horizontal(
            mainAxisSize: .min,
            spacing: 8.0,
            children: [
              SizedTouchTarget(
                minimumSize: const .square(48.0),
                child: IconButton(
                  style: LegacyThemeFactory.createIconButtonStyle(
                    colorTheme: colorTheme,
                    elevationTheme: elevationTheme,
                    shapeTheme: shapeTheme,
                    stateTheme: stateTheme,
                    color: .tonal,
                    tapTargetSize: .shrinkWrap,
                  ),
                  tooltip: "Zoom out",
                  onPressed: _scale > 1.0
                      ? () => _setScale(_scale - 0.5)
                      : null,
                  icon: const Icon(MaterialSymbols.zoom_out_rounded),
                ),
              ),
              SizedTouchTarget(
                minimumSize: const .square(48.0),
                child: IconButton(
                  style: LegacyThemeFactory.createIconButtonStyle(
                    colorTheme: colorTheme,
                    elevationTheme: elevationTheme,
                    shapeTheme: shapeTheme,
                    stateTheme: stateTheme,
                    color: .tonal,
                    tapTargetSize: .shrinkWrap,
                  ),
                  tooltip: "Zoom in",
                  onPressed: _scale < 4.0
                      ? () => _setScale(_scale + 0.5)
                      : null,
                  icon: const Icon(MaterialSymbols.zoom_in_rounded),
                ),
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

class const _AppIconTile({
  required final PrototypeAppItem app,
  required final double size,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final shapeTheme = ShapeTheme.of(context);
    final corner = size >= 72.0
        ? shapeTheme.cornerLarge
        : shapeTheme.cornerMedium;
    return Skeleton.unite(
      child: SizedBox.square(
        dimension: size,
        child: Surface(
          clipBehavior: .antiAlias,
          shape: shapeTheme.applyCorner(corner: corner),
          color: app.color,
          child: Align.center(
            child: Icon(
              app.icon,
              size: size * 0.52,
              opticalSize: (size * 0.52).clamp(20.0, 48.0),
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class const _InstallActionButton({
  required final PrototypeAppItem app,
  required final bool compact,
}) extends StatelessWidget {
  void _openApp() => Toast.show("Opening ${app.name}...", cancelCurrent: true);

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final store = _InstallStoreScope.of(context);
    final status = store.statusOf(app.id);

    ButtonStyle buttonStyle({
      required ButtonColor color,
      ButtonSize size = .small,
    }) => LegacyThemeFactory.createButtonStyle(
      colorTheme: colorTheme,
      elevationTheme: elevationTheme,
      shapeTheme: shapeTheme,
      stateTheme: stateTheme,
      typescaleTheme: typescaleTheme,
      size: size,
      color: color,
      tapTargetSize: .shrinkWrap,
    );

    if (compact) {
      return SizedTouchTarget(
        minimumSize: const .square(48.0),
        child: switch (status) {
          .notInstalled => FilledButton(
            style: buttonStyle(color: .tonal),
            onPressed: () => store.startDownload(app.id),
            child: const Text("Download"),
          ),
          .downloading => OutlinedButton(
            style: buttonStyle(color: .outlined),
            onPressed: () => store.cancelDownload(app.id),
            child: const Text("Cancel"),
          ),
          .downloaded => FilledButton(
            style: buttonStyle(color: .filled),
            onPressed: () => store.install(app.id),
            child: const Text("Install"),
          ),
          .installed => OutlinedButton(
            style: buttonStyle(color: .outlined),
            onPressed: _openApp,
            child: const Text("Open"),
          ),
        },
      );
    }

    return switch (status) {
      .notInstalled => SizedTouchTarget(
        minimumSize: const .square(48.0),
        child: FilledButton(
          style: buttonStyle(color: .filled, size: .medium),
          onPressed: () => store.startDownload(app.id),
          child: const Flex.horizontal(
            mainAxisSize: .min,
            spacing: 8.0,
            children: [
              Icon(
                MaterialSymbols.download_rounded,
                size: 20.0,
                opticalSize: 20.0,
              ),
              Text("Download"),
            ],
          ),
        ),
      ),
      .downloading => SizedTouchTarget(
        minimumSize: const .square(48.0),
        child: OutlinedButton(
          style: buttonStyle(color: .outlined, size: .medium),
          onPressed: () => store.cancelDownload(app.id),
          child: Flex.horizontal(
            mainAxisSize: .min,
            spacing: 10.0,
            children: [
              SizedBox.square(
                dimension: 18.0,
                child: CircularProgressIndicator(
                  value: null,
                  strokeWidth: 2.0,
                  color: colorTheme.onSurfaceVariant,
                ),
              ),
              const Text("Cancel"),
            ],
          ),
        ),
      ),
      .downloaded => SizedTouchTarget(
        minimumSize: const .square(48.0),
        child: FilledButton(
          style: buttonStyle(color: .filled, size: .medium),
          onPressed: () => store.install(app.id),
          child: const Flex.horizontal(
            mainAxisSize: .min,
            spacing: 8.0,
            children: [
              Icon(
                MaterialSymbols.install_mobile_rounded,
                size: 20.0,
                opticalSize: 20.0,
              ),
              Text("Install"),
            ],
          ),
        ),
      ),
      .installed => Flex.horizontal(
        spacing: 12.0,
        children: [
          Flexible.tight(
            child: SizedTouchTarget(
              minimumSize: const .square(48.0),
              child: OutlinedButton(
                style: buttonStyle(color: .outlined, size: .medium),
                onPressed: () => store.uninstall(app.id),
                child: const Text("Uninstall"),
              ),
            ),
          ),
          Flexible.tight(
            child: SizedTouchTarget(
              minimumSize: const .square(48.0),
              child: FilledButton(
                style: buttonStyle(color: .filled, size: .medium),
                onPressed: _openApp,
                child: const Text("Open"),
              ),
            ),
          ),
        ],
      ),
    };
  }
}
