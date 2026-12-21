import 'package:app/flutter.dart';
import 'package:dynamic_color_ffi/dynamic_color.dart' show DynamicColor;
import 'package:flutter/gestures.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:toast/toast.dart';

class App extends StatefulWidget {
  const new({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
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

          final colorTheme = DynamicColor.dynamicColorSchemeWithFallback(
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
    // const MeasurementTheme.mergeWithData(data: .from(space100: 4.0)),
    // const ShapeTheme.mergeWithData(data: .from(cornerFamily: .cut)),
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

  Widget _buildApp(BuildContext context) => RawMaterialApp(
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
    home: const HomeScreen(),
  );

  @override
  Widget build(BuildContext context) {
    final appBuilder = Builder(key: GlobalObjectKey(this), builder: _buildApp);
    return _buildThemes(context, appBuilder);
  }

  static const _variant = DynamicSchemeVariant.cmf;
  static const _platform = DynamicSchemePlatform.phone;
  static const _specVersion = DynamicSchemeSpecVersion.spec2026;
  static const _typography = TypographyDefaults.expressive2026;
}

class OnboardingView extends StatefulWidget {
  const new({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  @override
  Widget build(BuildContext context) => const Placeholder();
}

class HomeScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Set<String> _installedAppIds = {};

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    // const height = 64.0;
    // final extent = padding.top + height;
    final Widget list = SliverPadding(
      padding: .fromLTRB(
        padding.left + 8.0,
        4.0,
        padding.right + 8.0,
        padding.bottom + 16.0,
      ),
      sliver: SliverList.separated(
        itemCount: _pocApps.length,
        separatorBuilder: (context, index) => const SizedBox(height: 2.0),
        itemBuilder: (context, index) {
          final app = _pocApps[index];
          final isInstalled = _installedAppIds.contains(app.id);
          return _AppListItem(
            key: ValueKey(app.id),
            app: app,
            isFirst: index == 0,
            isLast: index == _pocApps.length - 1,
            isInstalled: isInstalled,
            onTap: () {},
            onActionPressed: () => setState(() {
              if (isInstalled) {
                Toast.show("Opening ${app.id}...", cancelCurrent: true);
                _installedAppIds.remove(app.id);
              } else {
                Toast.show("Installing ${app.id}...", cancelCurrent: true);
                _installedAppIds.add(app.id);
              }
            }),
          );
        },
      ),
    );
    return Scaffold(
      body: DefaultPullToRefresh(
        onRefresh: () => .delayed(const .new(seconds: 3)),
        builder: (context, controller) => CustomScrollView(
          physics: AlwaysScrollableScrollPhysics(
            parent: controller.createScrollPhysics(),
          ),
          slivers: [
            // SliverHeader(
            //   minExtent: extent,
            //   maxExtent: extent,
            //   builder: (context, shrinkOffset, overlapsContent) => SizedBox(
            //     width: .infinity,
            //     height: extent,
            //     child: Padding(
            //       padding: .only(top: padding.top),
            //       child: SizedBox(
            //         height: height,
            //         child: SearchAppBarRowLayout(
            //           searchBar: SearchBar(onTap: () {}),
            //         ),
            //       ),
            //     ),
            //   ),
            // ),
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) => HomeAppBar(
                bottom: buildBottomPullToRefresh(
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
                ),
              ),
            ),
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) => SliverSkeletonizer(
                enabled: controller.isRefreshing,
                child: list,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class const _PocApp({
  required final String id,
  required final String name,
  required final String category,
  required final String description,
  required final String monogram,
  required final Color iconColor,
});

const _pocApps = <_PocApp>[
  _PocApp(
    id: "ru.itmo.students",
    name: "ITMO.Students",
    category: "Tools",
    description: "Schedule, grades, campus map, and digital student ID",
    monogram: "IS",
    iconColor: Color(0xFF1E56E5),
  ),
  _PocApp(
    id: "ru.tbank.app",
    name: "T-Bank",
    category: "Finance",
    description: "Mobile banking, instant transfers, investments, and cashback",
    monogram: "TB",
    iconColor: Color(0xFFB45309),
  ),
  _PocApp(
    id: "ru.dublgis.dgismobile",
    name: "2GIS",
    category: "Transport",
    description: "Offline city maps, navigation, and public transit routes",
    monogram: "2G",
    iconColor: Color(0xFF15803D),
  ),
  _PocApp(
    id: "ru.rostel.gosuslugi",
    name: "Gosuslugi",
    category: "Government",
    description: "Digital documents, appointments, and public services",
    monogram: "GS",
    iconColor: Color(0xFF0066CC),
  ),
  _PocApp(
    id: "ru.yandex.taxi",
    name: "Yandex Go",
    category: "Transport",
    description: "Rides, scooters, transit, and express city delivery",
    monogram: "YG",
    iconColor: Color(0xFFC2410C),
  ),
  _PocApp(
    id: "ru.sberbankmobile",
    name: "SberOnline",
    category: "Finance",
    description: "Payments, savings, cards, and everyday finances",
    monogram: "SB",
    iconColor: Color(0xFF047857),
  ),
  _PocApp(
    id: "io.anuken.mindustry",
    name: "Mindustry",
    category: "Games",
    description: "Factory-building tower defense and resource logistics",
    monogram: "MN",
    iconColor: Color(0xFF6D28D9),
  ),
  _PocApp(
    id: "com.gnivc.selfemployed",
    name: "My Tax",
    category: "Government",
    description: "Self-employed receipts, income tracking, and tax filings",
    monogram: "MT",
    iconColor: Color(0xFF0369A1),
  ),
  _PocApp(
    id: "ru.rzd.pass",
    name: "RZD Tickets",
    category: "Transport",
    description: "Train timetables, seat maps, and mobile boarding passes",
    monogram: "RZ",
    iconColor: Color(0xFFB91C1C),
  ),
  _PocApp(
    id: "ru.itmo.calc",
    name: "Calculator Pro",
    category: "Tools",
    description: "Scientific graphing, unit converter, and matrix solver",
    monogram: "CP",
    iconColor: Color(0xFF4338CA),
  ),
  _PocApp(
    id: "com.example.puzzle2048",
    name: "2048 Classic",
    category: "Games",
    description: "Minimalist number puzzle with daily challenges",
    monogram: "20",
    iconColor: Color(0xFF9A3412),
  ),
  _PocApp(
    id: "ru.vtb24.mobilebanking",
    name: "VTB Online",
    category: "Finance",
    description: "Instant transfers, virtual cards, and expense analytics",
    monogram: "VT",
    iconColor: Color(0xFF1D4ED8),
  ),
  _PocApp(
    id: "ru.itmo.qrscanner",
    name: "QR Scanner",
    category: "Tools",
    description: "Fast barcode and QR reader with Wi-Fi and link actions",
    monogram: "QR",
    iconColor: Color(0xFF0F766E),
  ),
  _PocApp(
    id: "ru.spb.parking",
    name: "City Parking",
    category: "Government",
    description: "Find parking zones and pay municipal sessions in seconds",
    monogram: "PK",
    iconColor: Color(0xFF0E7490),
  ),
  _PocApp(
    id: "com.shatteredpixel.dungeon",
    name: "Pixel Dungeon",
    category: "Games",
    description: "Turn-based roguelike adventure with procedural levels",
    monogram: "PD",
    iconColor: Color(0xFF7E22CE),
  ),
];

class const _AppListItem({
  super.key,
  required final _PocApp app,
  final bool isFirst = false,
  final bool isLast = false,
  final bool isInstalled = false,
  final VoidCallback? onTap,
  final VoidCallback? onActionPressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return ListItemContainer(
      isFirst: isFirst,
      isLast: isLast,
      child: ListItemInteraction(
        onTap: onTap,
        child: ListItemLayout(
          leading: Skeleton.unite(
            child: SizedBox.square(
              dimension: 56.0,
              child: Surface(
                clipBehavior: .antiAlias,
                shape: shapeTheme.applyCorner(corner: shapeTheme.cornerMedium),
                color: app.iconColor,
                child: Align.center(
                  child: Text(
                    app.monogram,
                    textAlign: .center,
                    style: typescaleTheme.titleLargeEmphasized.toTextStyle(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
          overline: Text(app.category, maxLines: 1, overflow: .ellipsis),
          label: Text(app.name, maxLines: 1, overflow: .ellipsis),
          supporting: Text(app.description, maxLines: 2, overflow: .ellipsis),
          trailing: Skeleton.ignore(
            child: SizedTouchTarget(
              minimumSize: const .square(48.0),
              child: FilledButton(
                style: LegacyThemeFactory.createButtonStyle(
                  colorTheme: colorTheme,
                  elevationTheme: elevationTheme,
                  shapeTheme: shapeTheme,
                  stateTheme: stateTheme,
                  typescaleTheme: typescaleTheme,
                  size: .small,
                  color: isInstalled ? .filled : .outlined,
                  tapTargetSize: .shrinkWrap,
                ),
                onPressed: onActionPressed,
                child: Text(isInstalled ? "Open" : "Get"),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class const HomeAppBar({super.key, final PreferredSizeWidget? bottom})
    extends StatefulWidget {
  @override
  State<HomeAppBar> createState() => _HomeAppBarState();
}

class _HomeAppBarState extends State<HomeAppBar> {
  late EdgeInsets _padding;
  PreferredSizeWidget? get _bottom => widget.bottom;
  late double _bottomHeight;
  late double _extent;

  void _updateGeometry() {
    _bottomHeight = _bottom?.preferredSize.height ?? 0.0;
    _extent = _padding.top + _height + _bottomHeight;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _padding = MediaQuery.paddingOf(context);
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _updateGeometry();
    return SliverHeader(
      minExtent: _extent,
      maxExtent: _extent,
      pinned: true,
      builder: (context, shrinkOffset, overlapsContent) {
        final colorTheme = ColorTheme.of(context);
        final elevationTheme = ElevationTheme.of(context);
        final shapeTheme = ShapeTheme.of(context);
        final stateTheme = StateTheme.of(context);
        final typescaleTheme = TypescaleTheme.of(context);
        return SizedBox(
          width: .infinity,
          height: _extent,
          child: Surface(
            color: colorTheme.surfaceContainer,
            child: Padding(
              padding: .only(top: _padding.top),
              child: Flex.vertical(
                crossAxisAlignment: .stretch,
                children: [
                  // SizedBox(
                  //   height: _height,
                  //   child: SearchAppBarRowLayout(searchBar: SearchBar()),
                  // ),
                  SizedBox(
                    height: _height,
                    child: Flex.horizontal(
                      children: [
                        const SizedBox(width: 24.0),
                        Flexible.tight(
                          child: Text(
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
                              color: .filled,
                              containerColor:
                                  colorTheme.surfaceContainerHighest,
                              contentColor: colorTheme.onSurfaceVariant,
                              tapTargetSize: .shrinkWrap,
                            ),
                            onPressed: () {},
                            child: const Flex.horizontal(
                              mainAxisSize: .min,
                              spacing: 8.0,
                              children: [
                                SearchSparkIcon(opticalSize: 20.0),
                                Text("Search"),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8.0),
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
                            onPressed: () {},
                            icon: const MoreVertIcon(),
                          ),
                        ),
                        const SizedBox(width: 8.0),
                      ],
                    ),
                  ),
                  if (_bottom case final bottom?)
                    SizedBox(
                      width: .infinity,
                      height: _bottomHeight,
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
