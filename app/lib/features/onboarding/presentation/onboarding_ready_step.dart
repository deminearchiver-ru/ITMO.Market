import 'package:app/flutter.dart';

/// Step 3 of onboarding: final confirmation screen with a button that takes
/// the user to the store home screen.
class const OnboardingReadyStep({
  super.key,
  required final VoidCallback onBack,
  required final VoidCallback onFinish,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.small(
            leading: AppBarBackButton(onPressed: onBack),
            title: const SizedBox.shrink(),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: .fromLTRB(
                padding.left + 24.0,
                16.0,
                padding.right + 24.0,
                padding.bottom + 24.0,
              ),
              child: Flex.vertical(
                crossAxisAlignment: .stretch,
                children: [
                  const Flexible.tight(child: SizedBox.shrink()),
                  Align.center(
                    child: SizedBox.square(
                      dimension: 112.0,
                      child: Surface(
                        clipBehavior: .antiAlias,
                        shape: RoundedPolygonBorder(
                          polygon: MaterialShapes.cookie9Sided,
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
                    "Всё готово",
                    style: typescaleTheme.headlineMediumEmphasized.toTextStyle(
                      color: colorTheme.onSurface,
                    ),
                    textAlign: .center,
                  ),
                  const SizedBox(height: 12.0),
                  Text(
                    "Изучайте приложения Университета ИТМО, ищите по "
                    "категориям и устанавливайте сборки напрямую на "
                    "устройство.",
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
                      onPressed: onFinish,
                      child: const Text("Перейти в каталог"),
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
