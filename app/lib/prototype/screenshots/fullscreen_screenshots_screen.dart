import 'package:app/flutter.dart';
import 'package:app/prototype/shared/shared.dart';
import 'package:app/prototype/view_models/view_models.dart';

class FullscreenScreenshotsScreen extends StatefulWidget {
  const new({super.key, required this.screenshots, required this.initialIndex});

  final List<PrototypeScreenshot> screenshots;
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
          final screenshots = widget.screenshots;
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
                            BackIconButton(
                              onPressed: () => Navigator.pop(context),
                            ),
                            Flexible.tight(
                              child: Text(
                                "${_currentIndex + 1} / ${screenshots.length}",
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
                        itemCount: screenshots.length,
                        onPageChanged: (index) =>
                            setState(() => _currentIndex = index),
                        itemBuilder: (context, index) =>
                            _ZoomableScreenshotPage(
                              screenshot: screenshots[index],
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

class _ZoomableScreenshotPage extends StatefulWidget {
  const new({required this.screenshot});

  final PrototypeScreenshot screenshot;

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
    final screenshot = widget.screenshot;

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
            child: switch (screenshot) {
              PocPrototypeScreenshot(
                :final appName,
                :final color,
                :final icon,
                :final index,
              ) =>
                AspectRatio(
                  aspectRatio: 9.0 / 16.0,
                  child: Padding(
                    padding: const .all(24.0),
                    child: Surface(
                      clipBehavior: .antiAlias,
                      shape: shapeTheme.applyCorner(
                        corner: shapeTheme.cornerExtraLarge,
                      ),
                      color: color,
                      child: Flex.vertical(
                        mainAxisAlignment: .center,
                        crossAxisAlignment: .center,
                        spacing: 12.0,
                        children: [
                          Icon(
                            icon,
                            size: 72.0,
                            opticalSize: 48.0,
                            color: Colors.white,
                          ),
                          Text(
                            appName,
                            style: typescaleTheme.headlineSmallEmphasized
                                .toTextStyle(color: Colors.white),
                          ),
                          Text(
                            "Screenshot ${index + 1}",
                            style: typescaleTheme.titleMedium.toTextStyle(
                              color: Colors.white.withValues(alpha: 0.78),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              NetworkPrototypeScreenshot(:final uri, :final index) => Padding(
                padding: const .all(16.0),
                child: Image.network(
                  uri.toString(),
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
                      spacing: 8.0,
                      children: [
                        Icon(
                          MaterialSymbols.broken_image_rounded,
                          size: 48.0,
                          opticalSize: 48.0,
                          color: colorTheme.onSurfaceVariant,
                        ),
                        Text(
                          "Couldn't load screenshot ${index + 1}",
                          style: typescaleTheme.bodyMedium.toTextStyle(
                            color: colorTheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            },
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
