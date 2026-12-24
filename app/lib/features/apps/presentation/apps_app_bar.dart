import 'dart:async';
import 'dart:math' as math;

import 'package:app/flutter.dart';
import 'package:motor/motor.dart';

typedef AppsMenuAction = ({
  String label,
  Widget icon,
  VoidCallback onPressed,
});

final class const _NormalizedAxisConverter({
  required final double start,
  required final double end,
  required final double min,
  required final double max,
}) extends MotionConverter<double> with ComparableMotionConverter<double> {
  this : assert(end > start), assert(min <= start), assert(max >= end);

  double get _span => end - start;

  @override
  List<MotionDimension> get dimensions => [
    MotionDimension.bounded((min - start) / _span, (max - start) / _span),
  ];

  @override
  List<double> normalize(double value) => [(value - start) / _span];

  @override
  double denormalize(List<double> values) => start + values[0] * _span;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _NormalizedAxisConverter &&
          other.start == start &&
          other.end == end &&
          other.min == min &&
          other.max == max;

  @override
  int get hashCode => Object.hash(start, end, min, max);
}

const _homeLogoText = "ITMO.Market";
const _homeLogoFontFamily = "Google Sans Flex";
const _homeLogoRond = 100.0;
const _homeLogoStartWght = 1.0;
const _homeLogoEndWght = 1000.0;
const _homeLogoStartWdth = 25.0;
const _homeLogoEndWdth = 100.0;
const _homeLogoMaxWdth = 151.0;

const _unitIntervalConverter = _NormalizedAxisConverter(
  start: 0.0,
  end: 1.0,
  min: 0.0,
  max: 1.0,
);

TextStyle _buildHomeLogoTextStyle({
  required TextGeometry geometry,
  Color? color,
  required double wght,
  required double wdth,
}) => TextStyle(
  inherit: false,
  fontFamily: _homeLogoFontFamily,
  fontSize: geometry.size,
  height: geometry.lineHeight / geometry.size,
  letterSpacing: geometry.tracking,
  color: color,
  fontVariations: [
    const FontVariation("ROND", _homeLogoRond),
    FontVariation("wght", wght),
    FontVariation("wdth", wdth),
    FontVariation("opsz", geometry.size),
  ],
);

/// Pinned home app bar with the Motor 2.0 variable-font launch animation for
/// the "ITMO.Market" wordmark.
class const AnimatedHomeAppBar({
  super.key,
  final Object? restartTrigger,
  final List<Widget> actions = const [],
  final PreferredSizeWidget? bottom,
}) extends StatefulWidget {
  @override
  State<AnimatedHomeAppBar> createState() => _AnimatedHomeAppBarState();
}

class _AnimatedHomeAppBarState extends State<AnimatedHomeAppBar>
    with SingleTickerProviderStateMixin {
  static const _height = 64.0;
  static const _layoutRevealDelay = Duration(milliseconds: 420);
  static const _logoFontMotion = MaterialSpringMotion.expressiveSpatialSlow();

  static final _logoOpacityTrack = Track<double>(
    _unitIntervalConverter,
    initial: 0.0,
    debugLabel: "homeAppBar.logoOpacity",
  );
  static final _logoWghtTrack = Track<double>(
    const _NormalizedAxisConverter(
      start: _homeLogoStartWght,
      end: _homeLogoEndWght,
      min: _homeLogoStartWght,
      max: _homeLogoEndWght,
    ),
    initial: _homeLogoStartWght,
    debugLabel: "homeAppBar.logoWght",
  );
  static final _logoWdthTrack = Track<double>(
    const _NormalizedAxisConverter(
      start: _homeLogoStartWdth,
      end: _homeLogoEndWdth,
      min: _homeLogoStartWdth,
      max: _homeLogoMaxWdth,
    ),
    initial: _homeLogoStartWdth,
    debugLabel: "homeAppBar.logoWdth",
  );
  static final _layoutProgressTrack = Track<double>(
    .single,
    initial: 0.0,
    debugLabel: "homeAppBar.layoutProgress",
  );
  static final _actionsOpacityTrack = Track<double>(
    _unitIntervalConverter,
    initial: 0.0,
    debugLabel: "homeAppBar.actionsOpacity",
  );

  late final TrackController _controller;
  late EdgeInsets _padding;

  void _playLaunchAnimation() {
    unawaited(
      _controller.animate([
        _logoOpacityTrack([
          const .to(1.0, motion: MaterialSpringMotion.expressiveEffectsFast()),
        ]),
        _logoWghtTrack([const .to(_homeLogoEndWght, motion: _logoFontMotion)]),
        _logoWdthTrack([const .to(_homeLogoEndWdth, motion: _logoFontMotion)]),
        _layoutProgressTrack([
          const .to(
            1.0,
            motion: MaterialSpringMotion.expressiveSpatialDefault(),
          ),
        ], delay: _layoutRevealDelay),
        _actionsOpacityTrack([
          const .to(1.0, motion: MaterialSpringMotion.expressiveEffectsSlow()),
        ], delay: _layoutRevealDelay),
      ]),
    );
  }

  void _restartLaunchAnimation() {
    _controller.set([
      _logoOpacityTrack.value(0.0),
      _logoWghtTrack.value(_homeLogoStartWght),
      _logoWdthTrack.value(_homeLogoStartWdth),
      _layoutProgressTrack.value(0.0),
      _actionsOpacityTrack.value(0.0),
    ]);
    _playLaunchAnimation();
  }

  @override
  void initState() {
    super.initState();
    _controller = TrackController(
      vsync: this,
      velocityTracking: const .off(),
      debugLabel: "homeAppBar",
    );
    _playLaunchAnimation();
  }

  @override
  void didUpdateWidget(AnimatedHomeAppBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.restartTrigger != oldWidget.restartTrigger) {
      _restartLaunchAnimation();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _padding = MediaQuery.paddingOf(context);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomHeight = widget.bottom?.preferredSize.height ?? 0.0;
    final extent = _padding.top + _height + bottomHeight;
    return SliverStaticPersistentHeaderBuilder(
      minExtent: extent,
      maxExtent: extent,
      pinned: true,
      builder: (context, shrinkOffset, overlapsContent) {
        final colorTheme = ColorTheme.of(context);
        final typescaleTheme = TypescaleTheme.of(context);
        final textDirection = Directionality.of(context);
        final textScaler = MediaQuery.textScalerOf(context);
        final logoGeometry = typescaleTheme.titleLargeEmphasized;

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
                    child: _AnimatedHomeAppBarLayout(
                      layoutProgressAnimation: _controller.animationOf(
                        _layoutProgressTrack,
                      ),
                      logoGeometry: logoGeometry,
                      textDirection: textDirection,
                      textScaler: textScaler,
                      logo: FadeTransition(
                        opacity: _controller.animationOf(_logoOpacityTrack),
                        child: _VariableFontLogo(
                          geometry: logoGeometry,
                          color: colorTheme.primary,
                          wghtAnimation: _controller.animationOf(
                            _logoWghtTrack,
                          ),
                          wdthAnimation: _controller.animationOf(
                            _logoWdthTrack,
                          ),
                          textDirection: textDirection,
                          textScaler: textScaler,
                        ),
                      ),
                      actions: FadeTransition(
                        opacity: _controller.animationOf(_actionsOpacityTrack),
                        child: Flex.horizontal(
                          mainAxisSize: .min,
                          spacing: 8.0,
                          children: widget.actions,
                        ),
                      ),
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
}

/// Pinned app bar used when the apps page is scoped to a single category.
class const CategoryAppsAppBar({
  super.key,
  required final Widget title,
  final Widget? leading,
  final List<Widget> actions = const [],
  final PreferredSizeWidget? bottom,
}) extends StatefulWidget {
  @override
  State<CategoryAppsAppBar> createState() => _CategoryAppsAppBarState();
}

class _CategoryAppsAppBarState extends State<CategoryAppsAppBar> {
  static const _height = 64.0;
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
    return SliverStaticPersistentHeaderBuilder(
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
}

class const AppsSearchButton({super.key, required final VoidCallback onPressed})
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

class const AppsBackButton({super.key, required final VoidCallback onPressed})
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
        icon: const ArrowBackIcon(),
      ),
    );
  }
}

class const AppsActionMenu({
  super.key,
  required final List<AppsMenuAction> actions,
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
          tooltip: "More options",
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
        for (var i = 0; i < actions.length; i++)
          MenuItemButton(
            style: LegacyThemeFactory.createMenuButtonStyle(
              colorTheme: colorTheme,
              elevationTheme: elevationTheme,
              shapeTheme: shapeTheme,
              stateTheme: stateTheme,
              typescaleTheme: typescaleTheme,
              isFirst: i == 0,
              isLast: i == actions.length - 1,
            ),
            onPressed: actions[i].onPressed,
            leadingIcon: actions[i].icon,
            child: Text(actions[i].label),
          ),
      ],
    );
  }
}

PreferredSizeWidget buildAppsPullToRefreshBottom(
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

class const _VariableFontLogo({
  required final TextGeometry geometry,
  required final Color color,
  required final Animation<double> wghtAnimation,
  required final Animation<double> wdthAnimation,
  required final TextDirection textDirection,
  required final TextScaler textScaler,
}) extends LeafRenderObjectWidget {
  @override
  _RenderVariableFontLogo createRenderObject(BuildContext context) => .new(
    geometry: geometry,
    color: color,
    wghtAnimation: wghtAnimation,
    wdthAnimation: wdthAnimation,
    textDirection: textDirection,
    textScaler: textScaler,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderVariableFontLogo renderObject,
  ) {
    renderObject
      ..geometry = geometry
      ..color = color
      ..wghtAnimation = wghtAnimation
      ..wdthAnimation = wdthAnimation
      ..textDirection = textDirection
      ..textScaler = textScaler;
  }
}

class _RenderVariableFontLogo({
  required var TextGeometry _geometry,
  required var Color _color,
  required var Animation<double> _wghtAnimation,
  required var Animation<double> _wdthAnimation,
  required var TextDirection _textDirection,
  required var TextScaler _textScaler,
}) extends RenderBox {
  final TextPainter _textPainter = TextPainter(
    textDirection: _textDirection,
    textScaler: _textScaler,
    maxLines: 1,
  );

  set geometry(TextGeometry value) {
    if (_geometry == value) return;
    _geometry = value;
    markNeedsLayout();
  }

  set color(Color value) {
    if (_color == value) return;
    _color = value;
    markNeedsLayout();
  }

  set wghtAnimation(Animation<double> value) {
    if (_wghtAnimation == value) return;
    if (attached) {
      _wghtAnimation.removeListener(_onAxisChanged);
      value.addListener(_onAxisChanged);
    }
    _wghtAnimation = value;
    markNeedsLayout();
  }

  set wdthAnimation(Animation<double> value) {
    if (_wdthAnimation == value) return;
    if (attached) {
      _wdthAnimation.removeListener(_onAxisChanged);
      value.addListener(_onAxisChanged);
    }
    _wdthAnimation = value;
    markNeedsLayout();
  }

  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    _textPainter.textDirection = value;
    markNeedsLayout();
  }

  set textScaler(TextScaler value) {
    if (_textScaler == value) return;
    _textScaler = value;
    _textPainter.textScaler = value;
    markNeedsLayout();
  }

  void _onAxisChanged() => markNeedsLayout();

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _wghtAnimation.addListener(_onAxisChanged);
    _wdthAnimation.addListener(_onAxisChanged);
  }

  @override
  void detach() {
    _wghtAnimation.removeListener(_onAxisChanged);
    _wdthAnimation.removeListener(_onAxisChanged);
    super.detach();
  }

  TextSpan _buildSpan() => TextSpan(
    text: _homeLogoText,
    style: _buildHomeLogoTextStyle(
      geometry: _geometry,
      color: _color,
      wght: _wghtAnimation.value,
      wdth: _wdthAnimation.value,
    ),
  );

  @override
  void performLayout() {
    _textPainter
      ..text = _buildSpan()
      ..layout();
    size = constraints.constrain(_textPainter.size);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    _textPainter.paint(context.canvas, offset);
  }

  @override
  void dispose() {
    _textPainter.dispose();
    super.dispose();
  }
}

enum _HomeAppBarSlot { logo, actions }

class const _AnimatedHomeAppBarLayout({
  required final Animation<double> layoutProgressAnimation,
  required final TextGeometry logoGeometry,
  required final TextDirection textDirection,
  required final TextScaler textScaler,
  required final Widget logo,
  required final Widget actions,
}) extends SlottedMultiChildRenderObjectWidget<_HomeAppBarSlot, RenderBox> {
  @override
  Iterable<_HomeAppBarSlot> get slots => _HomeAppBarSlot.values;

  @override
  Widget? childForSlot(_HomeAppBarSlot slot) => switch (slot) {
    .logo => logo,
    .actions => actions,
  };

  @override
  _RenderAnimatedHomeAppBarLayout createRenderObject(BuildContext context) =>
      .new(
        layoutProgressAnimation: layoutProgressAnimation,
        logoGeometry: logoGeometry,
        textDirection: textDirection,
        textScaler: textScaler,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderAnimatedHomeAppBarLayout renderObject,
  ) {
    renderObject
      ..layoutProgressAnimation = layoutProgressAnimation
      ..logoGeometry = logoGeometry
      ..textDirection = textDirection
      ..textScaler = textScaler;
  }
}

class _RenderAnimatedHomeAppBarLayout({
  required var Animation<double> _layoutProgressAnimation,
  required var TextGeometry _logoGeometry,
  required var TextDirection _textDirection,
  required var TextScaler _textScaler,
}) extends RenderBox
    with SlottedContainerRenderObjectMixin<_HomeAppBarSlot, RenderBox> {
  static const _barHeight = 64.0;
  static const _finalLogoStartInset = 24.0;
  static const _actionsEndInset = 8.0;

  final _clipRectLayer = LayerHandle<ClipRectLayer>();
  double? _cachedFinishedLogoWidth;

  RenderBox? get _logo => childForSlot(.logo);
  RenderBox? get _actions => childForSlot(.actions);

  set layoutProgressAnimation(Animation<double> value) {
    if (_layoutProgressAnimation == value) return;
    if (attached) {
      _layoutProgressAnimation.removeListener(_onProgressChanged);
      value.addListener(_onProgressChanged);
    }
    _layoutProgressAnimation = value;
    markNeedsLayout();
  }

  set logoGeometry(TextGeometry value) {
    if (_logoGeometry == value) return;
    _logoGeometry = value;
    _cachedFinishedLogoWidth = null;
    markNeedsLayout();
  }

  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    _cachedFinishedLogoWidth = null;
    markNeedsLayout();
  }

  set textScaler(TextScaler value) {
    if (_textScaler == value) return;
    _textScaler = value;
    _cachedFinishedLogoWidth = null;
    markNeedsLayout();
  }

  void _onProgressChanged() => markNeedsLayout();

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _layoutProgressAnimation.addListener(_onProgressChanged);
  }

  @override
  void detach() {
    _layoutProgressAnimation.removeListener(_onProgressChanged);
    super.detach();
  }

  double _measureFinishedLogoWidth() {
    if (_cachedFinishedLogoWidth case final cached?) return cached;
    final painter = TextPainter(
      textDirection: _textDirection,
      textScaler: _textScaler,
      maxLines: 1,
      text: TextSpan(
        text: _homeLogoText,
        style: _buildHomeLogoTextStyle(
          geometry: _logoGeometry,
          wght: _homeLogoEndWght,
          wdth: _homeLogoEndWdth,
        ),
      ),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return _cachedFinishedLogoWidth = width;
  }

  @override
  void performLayout() {
    final barWidth = constraints.hasBoundedWidth ? constraints.maxWidth : 412.0;
    final barHeight = constraints.constrainHeight(_barHeight);
    size = Size(barWidth, barHeight);

    final loose = BoxConstraints(maxWidth: barWidth, maxHeight: barHeight);
    final logo = _logo;
    final actions = _actions;
    logo?.layout(loose, parentUsesSize: true);
    actions?.layout(loose, parentUsesSize: true);

    final finalLogoWidth = _measureFinishedLogoWidth();
    final coupledDeltaX = math.max(
      0.0,
      (barWidth - finalLogoWidth) / 2.0 - _finalLogoStartInset,
    );
    final sharedShift = coupledDeltaX * (1.0 - _layoutProgressAnimation.value);
    final isRtl = _textDirection == .rtl;

    if (logo != null) {
      final finalLogoCenterX = isRtl
          ? barWidth - _finalLogoStartInset - finalLogoWidth / 2.0
          : _finalLogoStartInset + finalLogoWidth / 2.0;
      final movingCenterX = isRtl
          ? finalLogoCenterX - sharedShift
          : finalLogoCenterX + sharedShift;
      final logoX = movingCenterX - logo.size.width / 2.0;
      final logoY = (barHeight - logo.size.height) / 2.0;
      (logo.parentData! as BoxParentData).offset = Offset(logoX, logoY);
    }

    if (actions != null) {
      final actionsX = isRtl
          ? _actionsEndInset - sharedShift
          : barWidth - _actionsEndInset - actions.size.width + sharedShift;
      final actionsY = (barHeight - actions.size.height) / 2.0;
      (actions.parentData! as BoxParentData).offset = Offset(
        actionsX,
        actionsY,
      );
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    void paintSlot(PaintingContext context, Offset offset) {
      for (final child in children) {
        final parentData = child.parentData! as BoxParentData;
        context.paintChild(child, parentData.offset + offset);
      }
    }

    _clipRectLayer.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      paintSlot,
      oldLayer: _clipRectLayer.layer,
    );
  }

  @override
  void dispose() {
    _clipRectLayer.layer = null;
    super.dispose();
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    bool hitTestChild(RenderBox? child) {
      if (child == null) return false;
      final parentData = child.parentData! as BoxParentData;
      return result.addWithPaintOffset(
        offset: parentData.offset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
    }

    return hitTestChild(_actions) || hitTestChild(_logo);
  }
}
