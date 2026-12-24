import 'package:app/features/app_detail/presentation/app_detail_formatters.dart';
import 'package:app/features/app_detail/presentation/app_detail_widgets.dart';
import 'package:app/flutter.dart';
import 'package:dynamic_color_ffi/dynamic_color.dart' as dynamic_color;
import 'package:material/material_color_utilities.dart';

/// Fullscreen dark-themed screenshot gallery with standard [PageView] swiping,
/// pinch-to-zoom, panning while zoomed, and animated double-tap zoom.
class const FullscreenScreenshotsPage({
  super.key,
  required final List<Uri> screenshotUris,
  final int initialIndex = 0,
  final String? appId,
  final String? appName,
}) extends StatefulWidget {
  @override
  State<FullscreenScreenshotsPage> createState() =>
      _FullscreenScreenshotsPageState();
}

class _FullscreenScreenshotsPageState extends State<FullscreenScreenshotsPage> {
  static const _pageViewportFraction = 1.04;

  late final PageController _pageController;
  late int _currentIndex;
  final Set<int> _activePointers = {};
  bool _isZoomed = false;

  bool get _lockPageScroll => _isZoomed || _activePointers.length >= 2;

  @override
  void initState() {
    super.initState();
    final maxIndex = widget.screenshotUris.isEmpty
        ? 0
        : widget.screenshotUris.length - 1;
    _currentIndex = widget.initialIndex.clamp(0, maxIndex);
    _pageController = PageController(
      initialPage: _currentIndex,
      viewportFraction: _pageViewportFraction,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onZoomChanged(bool isZoomed) {
    if (_isZoomed == isZoomed) return;
    setState(() => _isZoomed = isZoomed);
  }

  void _onPointerDown(PointerDownEvent event) {
    final wasLocked = _lockPageScroll;
    _activePointers.add(event.pointer);
    if (wasLocked != _lockPageScroll) {
      setState(() {});
    }
  }

  void _onPointerUpOrCancel(int pointer) {
    final wasLocked = _lockPageScroll;
    _activePointers.remove(pointer);
    if (wasLocked != _lockPageScroll) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final highContrast = MediaQuery.highContrastOf(context);
    final fallbackScheme = DynamicScheme.withDefaults(
      sourceColor: .fromArgb(0xFF0277FF),
      isDark: true,
      contrastLevel: highContrast ? 1.0 : 0.0,
      variant: DynamicSchemeVariant.cmf,
      platform: .phone,
      specVersion: .spec2026,
    );
    final darkColorTheme =
        dynamic_color.DynamicColor.dynamicColorSchemeWithFallback(
          fallbackScheme,
        ).toColorTheme();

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
          final uris = widget.screenshotUris;
          final appName = widget.appName?.trim();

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
                            AppDetailBackButton(
                              onPressed: () => Navigator.pop(context),
                            ),
                            Flexible.tight(
                              child: Flex.vertical(
                                mainAxisAlignment: .center,
                                crossAxisAlignment: .start,
                                children: [
                                  Text(
                                    uris.isEmpty
                                        ? "Скриншоты"
                                        : "${_currentIndex + 1} / ${uris.length}",
                                    style: typescaleTheme.titleLarge
                                        .toTextStyle(
                                          color: colorTheme.onSurface,
                                        ),
                                    maxLines: 1,
                                    overflow: .ellipsis,
                                  ),
                                  if (appName != null && appName.isNotEmpty)
                                    Text(
                                      appName,
                                      style: typescaleTheme.labelMedium
                                          .toTextStyle(
                                            color: colorTheme.onSurfaceVariant,
                                          ),
                                      maxLines: 1,
                                      overflow: .ellipsis,
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Flexible.tight(
                      child: uris.isEmpty
                          ? Align.center(
                              child: Text(
                                "Скриншоты отсутствуют.",
                                style: typescaleTheme.bodyMedium.toTextStyle(
                                  color: colorTheme.onSurfaceVariant,
                                ),
                              ),
                            )
                          : Listener(
                              onPointerDown: _onPointerDown,
                              onPointerUp: (e) =>
                                  _onPointerUpOrCancel(e.pointer),
                              onPointerCancel: (e) =>
                                  _onPointerUpOrCancel(e.pointer),
                              child: PageView.builder(
                                controller: _pageController,
                                physics: _lockPageScroll
                                    ? const NeverScrollableScrollPhysics()
                                    : null,
                                itemCount: uris.length,
                                onPageChanged: (index) => setState(() {
                                  _currentIndex = index;
                                  _isZoomed = false;
                                }),
                                itemBuilder: (context, index) =>
                                    FractionallySizedBox(
                                      widthFactor: 1.0 / _pageViewportFraction,
                                      child: _ZoomableScreenshotPage(
                                        uri: uris[index],
                                        index: index,
                                        heroTag: widget.appId != null
                                            ? screenshotHeroTag(
                                                widget.appId!,
                                                index,
                                              )
                                            : null,
                                        onZoomChanged: _onZoomChanged,
                                      ),
                                    ),
                              ),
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

class const _ZoomableScreenshotPage({
  required final Uri uri,
  required final int index,
  final Object? heroTag,
  required final ValueChanged<bool> onZoomChanged,
}) extends StatefulWidget {
  @override
  State<_ZoomableScreenshotPage> createState() =>
      _ZoomableScreenshotPageState();
}

class _ZoomableScreenshotPageState extends State<_ZoomableScreenshotPage>
    with SingleTickerProviderStateMixin {
  static const _minScale = 1.0;
  static const _maxScale = 4.0;
  static const _doubleTapScale = 2.5;
  static const _zoomEpsilon = 1.01;

  final _transformController = TransformationController();
  late final AnimationController _zoomAnimationController;
  Animation<Matrix4>? _zoomAnimation;
  TapDownDetails? _doubleTapDetails;
  bool _isZoomed = false;
  int _retryAttempt = 0;

  @override
  void initState() {
    super.initState();
    _zoomAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(_onZoomAnimationTick);
    _transformController.addListener(_syncZoomState);
  }

  @override
  void dispose() {
    _zoomAnimationController
      ..removeListener(_onZoomAnimationTick)
      ..dispose();
    _transformController
      ..removeListener(_syncZoomState)
      ..dispose();
    super.dispose();
  }

  void _onZoomAnimationTick() {
    if (_zoomAnimation case final animation?) {
      _transformController.value = animation.value;
    }
  }

  void _syncZoomState() {
    final zoomed =
        _transformController.value.getMaxScaleOnAxis() > _zoomEpsilon;
    if (zoomed == _isZoomed) return;
    setState(() => _isZoomed = zoomed);
    widget.onZoomChanged(zoomed);
  }

  void _animateToMatrix(Matrix4 target) {
    _zoomAnimation = Matrix4Tween(
      begin: _transformController.value.clone(),
      end: target,
    ).animate(
      CurvedAnimation(
        parent: _zoomAnimationController,
        curve: Curves.easeOutCubic,
      ),
    );
    _zoomAnimationController.forward(from: 0.0);
  }

  void _onDoubleTap(Size viewportSize) {
    if (_isZoomed) {
      _animateToMatrix(Matrix4.identity());
      return;
    }
    final tap =
        _doubleTapDetails?.localPosition ?? viewportSize.center(.zero);
    final dx = (-tap.dx * (_doubleTapScale - 1.0)).clamp(
      viewportSize.width * (1.0 - _doubleTapScale),
      0.0,
    );
    final dy = (-tap.dy * (_doubleTapScale - 1.0)).clamp(
      viewportSize.height * (1.0 - _doubleTapScale),
      0.0,
    );
    final target = Matrix4.identity()
      ..translateByDouble(dx, dy, 0.0, 1.0)
      ..scaleByDouble(_doubleTapScale, _doubleTapScale, 1.0, 1.0);
    _animateToMatrix(target);
  }

  void _onInteractionStart(ScaleStartDetails _) {
    if (_zoomAnimationController.isAnimating) {
      _zoomAnimationController.stop();
    }
  }

  void _onInteractionEnd(ScaleEndDetails _) {
    if (_transformController.value.getMaxScaleOnAxis() <= _zoomEpsilon) {
      _transformController.value = Matrix4.identity();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    final Widget image = Image.network(
      widget.uri.toString(),
      key: ValueKey(_retryAttempt),
      fit: .contain,
      width: .infinity,
      height: .infinity,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        final expected = loadingProgress.expectedTotalBytes;
        final progress = expected != null && expected > 0
            ? loadingProgress.cumulativeBytesLoaded / expected
            : null;
        return Align.center(
          child: CircularProgressIndicator(
            value: progress,
            color: colorTheme.primary,
          ),
        );
      },
      errorBuilder: (_, _, _) => Align.center(
        child: Flex.vertical(
          mainAxisSize: .min,
          crossAxisAlignment: .center,
          spacing: 12.0,
          children: [
            Icon(
              MaterialSymbols.broken_image_rounded,
              size: 48.0,
              opticalSize: 48.0,
              color: colorTheme.onSurfaceVariant,
            ),
            Text(
              "Не удалось загрузить скриншот ${widget.index + 1}",
              style: typescaleTheme.bodyMedium.toTextStyle(
                color: colorTheme.onSurfaceVariant,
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
                  size: .small,
                  color: .tonal,
                  tapTargetSize: .shrinkWrap,
                ),
                onPressed: () => setState(() => _retryAttempt += 1),
                child: const Text("Повторить"),
              ),
            ),
          ],
        ),
      ),
    );

    final Widget content = SizedBox.expand(
      child: widget.heroTag != null
          ? Hero(tag: widget.heroTag!, child: image)
          : image,
    );

    return LayoutBuilder(
      builder: (context, constraints) => GestureDetector(
        onDoubleTapDown: (details) => _doubleTapDetails = details,
        onDoubleTap: () => _onDoubleTap(constraints.biggest),
        child: InteractiveViewer(
          transformationController: _transformController,
          panEnabled: _isZoomed,
          scaleEnabled: true,
          minScale: _minScale,
          maxScale: _maxScale,
          onInteractionStart: _onInteractionStart,
          onInteractionEnd: _onInteractionEnd,
          child: content,
        ),
      ),
    );
  }
}
