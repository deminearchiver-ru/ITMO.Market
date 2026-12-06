import 'package:app/flutter.dart';

void main() {
  runApp(const MainApp());
}

class const MainApp({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromDynamicScheme(
      .withDefaults(variant: .vibrant, specVersion: .spec2026),
    );
    const baseline = TextStyle(
      fontFamily: "Google Sans Flex",
      fontFamilyFallback: ["Google Sans"],
      fontVariations: [FontVariation("ROND", 0.0)],
    );
    const emphasized = TextStyle(
      fontFamily: "Google Sans Flex",
      fontFamilyFallback: ["Google Sans"],
      fontVariations: [FontVariation("ROND", 100.0)],
    );
    return MaterialApp(
      theme: ThemeData(
        platform: .android,
        visualDensity: .standard,
        fontFamily: "Google Sans Flex",
        colorScheme: colorScheme.toBaseline(),
        typography: Typography(
          colorScheme: colorScheme,
          typeface: const TextTheme(
            displayLarge: baseline,
            displayMedium: baseline,
            displaySmall: baseline,
            headlineLarge: baseline,
            headlineMedium: baseline,
            headlineSmall: baseline,
            titleLarge: baseline,
            titleMedium: baseline,
            titleSmall: baseline,
            bodyLarge: baseline,
            bodyMedium: baseline,
            bodySmall: baseline,
            labelLarge: baseline,
            labelMedium: baseline,
            labelSmall: baseline,
            displayLargeEmphasized: emphasized,
            displayMediumEmphasized: emphasized,
            displaySmallEmphasized: emphasized,
            headlineLargeEmphasized: emphasized,
            headlineMediumEmphasized: emphasized,
            headlineSmallEmphasized: emphasized,
            titleLargeEmphasized: emphasized,
            titleMediumEmphasized: emphasized,
            titleSmallEmphasized: emphasized,
            bodyLargeEmphasized: emphasized,
            bodyMediumEmphasized: emphasized,
            bodySmallEmphasized: emphasized,
            labelLargeEmphasized: emphasized,
            labelMediumEmphasized: emphasized,
            labelSmallEmphasized: emphasized,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          variant: .material3Expressive,
        ),
      ),
      home: const _Example(),
    );
  }
}

class _Example extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          style: ButtonStyle(sizeVariant: .large),
          onPressed: () {},
          child: const Text("AAAAAA"),
        ),
      ),
    );
  }
}
