import 'dart:async';
import 'dart:math' as math;

import 'package:app/features/onboarding/presentation/onboarding_page.dart';
import 'package:app/features/settings/presentation/settings_page.dart';
import 'package:app/flutter.dart';
import 'package:dynamic_color_ffi/dynamic_color.dart' as dynamic_color;
import 'package:flutter/gestures.dart';
import 'package:material/material_color_utilities.dart';
import 'package:motor/motor.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:toast/toast.dart';

class VendingApp extends StatefulWidget {
  const new({super.key});

  @override
  State<VendingApp> createState() => _VendingAppState();
}

class _VendingAppState extends State<VendingApp> {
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
    home: const SettingsPage(),
  );

  @override
  Widget build(BuildContext context) => VendingTheme(
    child: Builder(key: GlobalObjectKey(this), builder: _buildApp),
  );
}

class const VendingTheme({super.key, required final Widget child})
    extends StatefulWidget {
  @override
  State<VendingTheme> createState() => _VendingThemeState();
}

class _VendingThemeState extends State<VendingTheme> {
  Widget _buildTypefaceTheme(BuildContext context, Widget child) =>
      TypefaceTheme.replaceWithData(
        data: TypefaceThemeData.defaults(overrides: _typography.typeface),
        child: child,
      );

  Widget _buildReferenceThemes(BuildContext context, Widget child) =>
      CombiningBuilder(
        useOuterContext: true,
        builders: [_buildTypefaceTheme],
        child: child,
      );

  Widget _buildColorTheme(BuildContext context, Widget child) {
    final brightness =
        Brightness.light ?? MediaQuery.platformBrightnessOf(context);
    final highContrast = MediaQuery.highContrastOf(context);
    final contrastLevel = highContrast ? 1.0 : 0.0;

    final fallbackScheme = DynamicScheme.withDefaults(
      sourceColor: .fromArgb(0xFF0277FF),
      isDark: brightness == .dark,
      contrastLevel: contrastLevel,
      variant: _variant,
      platform: .phone,
      specVersion: .spec2026,
    );

    final colorTheme =
        // ColorThemeData.fromDynamicScheme(fallbackScheme) ??
        dynamic_color.DynamicColor.dynamicColorSchemeWithFallback(
          fallbackScheme,
        ).toColorTheme();

    return ColorTheme.replaceWithData(data: colorTheme, child: child);
  }

  Widget _buildSpringTheme(BuildContext context, Widget child) =>
      SpringTheme(data: const .defaultsExpressive(), child: child);

  Widget _buildTypescaleTheme(BuildContext context, Widget child) =>
      TypescaleTheme.replaceWithData(
        data: .defaultsOf(context, overrides: _typography.typescale),
        child: child,
      );

  Widget _buildSystemThemes(BuildContext context, Widget child) =>
      CombiningBuilder(
        useOuterContext: true,
        builders: [_buildColorTheme, _buildSpringTheme, _buildTypescaleTheme],
        child: child,
      );

  Widget _buildComponentThemes(BuildContext context, Widget child) => child;

  Widget _buildLegacyThemes(BuildContext context, Widget child) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return Theme(
      data: LegacyThemeFactory.createTheme(
        colorTheme: colorTheme,
        elevationTheme: elevationTheme,
        shapeTheme: shapeTheme,
        stateTheme: stateTheme,
        typescaleTheme: typescaleTheme,
        scaffoldBackgroundColor: colorTheme.surfaceContainer,
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) => CombiningBuilder(
    useOuterContext: false,
    builders: [
      _buildReferenceThemes,
      _buildSystemThemes,
      _buildComponentThemes,
      _buildLegacyThemes,
    ],
    child: widget.child,
  );

  static const _variant = DynamicSchemeVariant.cmf;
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
    final colorTheme = ColorTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverPassthrough(
            child: Surface(
              color: colorTheme.surface,
              child: BoxToSliverPassthrough(
                sliver: SliverList.separated(
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 2.0),
                  itemBuilder: (context, index) => const AppListItem(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _AppListItemPhase { collapsed, expanded }

final class const _BoundedSingleConverter(final MotionDimension _dimension)
    extends SingleMotionConverter {
  @override
  List<MotionDimension> get dimensions => [_dimension];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _BoundedSingleConverter && other._dimension == _dimension;

  @override
  int get hashCode => Object.hash(runtimeType, _dimension);
}

class const AppListItem({super.key}) extends StatefulWidget {
  @override
  State<AppListItem> createState() => _AppListItemState();
}

class _AppListItemState extends State<AppListItem>
    with SingleTickerProviderStateMixin {
  late ColorThemeData _colorTheme;
  late ElevationThemeData _elevationTheme;
  late ShapeThemeData _shapeTheme;
  late SpringThemeData _springTheme;
  late StateThemeData _stateTheme;
  late TypescaleThemeData _typescaleTheme;

  static const _collapsedMargin = EdgeInsets.zero;
  static const _expandedMargin = EdgeInsets.symmetric(horizontal: 8.0);
  static const _opacityConverter = _BoundedSingleConverter(.bounded(0.0, 1.0));

  static final _expandedFractionTrack = Track<double>(
    .single,
    initial: 0.0,
    debugLabel: "appListItem.expandedFraction",
  );

  static final _containerMarginTrack = Track<EdgeInsets>(
    .edgeInsets,
    initial: _collapsedMargin,
    debugLabel: "appListItem.containerMargin",
  );
  static final _containerShapeFractionTrack = Track<double>(
    const _BoundedSingleConverter(.bounded(0.0, .infinity)),
    initial: 0.0,
    debugLabel: "appListItem.shapeFraction",
  );
  static final _containerColorTrack = Track<Color>(
    .colorRgb,
    debugLabel: "appListItem.containerColor",
  );
  static final _buttonContainerColorTrack = Track<Color>(
    .colorRgb,
    debugLabel: "appListItem.buttonContainerColor",
  );
  static final _headerCrossfadeTrack = Track<double>(
    _opacityConverter,
    initial: 0.0,
    debugLabel: "appListItem.headerCrossfade",
  );
  static final _badgesOpacityTrack = Track<double>(
    _opacityConverter,
    initial: 0.0,
    debugLabel: "appListItem.badgesOpacity",
  );
  static final _descriptionOpacityTrack = Track<double>(
    _opacityConverter,
    initial: 0.0,
    debugLabel: "appListItem.descriptionOpacity",
  );
  static final _screenshotsOpacityTrack = Track<double>(
    _opacityConverter,
    initial: 0.0,
    debugLabel: "appListItem.screenshotsOpacity",
  );

  var _phase = _AppListItemPhase.collapsed;
  var _initialized = false;

  late final PhaseTrackController<_AppListItemPhase> _controller;
  late final Listenable _containerListenable;
  late final Animation<double> _expandedHeaderOpacity;
  late final Animation<double> _collapsedHeaderOpacity;

  late Color _collapsedContainerColor;
  late Color _expandedContainerColor;
  late ShapeBorder _collapsedContainerShape;
  late ShapeBorder _expandedContainerShape;
  late Color _collapsedButtonContainerColor;
  late Color _expandedButtonContainerColor;

  void _toggleExpanded() {
    setState(() {
      _phase = switch (_phase) {
        .collapsed => .expanded,
        .expanded => .collapsed,
      };
    });
    unawaited(_controller.goToPhase(_phase));
  }

  @override
  void initState() {
    super.initState();
    _controller = PhaseTrackController<_AppListItemPhase>(
      vsync: this,
      velocityTracking: const .off(),
      debugLabel: "appListItem",
    );
    _containerListenable = Listenable.merge([
      _controller.animationOf(_containerMarginTrack),
      _controller.animationOf(_containerShapeFractionTrack),
      _controller.animationOf(_containerColorTrack),
    ]);
    _expandedHeaderOpacity = _controller.animationOf(_headerCrossfadeTrack);
    _collapsedHeaderOpacity = ReverseAnimation(_expandedHeaderOpacity);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _colorTheme = ColorTheme.of(context);
    _elevationTheme = ElevationTheme.of(context);
    _shapeTheme = ShapeTheme.of(context);
    _springTheme = SpringTheme.of(context);
    _stateTheme = StateTheme.of(context);
    _typescaleTheme = TypescaleTheme.of(context);

    _collapsedContainerShape = _shapeTheme.applyCorner(
      corner: _shapeTheme.cornerLarge,
    );
    _expandedContainerShape = _shapeTheme.applyCorner(
      corner: _shapeTheme.cornerLarge,
    );
    _collapsedContainerColor = _colorTheme.surfaceContainer.withValues(
      alpha: 0.0,
    );
    _expandedContainerColor = _colorTheme.surfaceContainer;
    _collapsedButtonContainerColor = _colorTheme.surfaceContainer;
    _expandedButtonContainerColor = _colorTheme.surfaceContainerLow;

    final defaultSpatial = SpringMotion(_springTheme.defaultSpatial);
    final fastSpatial = SpringMotion(_springTheme.fastSpatial);
    final fastEffects = SpringMotion(_springTheme.fastEffects);
    final defaultEffects = SpringMotion(_springTheme.defaultEffects);
    final slowEffects = SpringMotion(_springTheme.slowEffects);

    const collapsedDelay = Duration(milliseconds: 50);

    final timeline = TrackPhaseTimeline<_AppListItemPhase>({
      .collapsed: [
        _expandedFractionTrack([
          const .hold(collapsedDelay),
          .to(0.0, motion: defaultSpatial),
        ]),
        _containerMarginTrack([
          const .hold(collapsedDelay),
          .to(_collapsedMargin, motion: defaultSpatial),
        ]),
        _containerShapeFractionTrack([
          const .hold(collapsedDelay),
          .to(0.0, motion: defaultSpatial),
        ]),
        _containerColorTrack([
          const .hold(collapsedDelay),
          .to(_collapsedContainerColor, motion: defaultEffects),
        ]),
        _buttonContainerColorTrack([
          const .hold(collapsedDelay),
          .to(_collapsedButtonContainerColor, motion: defaultEffects),
        ]),
        _headerCrossfadeTrack([
          const .hold(collapsedDelay),
          .to(0.0, motion: defaultEffects),
        ]),
        _badgesOpacityTrack([.to(0.0, motion: fastEffects)]),
        _descriptionOpacityTrack([.to(0.0, motion: fastEffects)]),
        _screenshotsOpacityTrack([.to(0.0, motion: fastEffects)]),
      ],
      .expanded: [
        _expandedFractionTrack([.to(1.0, motion: defaultSpatial)]),
        _containerMarginTrack([.to(_expandedMargin, motion: defaultSpatial)]),
        _containerShapeFractionTrack([.to(1.0, motion: defaultSpatial)]),
        _containerColorTrack([
          .to(_expandedContainerColor, motion: defaultEffects),
        ]),
        _buttonContainerColorTrack([
          .to(_expandedButtonContainerColor, motion: defaultEffects),
        ]),
        _headerCrossfadeTrack([.to(1.0, motion: defaultEffects)]),
        _badgesOpacityTrack([
          const .hold(.new(milliseconds: 150)),
          .to(1.0, motion: defaultEffects),
        ]),
        _descriptionOpacityTrack([
          const .hold(.new(milliseconds: 175)),
          .to(1.0, motion: defaultEffects),
        ]),
        _screenshotsOpacityTrack([
          const .hold(.new(milliseconds: 200)),
          .to(1.0, motion: slowEffects),
        ]),
      ],
    });

    _controller.setTimeline(timeline);
    if (!_initialized) {
      _initialized = true;
      final isExpanded = _phase == .expanded;
      _controller.set([
        _expandedFractionTrack.value(isExpanded ? 1.0 : 0.0),
        _containerMarginTrack.value(
          isExpanded ? _expandedMargin : _collapsedMargin,
        ),
        _containerShapeFractionTrack.value(isExpanded ? 1.0 : 0.0),
        _containerColorTrack.value(
          isExpanded ? _expandedContainerColor : _collapsedContainerColor,
        ),
        _buttonContainerColorTrack.value(
          isExpanded
              ? _expandedButtonContainerColor
              : _collapsedButtonContainerColor,
        ),
        _headerCrossfadeTrack.value(isExpanded ? 1.0 : 0.0),
        _badgesOpacityTrack.value(isExpanded ? 1.0 : 0.0),
        _descriptionOpacityTrack.value(isExpanded ? 1.0 : 0.0),
        _screenshotsOpacityTrack.value(isExpanded ? 1.0 : 0.0),
      ]);
    } else if (_controller.isAnimating) {
      unawaited(_controller.goToPhase(_phase));
    } else {
      _controller.set([
        _containerColorTrack.value(
          _phase == .expanded
              ? _expandedContainerColor
              : _collapsedContainerColor,
        ),
        _buttonContainerColorTrack.value(
          _phase == .expanded
              ? _expandedButtonContainerColor
              : _collapsedButtonContainerColor,
        ),
      ]);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _containerListenable,
    builder: (context, child) {
      final containerShape = ShapeBorder.lerp(
        _collapsedContainerShape,
        _expandedContainerShape,
        _controller.value(_containerShapeFractionTrack),
      );
      return Padding(
        padding: _controller.value(_containerMarginTrack),
        child: Surface(
          clipBehavior: .antiAlias,
          color: _controller.value(_containerColorTrack),
          shape: containerShape,
          child: InkWell(
            customBorder: containerShape,
            overlayColor: WidgetStateLayerColor(
              color: .all(_colorTheme.onSurface),
              opacity: _stateTheme.asWidgetStateLayerOpacity,
            ),
            onTap: () {},
            child: child,
          ),
        ),
      );
    },
    child: AnimatedExpandableLayout(
      expandedFraction: _controller.animationOf(_expandedFractionTrack),
      header: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48.0),
        child: Padding(
          padding: const .symmetric(horizontal: 16.0, vertical: 10.0),
          child: Flex.horizontal(
            spacing: 12.0,
            children: [
              Skeleton.leaf(
                child: SizedBox.square(
                  dimension: 56.0,
                  child: Surface(
                    shape: _shapeTheme.applyCorner(
                      corner: _shapeTheme.cornerSmall,
                    ),
                    color: _colorTheme.surfaceContainerLowest,
                  ),
                ),
              ),
              Flexible.tight(
                child: _HeaderContentLayout(
                  expandedFraction: _controller.animationOf(
                    _expandedFractionTrack,
                  ),
                  containerMargin: _controller.animationOf(
                    _containerMarginTrack,
                  ),
                  collapsedMargin: _collapsedMargin,
                  expandedMargin: _expandedMargin,
                  collapsedLabel: FadeTransition(
                    opacity: _collapsedHeaderOpacity,
                    child: Text(
                      "my.itmo",
                      style: _typescaleTheme.bodyLargeEmphasized.toTextStyle(
                        color: _colorTheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: .ellipsis,
                    ),
                  ),
                  collapsedSupportingText: FadeTransition(
                    opacity: _collapsedHeaderOpacity,
                    child: Text(
                      "Образование · 0+",
                      style: _typescaleTheme.bodySmall.toTextStyle(
                        color: _colorTheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: .ellipsis,
                    ),
                  ),
                  expandedLabel: FadeTransition(
                    opacity: _expandedHeaderOpacity,
                    child: Text(
                      "my.itmo",
                      style: _typescaleTheme.titleLargeEmphasized.toTextStyle(
                        color: _colorTheme.onSurface,
                      ),
                      maxLines: 2,
                      overflow: .ellipsis,
                    ),
                  ),
                ),
              ),
              Skeleton.ignore(
                child: SizedTouchTarget(
                  minimumSize: const .square(48.0),
                  child: ListenableBuilder(
                    listenable: _controller.animationOf(
                      _buttonContainerColorTrack,
                    ),
                    builder: (context, child) => IconButton(
                      style: LegacyThemeFactory.createIconButtonStyle(
                        colorTheme: _colorTheme,
                        elevationTheme: _elevationTheme,
                        shapeTheme: _shapeTheme,
                        stateTheme: _stateTheme,
                        size: .small,
                        shape: .round,
                        width: .narrow,
                        color: .standard,
                        containerColor: _controller.value(
                          _buttonContainerColorTrack,
                        ),
                        tapTargetSize: .shrinkWrap,
                      ),
                      onPressed: _toggleExpanded,
                      icon: child!,
                    ),
                    child: _phase == .expanded
                        ? const ExpandLessIcon()
                        : const ExpandMoreIcon(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      content: OverflowBox(
        alignment: .center,
        minHeight: 0.0,
        maxHeight: .infinity,
        child: ListenableBuilder(
          listenable: _controller.animationOf(_containerMarginTrack),
          builder: (context, child) => Padding(
            padding: _expandedMargin - _controller.value(_containerMarginTrack),
            child: child,
          ),
          child: Flex.vertical(
            mainAxisSize: .min,
            children: [
              FadeTransition(
                opacity: _controller.animationOf(_badgesOpacityTrack),
                child: const Padding(
                  padding: .fromLTRB(16.0, 0.0, 16.0, 0.0),
                  child: Flex.horizontal(
                    spacing: 8.0,
                    children: [
                      _AppListItemBadge(label: Text("0+")),
                      _AppListItemBadge(
                        icon: Icon(MaterialSymbols.category, fill: 1.0),
                        label: Text("Education"),
                      ),
                      _AppListItemBadge(
                        icon: Icon(MaterialSymbols.person, fill: 1.0),
                        label: Text("Университет ИТМО"),
                      ),
                    ],
                  ),
                ),
              ),
              FadeTransition(
                opacity: _controller.animationOf(_descriptionOpacityTrack),
                child: Padding(
                  padding: const .fromLTRB(24.0, 12.0, 24.0, 0.0),
                  child: Text(
                    "Lorem ipsum dolor sit amet, consectetur adipiscing elit, "
                    "sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.",
                    style: _typescaleTheme.bodyMedium.toTextStyle(
                      color: _colorTheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              FadeTransition(
                opacity: _controller.animationOf(_screenshotsOpacityTrack),
                child: SizedBox(
                  height: 205.0,
                  child: SingleChildScrollView(
                    scrollDirection: .horizontal,
                    padding: const .fromLTRB(16.0, 12.0, 16.0, 16.0),
                    child: Flex.horizontal(
                      spacing: 8.0,
                      children: List.generate(
                        5,
                        (index) => AspectRatio(
                          aspectRatio: 9.0 / 16.0,
                          child: Surface(
                            shape: _shapeTheme.applyCorner(
                              corner: _shapeTheme.cornerLargeIncreased,
                            ),
                            color: _colorTheme.surfaceContainerLowest,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class const _AppListItemBadge({
  final VoidCallback? onTap,
  final Widget? icon,
  required final Widget label,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final springTheme = SpringTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    const iconSize = 16.0;

    return SizedTouchTarget(
      minimumSize: const .square(48.0),
      child: FilledButton(
        style: ButtonStyle(
          tapTargetSize: .shrinkWrap,
          animationDuration: .zero,
          minimumSize: const WidgetStatePropertyAll(Size(0.0, 24.0)),
          maximumSize: const WidgetStatePropertyAll(.infinite),
          padding: const WidgetStatePropertyAll(
            .symmetric(horizontal: 8.0, vertical: 4.0),
          ),
          backgroundColor: WidgetStatePropertyAll(
            colorTheme.surfaceContainerLow,
          ),
          overlayColor: WidgetStateLayerColor(
            color: WidgetStatePropertyAll(colorTheme.onSurfaceVariant),
            opacity: stateTheme.asWidgetStateLayerOpacity,
          ),
        ),
        onPressed: onTap,
        child: Flex.horizontal(
          spacing: 4.0,
          children: [
            if (icon case final icon?)
              IconTheme.mergeWithData(
                data: .from(
                  opticalSize: iconSize,
                  size: iconSize,
                  color: colorTheme.onSurfaceVariant,
                ),
                child: icon,
              ),
            if (label case final label)
              DefaultTextStyle(
                style: typescaleTheme.labelSmall.toTextStyle(
                  color: colorTheme.onSurfaceVariant,
                ),
                child: label,
              ),
          ],
        ),
      ),
    );
  }
}

enum _HeaderTextSlot { collapsedLabel, collapsedSupportingText, expandedLabel }

class const _HeaderContentLayout({
  required final ValueListenable<double> expandedFraction,
  required final ValueListenable<EdgeInsets> containerMargin,
  final EdgeInsets collapsedMargin = .zero,
  required final EdgeInsets expandedMargin,
  required final Widget collapsedLabel,
  required final Widget collapsedSupportingText,
  required final Widget expandedLabel,
}) extends SlottedMultiChildRenderObjectWidget<_HeaderTextSlot, RenderBox> {
  @override
  Iterable<_HeaderTextSlot> get slots => _HeaderTextSlot.values;

  @override
  Widget? childForSlot(_HeaderTextSlot slot) => switch (slot) {
    .collapsedLabel => collapsedLabel,
    .collapsedSupportingText => collapsedSupportingText,
    .expandedLabel => expandedLabel,
  };

  @override
  _RenderHeaderContentLayout createRenderObject(BuildContext context) =>
      _RenderHeaderContentLayout(
        expandedFraction: expandedFraction,
        containerMargin: containerMargin,
        collapsedMargin: collapsedMargin,
        expandedMargin: expandedMargin,
        textDirection: Directionality.maybeOf(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderHeaderContentLayout renderObject,
  ) {
    renderObject
      ..expandedFraction = expandedFraction
      ..containerMargin = containerMargin
      ..collapsedMargin = collapsedMargin
      ..expandedMargin = expandedMargin
      ..textDirection = Directionality.maybeOf(context);
  }
}

class _RenderHeaderContentLayout({
  required var ValueListenable<double> _expandedFraction,
  required var ValueListenable<EdgeInsets> _containerMargin,
  required var EdgeInsets _collapsedMargin,
  required var EdgeInsets _expandedMargin,
  var TextDirection? _textDirection,
}) extends RenderBox
    with SlottedContainerRenderObjectMixin<_HeaderTextSlot, RenderBox> {
  ValueListenable<double> get expandedFraction => _expandedFraction;
  set expandedFraction(ValueListenable<double> value) {
    if (_expandedFraction == value) return;
    if (attached) {
      _expandedFraction.removeListener(markNeedsLayout);
    }
    _expandedFraction = value;
    if (attached) {
      _expandedFraction.addListener(markNeedsLayout);
    }
    markNeedsLayout();
  }

  ValueListenable<EdgeInsets> get containerMargin => _containerMargin;
  set containerMargin(ValueListenable<EdgeInsets> value) {
    if (_containerMargin == value) return;
    if (attached) {
      _containerMargin.removeListener(markNeedsLayout);
    }
    _containerMargin = value;
    if (attached) {
      _containerMargin.addListener(markNeedsLayout);
    }
    markNeedsLayout();
  }

  EdgeInsets get collapsedMargin => _collapsedMargin;
  set collapsedMargin(EdgeInsets value) {
    if (_collapsedMargin == value) return;
    _collapsedMargin = value;
    markNeedsLayout();
  }

  EdgeInsets get expandedMargin => _expandedMargin;
  set expandedMargin(EdgeInsets value) {
    if (_expandedMargin == value) return;
    _expandedMargin = value;
    markNeedsLayout();
  }

  TextDirection? get textDirection => _textDirection;
  set textDirection(TextDirection? value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox? get _collapsedLabel => childForSlot(.collapsedLabel);
  RenderBox? get _collapsedSupportingText =>
      childForSlot(.collapsedSupportingText);
  RenderBox? get _expandedLabel => childForSlot(.expandedLabel);

  double get _collapsedWidthDelta =>
      (containerMargin.value - collapsedMargin).horizontal;

  double get _expandedWidthDelta =>
      -(expandedMargin - containerMargin.value).horizontal;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    expandedFraction.addListener(markNeedsLayout);
    containerMargin.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    expandedFraction.removeListener(markNeedsLayout);
    containerMargin.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    math.max(
      _collapsedLabel?.getMinIntrinsicWidth(height) ?? 0.0,
      _collapsedSupportingText?.getMinIntrinsicWidth(height) ?? 0.0,
    ),
    _expandedLabel?.getMinIntrinsicWidth(height) ?? 0.0,
  );

  @override
  double computeMaxIntrinsicWidth(double height) => math.max(
    math.max(
      _collapsedLabel?.getMaxIntrinsicWidth(height) ?? 0.0,
      _collapsedSupportingText?.getMaxIntrinsicWidth(height) ?? 0.0,
    ),
    _expandedLabel?.getMaxIntrinsicWidth(height) ?? 0.0,
  );

  double _computeIntrinsicHeight(
    double width,
    double Function(RenderBox child, double width) measure,
  ) {
    final collapsedWidth = width.isFinite
        ? math.max(0.0, width + _collapsedWidthDelta)
        : double.infinity;
    final expandedWidth = width.isFinite
        ? math.max(0.0, width + _expandedWidthDelta)
        : double.infinity;
    final collapsedHeight =
        (_collapsedLabel != null
            ? measure(_collapsedLabel!, collapsedWidth)
            : 0.0) +
        (_collapsedSupportingText != null
            ? measure(_collapsedSupportingText!, collapsedWidth)
            : 0.0);
    final expandedHeight = _expandedLabel != null
        ? measure(_expandedLabel!, expandedWidth)
        : 0.0;
    final t = expandedFraction.value;
    return math.max(
      0.0,
      collapsedHeight + (expandedHeight - collapsedHeight) * t,
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) => _computeIntrinsicHeight(
    width,
    (child, w) => child.getMinIntrinsicHeight(w),
  );

  @override
  double computeMaxIntrinsicHeight(double width) => _computeIntrinsicHeight(
    width,
    (child, w) => child.getMaxIntrinsicHeight(w),
  );

  BoxConstraints _adjustWidth(BoxConstraints constraints, double delta) {
    final minWidth = constraints.minWidth > 0.0
        ? math.max(0.0, constraints.minWidth + delta)
        : 0.0;
    final maxWidth = constraints.hasBoundedWidth
        ? math.max(minWidth, constraints.maxWidth + delta)
        : double.infinity;
    return BoxConstraints(
      minWidth: minWidth,
      maxWidth: maxWidth,
      minHeight: 0.0,
      maxHeight: constraints.maxHeight,
    );
  }

  Size _computeLayout(
    BoxChildLayoutStrategy strategy,
    BoxConstraints constraints,
  ) {
    final collapsedLabel = _collapsedLabel;
    final supportingText = _collapsedSupportingText;
    final expandedLabel = _expandedLabel;

    final collapsedConstraints = _adjustWidth(
      constraints,
      _collapsedWidthDelta,
    );
    final expandedConstraints = _adjustWidth(constraints, _expandedWidthDelta);

    final collapsedLabelSize = collapsedLabel != null
        ? strategy.layoutChildForSize(collapsedLabel, collapsedConstraints)
        : Size.zero;
    final supportingTextSize = supportingText != null
        ? strategy.layoutChildForSize(supportingText, collapsedConstraints)
        : Size.zero;
    final expandedLabelSize = expandedLabel != null
        ? strategy.layoutChildForSize(expandedLabel, expandedConstraints)
        : Size.zero;

    final t = expandedFraction.value;
    final width = constraints.constrainWidth(
      math.max(
        math.max(collapsedLabelSize.width, supportingTextSize.width),
        expandedLabelSize.width,
      ),
    );
    final collapsedHeight =
        collapsedLabelSize.height + supportingTextSize.height;
    final expandedHeight = expandedLabelSize.height;
    final height = constraints.constrainHeight(
      math.max(0.0, collapsedHeight + (expandedHeight - collapsedHeight) * t),
    );
    final size = Size(width, height);

    final boxCenterY = height / 2.0;
    final centerShift = supportingTextSize.height / 2.0;
    final labelCenterY = boxCenterY - centerShift * (1.0 - t);

    final collapsedLabelY = labelCenterY - collapsedLabelSize.height / 2.0;
    final supportingTextY = collapsedLabelY + collapsedLabelSize.height;
    final expandedLabelY = labelCenterY - expandedLabelSize.height / 2.0;

    final isRtl = textDirection == .rtl;
    double startX(double childWidth) => isRtl ? width - childWidth : 0.0;

    if (collapsedLabel != null) {
      strategy.positionChild(
        collapsedLabel,
        Offset(startX(collapsedLabelSize.width), collapsedLabelY),
      );
    }
    if (supportingText != null) {
      strategy.positionChild(
        supportingText,
        Offset(startX(supportingTextSize.width), supportingTextY),
      );
    }
    if (expandedLabel != null) {
      strategy.positionChild(
        expandedLabel,
        Offset(startX(expandedLabelSize.width), expandedLabelY),
      );
    }

    return size;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _computeLayout(.dry, constraints);

  @override
  void performLayout() {
    size = _computeLayout(.wet, constraints);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    void paintChild(RenderBox? child) {
      if (child == null) return;
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }

    paintChild(_collapsedSupportingText);
    paintChild(_collapsedLabel);
    paintChild(_expandedLabel);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    bool hitTestChild(RenderBox? child) {
      if (child == null) return false;
      final childParentData = child.parentData! as BoxParentData;
      return result.addWithPaintOffset(
        offset: childParentData.offset,
        position: position,
        hitTest: (result, transformed) {
          assert(transformed == position - childParentData.offset);
          return child.hitTest(result, position: transformed);
        },
      );
    }

    if (expandedFraction.value >= 0.5) {
      if (hitTestChild(_expandedLabel)) return true;
      if (hitTestChild(_collapsedLabel)) return true;
      if (hitTestChild(_collapsedSupportingText)) return true;
    } else {
      if (hitTestChild(_collapsedLabel)) return true;
      if (hitTestChild(_collapsedSupportingText)) return true;
      if (hitTestChild(_expandedLabel)) return true;
    }
    return false;
  }
}
