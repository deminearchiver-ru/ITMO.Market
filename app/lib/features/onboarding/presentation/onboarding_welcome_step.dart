import 'dart:async';
import 'dart:math' as math;

import 'package:app/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:app/flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motor/motor.dart';

const _crossAxisCount = 4;
const _rowCount = 5;
const _gridTileCount = _crossAxisCount * _rowCount;

final List<RoundedPolygon> _expressiveTargetShapes = List.unmodifiable([
  MaterialShapes.circle,
  MaterialShapes.slanted,
  MaterialShapes.arch,
  MaterialShapes.oval,
  MaterialShapes.pill,
  MaterialShapes.diamond,
  MaterialShapes.clamShell,
  MaterialShapes.pentagon,
  MaterialShapes.gem,
  MaterialShapes.sunny,
  MaterialShapes.verySunny,
  MaterialShapes.cookie4Sided,
  MaterialShapes.cookie6Sided,
  MaterialShapes.cookie7Sided,
  MaterialShapes.cookie9Sided,
  MaterialShapes.cookie12Sided,
  MaterialShapes.clover4Leaf,
  MaterialShapes.clover8Leaf,
  MaterialShapes.softBurst,
  MaterialShapes.softBoom,
  MaterialShapes.flower,
  MaterialShapes.puffy,
  MaterialShapes.puffyDiamond,
  MaterialShapes.ghostish,
  MaterialShapes.bun,
  MaterialShapes.heart,
]);

/// Step 1 of onboarding: expressive icon mosaic grid where each app icon
/// starts as `MaterialShapes.square` and morphs into a random Material 3
/// Expressive shape when its image asset finishes loading.
class const OnboardingWelcomeStep({
  super.key,
  required final VoidCallback onNext,
}) extends StatefulWidget {
  @override
  State<OnboardingWelcomeStep> createState() => _OnboardingWelcomeStepState();
}

class _OnboardingWelcomeStepState extends State<OnboardingWelcomeStep> {
  late final List<RoundedPolygon> _targetShapes;

  @override
  void initState() {
    super.initState();
    final random = math.Random();
    _targetShapes = List<RoundedPolygon>.generate(
      _gridTileCount,
      (_) => _expressiveTargetShapes[random.nextInt(
        _expressiveTargetShapes.length,
      )],
      growable: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final iconUris = context.select<OnboardingBloc, List<Uri>>(
      (bloc) => bloc.state.iconUris,
    );

    return Scaffold(
      body: Padding(
        padding: .fromLTRB(
          padding.left,
          padding.top + 8.0,
          padding.right,
          padding.bottom,
        ),
        child: Flex.vertical(
          crossAxisAlignment: .stretch,
          children: [
            Flexible.tight(
              child: Padding(
                padding: const .symmetric(horizontal: 12.0),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const spacing = 8.0;
                    final maxTileW =
                        (constraints.maxWidth -
                            spacing * (_crossAxisCount - 1)) /
                        _crossAxisCount;
                    final maxTileH =
                        (constraints.maxHeight - spacing * (_rowCount - 1)) /
                        _rowCount;
                    final tileSize = math.max(0.0, math.min(maxTileW, maxTileH));
                    final gridWidth =
                        tileSize * _crossAxisCount +
                        spacing * (_crossAxisCount - 1);
                    return Align.center(
                      child: SizedBox(
                        width: gridWidth,
                        child: _IconMosaicGrid(
                          iconUris: iconUris,
                          targetShapes: _targetShapes,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const .fromLTRB(24.0, 16.0, 24.0, 24.0),
              child: Flex.vertical(
                mainAxisSize: .min,
                crossAxisAlignment: .stretch,
                spacing: 12.0,
                children: [
                  Text(
                    "Добро пожаловать в ITMO.Market",
                    style: typescaleTheme.headlineMediumEmphasized.toTextStyle(
                      color: colorTheme.onSurface,
                    ),
                    textAlign: .center,
                  ),
                  Text(
                    "Находите, устанавливайте и обновляйте Android-приложения "
                    "Университета ИТМО в одном месте.",
                    style: typescaleTheme.bodyLarge.toTextStyle(
                      color: colorTheme.onSurfaceVariant,
                    ),
                    textAlign: .center,
                  ),
                  const SizedBox(height: 8.0),
                  Align.center(
                    child: SizedTouchTarget(
                      minimumSize: const .square(64.0),
                      child: IconButton(
                        style: LegacyThemeFactory.createIconButtonStyle(
                          colorTheme: colorTheme,
                          elevationTheme: elevationTheme,
                          shapeTheme: shapeTheme,
                          stateTheme: stateTheme,
                          size: .large,
                          color: .filled,
                        ),
                        onPressed: widget.onNext,
                        icon: const ArrowForwardIcon(
                          opticalSize: 32.0,
                          size: 32.0,
                        ),
                        tooltip: "Далее",
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class const _IconMosaicGrid({
  required final List<Uri> iconUris,
  required final List<RoundedPolygon> targetShapes,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Flex.vertical(
    mainAxisSize: .min,
    crossAxisAlignment: .stretch,
    spacing: 8.0,
    children: List.generate(
      _rowCount,
      (row) => Flex.horizontal(
        spacing: 8.0,
        children: List.generate(_crossAxisCount, (col) {
          final index = row * _crossAxisCount + col;
          final uri = index < iconUris.length ? iconUris[index] : null;
          return Flexible.tight(
            child: AspectRatio(
              aspectRatio: 1.0,
              child: _MorphingIconCell(
                key: ValueKey(index),
                iconUri: uri,
                targetShape: targetShapes[index],
              ),
            ),
          );
        }),
      ),
    ),
  );
}

class const _MorphingIconCell({
  super.key,
  required final Uri? iconUri,
  required final RoundedPolygon targetShape,
}) extends StatefulWidget {
  @override
  State<_MorphingIconCell> createState() => _MorphingIconCellState();
}

class _MorphingIconCellState extends State<_MorphingIconCell>
    with SingleTickerProviderStateMixin {
  late final Morph _morph;
  late final SingleMotionController _morphController;
  bool _hasLoadedImage = false;

  @override
  void initState() {
    super.initState();
    _morph = Morph(MaterialShapes.square, widget.targetShape);
    _morphController = SingleMotionController(
      motion: const MaterialSpringMotion.expressiveSpatialDefault(),
      vsync: this,
      initialValue: 0.0,
    );
  }

  @override
  void didUpdateWidget(_MorphingIconCell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.iconUri != oldWidget.iconUri) {
      _hasLoadedImage = false;
      _morphController.value = 0.0;
    }
  }

  @override
  void dispose() {
    _morphController.dispose();
    super.dispose();
  }

  void _triggerMorphOnAssetLoaded() {
    if (_hasLoadedImage) return;
    _hasLoadedImage = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_morphController.animateTo(1.0));
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final iconUri = widget.iconUri;

    final placeholder = Surface(
      color: colorTheme.surfaceContainerHigh,
      child: Align.center(
        child: Icon(
          MaterialSymbols.apps_rounded,
          size: 24.0,
          opticalSize: 24.0,
          color: colorTheme.onSurfaceVariant.withValues(alpha: 0.35),
        ),
      ),
    );

    final Widget content = iconUri != null
        ? Image.network(
            iconUri.toString(),
            fit: .cover,
            frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
              if (wasSynchronouslyLoaded || frame != null) {
                _triggerMorphOnAssetLoaded();
                return child;
              }
              return placeholder;
            },
            errorBuilder: (_, _, _) => placeholder,
          )
        : placeholder;

    return AnimatedBuilder(
      animation: _morphController,
      builder: (context, child) {
        final progress = clampDouble(_morphController.value, 0.0, 1.0);
        final shape = progress <= 0.0
            ? RoundedPolygonBorder(polygon: MaterialShapes.square)
            : MorphBorder(morph: _morph, progress: progress);
        return Surface(
          clipBehavior: .antiAlias,
          shape: shape,
          color: colorTheme.surfaceContainerHigh,
          child: child,
        );
      },
      child: content,
    );
  }
}
