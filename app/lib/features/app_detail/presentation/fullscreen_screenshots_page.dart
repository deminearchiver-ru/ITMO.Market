import 'package:app/features/app_detail/presentation/app_detail_formatters.dart';
import 'package:app/features/app_detail/presentation/app_detail_widgets.dart';
import 'package:app/flutter.dart';
import 'package:dynamic_color_ffi/dynamic_color.dart' as dynamic_color;
import 'package:material/material_color_utilities.dart';

/// Fullscreen dark-themed gallery for inspecting application screenshots with
/// swipe navigation, pinch-to-zoom, double-tap zoom, and explicit zoom buttons.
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
  late final PageController _pageController;
  late int _currentIndex;
  bool _isZoomed = false;

  @override
  void initState() {
    super.initState();
    final maxIndex = widget.screenshotUris.isEmpty
        ? 0
        : widget.screenshotUris.length - 1;
    _currentIndex = widget.initialIndex.clamp(0, maxIndex);
    _pageController = PageController(initialPage: _currentIndex);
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
                          : PageView.builder(
                              controller: _pageController,
                              physics: _isZoomed
                                  ? const NeverScrollableScrollPhysics()
                                  : null,
                              itemCount: uris.length,
                              onPageChanged: (index) => setState(() {
                                _currentIndex = index;
                                _isZoomed = false;
                              }),
                              itemBuilder: (context, index) =>
                                  _ZoomableScreenshotPage(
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

class _ZoomableScreenshotPageState extends State<_ZoomableScreenshotPage> {
  static const _minScale = 1.0;
  static const _maxScale = 4.0;
  static const _doubleTapScale = 2.5;
  static const _zoomStep = 0.5;

  final _transformController = TransformationController();
  double _scale = _minScale;
  int _retryAttempt = 0;

  void _setScale(double next) {
    final clamped = next.clamp(_minScale, _maxScale);
    final isZoomed = clamped > 1.01;
    setState(() {
      _scale = isZoomed ? clamped : _minScale;
      _transformController.value = isZoomed
          ? Matrix4.diagonal3Values(_scale, _scale, 1.0)
          : Matrix4.identity();
    });
    widget.onZoomChanged(isZoomed);
  }

  void _onDoubleTap(TapDownDetails details) {
    if (_scale > 1.01) {
      _setScale(_minScale);
      return;
    }
    final tapPosition = details.localPosition;
    final matrix = Matrix4.identity()
      ..translateByDouble(
        -tapPosition.dx * (_doubleTapScale - 1.0),
        -tapPosition.dy * (_doubleTapScale - 1.0),
        0.0,
        1.0,
      )
      ..scaleByDouble(_doubleTapScale, _doubleTapScale, 1.0, 1.0);
    setState(() {
      _scale = _doubleTapScale;
      _transformController.value = matrix;
    });
    widget.onZoomChanged(true);
  }

  void _onInteractionEnd(ScaleEndDetails _) {
    final currentScale = _transformController.value.getMaxScaleOnAxis();
    final isZoomed = currentScale > 1.01;
    if (!isZoomed) {
      _transformController.value = Matrix4.identity();
    }
    setState(() => _scale = isZoomed ? currentScale : _minScale);
    widget.onZoomChanged(isZoomed);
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

    final Widget image = Image.network(
      widget.uri.toString(),
      key: ValueKey(_retryAttempt),
      fit: .contain,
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

    final Widget content = Padding(
      padding: const .all(16.0),
      child: widget.heroTag != null
          ? Hero(tag: widget.heroTag!, child: image)
          : image,
    );

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onDoubleTapDown: _onDoubleTap,
            child: InteractiveViewer(
              transformationController: _transformController,
              minScale: _minScale,
              maxScale: _maxScale,
              onInteractionEnd: _onInteractionEnd,
              child: Align.center(child: content),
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
                  tooltip: "Уменьшить",
                  onPressed: _scale > _minScale
                      ? () => _setScale(_scale - _zoomStep)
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
                  tooltip: "Увеличить",
                  onPressed: _scale < _maxScale
                      ? () => _setScale(_scale + _zoomStep)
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
