import 'package:app/flutter.dart';

class OnboardingWelcomeStep extends StatefulWidget {
  const new({super.key});

  @override
  State<OnboardingWelcomeStep> createState() => _OnboardingWelcomeStepState();
}

class _OnboardingWelcomeStepState extends State<OnboardingWelcomeStep> {
  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // SliverGrid.builder(
          //   gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          //     crossAxisCount: 3,
          //     mainAxisSpacing: 0,
          //     crossAxisSpacing: 0,
          //     childAspectRatio: 1.0,
          //   ),
          //   itemCount: 12,
          //   itemBuilder: (context, index) => Surface(
          //     shape: RoundedPolygonBorder(polygon: MaterialShapes.square),
          //     color: Colors.red,
          //   ),
          // ),
          SliverFillRemaining(
            fillOverscroll: false,
            hasScrollBody: false,
            child: Padding(
              padding: .fromLTRB(0.0, 0.0, 0.0, padding.bottom),
              child: Flex.vertical(
                crossAxisAlignment: .stretch,
                children: [
                  Flexible.tight(child: _Grid()),
                  Padding(
                    padding: const .fromLTRB(24.0, 24.0, 24.0, 24.0),
                    child: IconButton(
                      style: LegacyThemeFactory.createIconButtonStyle(
                        colorTheme: colorTheme,
                        elevationTheme: elevationTheme,
                        shapeTheme: shapeTheme,
                        stateTheme: stateTheme,
                        size: .large,
                        color: .filled,
                      ),
                      onPressed: () {},
                      icon: const ArrowForwardIcon(
                        opticalSize: 32.0,
                        size: 32.0,
                      ),
                      tooltip: "Далее",
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const _crossAxisCount = 4;

class const _Grid() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Flex.vertical(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [_GridRow(), _GridRow(), _GridRow(), _GridRow(), _GridRow()],
    );
  }
}

class const _GridRow() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Flex.horizontal(
      children: List.generate(
        _crossAxisCount,
        (index) => Flexible.tight(
          child: AspectRatio(
            aspectRatio: 1.0,
            child: Surface(
              shape: RoundedPolygonBorder(polygon: MaterialShapes.square),
              color: Colors.red,
            ),
          ),
        ),
      ),
    );
  }
}

class const _GridCell() extends StatefulWidget {
  @override
  State<_GridCell> createState() => _GridCellState();
}

class _GridCellState extends State<_GridCell> {
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
