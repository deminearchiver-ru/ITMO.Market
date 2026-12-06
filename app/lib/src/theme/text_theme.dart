import 'package:app/flutter.dart';

import 'package:material_ui/material_ui.dart' as flutter;

typedef BaselineTextThemeDelta = flutter.TextTheme;

@immutable
abstract class const TextThemeDelta._()
    with Diagnosticable
    implements BaselineTextThemeDelta {
  const factory({
    TextStyle? displayLarge,
    TextStyle? displayMedium,
    TextStyle? displaySmall,
    TextStyle? headlineLarge,
    TextStyle? headlineMedium,
    TextStyle? headlineSmall,
    TextStyle? titleLarge,
    TextStyle? titleMedium,
    TextStyle? titleSmall,
    TextStyle? bodyLarge,
    TextStyle? bodyMedium,
    TextStyle? bodySmall,
    TextStyle? labelLarge,
    TextStyle? labelMedium,
    TextStyle? labelSmall,
    TextStyle? displayLargeEmphasized,
    TextStyle? displayMediumEmphasized,
    TextStyle? displaySmallEmphasized,
    TextStyle? headlineLargeEmphasized,
    TextStyle? headlineMediumEmphasized,
    TextStyle? headlineSmallEmphasized,
    TextStyle? titleLargeEmphasized,
    TextStyle? titleMediumEmphasized,
    TextStyle? titleSmallEmphasized,
    TextStyle? bodyLargeEmphasized,
    TextStyle? bodyMediumEmphasized,
    TextStyle? bodySmallEmphasized,
    TextStyle? labelLargeEmphasized,
    TextStyle? labelMediumEmphasized,
    TextStyle? labelSmallEmphasized,
  }) = _TextThemeDelta;

  factory fromBaseline(BaselineTextThemeDelta value) => value is TextThemeDelta
      ? value
      : TextThemeDelta(
          displayLarge: value.displayLarge,
          displayMedium: value.displayMedium,
          displaySmall: value.displaySmall,
          headlineLarge: value.headlineLarge,
          headlineMedium: value.headlineMedium,
          headlineSmall: value.headlineSmall,
          titleLarge: value.titleLarge,
          titleMedium: value.titleMedium,
          titleSmall: value.titleSmall,
          bodyLarge: value.bodyLarge,
          bodyMedium: value.bodyMedium,
          bodySmall: value.bodySmall,
          labelLarge: value.labelLarge,
          labelMedium: value.labelMedium,
          labelSmall: value.labelSmall,
        );

  @override
  TextStyle? get displayLarge;

  @override
  TextStyle? get displayMedium;

  @override
  TextStyle? get displaySmall;

  @override
  TextStyle? get headlineLarge;

  @override
  TextStyle? get headlineMedium;

  @override
  TextStyle? get headlineSmall;

  @override
  TextStyle? get titleLarge;

  @override
  TextStyle? get titleMedium;

  @override
  TextStyle? get titleSmall;

  @override
  TextStyle? get bodyLarge;

  @override
  TextStyle? get bodyMedium;

  @override
  TextStyle? get bodySmall;

  @override
  TextStyle? get labelLarge;

  @override
  TextStyle? get labelMedium;

  @override
  TextStyle? get labelSmall;

  TextStyle? get displayLargeEmphasized;

  TextStyle? get displayMediumEmphasized;

  TextStyle? get displaySmallEmphasized;

  TextStyle? get headlineLargeEmphasized;

  TextStyle? get headlineMediumEmphasized;

  TextStyle? get headlineSmallEmphasized;

  TextStyle? get titleLargeEmphasized;

  TextStyle? get titleMediumEmphasized;

  TextStyle? get titleSmallEmphasized;

  TextStyle? get bodyLargeEmphasized;

  TextStyle? get bodyMediumEmphasized;

  TextStyle? get bodySmallEmphasized;

  TextStyle? get labelLargeEmphasized;

  TextStyle? get labelMediumEmphasized;

  TextStyle? get labelSmallEmphasized;

  @override
  TextThemeDelta copyWith({
    TextStyle? displayLarge,
    TextStyle? displayMedium,
    TextStyle? displaySmall,
    TextStyle? headlineLarge,
    TextStyle? headlineMedium,
    TextStyle? headlineSmall,
    TextStyle? titleLarge,
    TextStyle? titleMedium,
    TextStyle? titleSmall,
    TextStyle? bodyLarge,
    TextStyle? bodyMedium,
    TextStyle? bodySmall,
    TextStyle? labelLarge,
    TextStyle? labelMedium,
    TextStyle? labelSmall,
    TextStyle? displayLargeEmphasized,
    TextStyle? displayMediumEmphasized,
    TextStyle? displaySmallEmphasized,
    TextStyle? headlineLargeEmphasized,
    TextStyle? headlineMediumEmphasized,
    TextStyle? headlineSmallEmphasized,
    TextStyle? titleLargeEmphasized,
    TextStyle? titleMediumEmphasized,
    TextStyle? titleSmallEmphasized,
    TextStyle? bodyLargeEmphasized,
    TextStyle? bodyMediumEmphasized,
    TextStyle? bodySmallEmphasized,
    TextStyle? labelLargeEmphasized,
    TextStyle? labelMediumEmphasized,
    TextStyle? labelSmallEmphasized,
  }) => TextThemeDelta(
    displayLarge: displayLarge ?? this.displayLarge,
    displayMedium: displayMedium ?? this.displayMedium,
    displaySmall: displaySmall ?? this.displaySmall,
    headlineLarge: headlineLarge ?? this.headlineLarge,
    headlineMedium: headlineMedium ?? this.headlineMedium,
    headlineSmall: headlineSmall ?? this.headlineSmall,
    titleLarge: titleLarge ?? this.titleLarge,
    titleMedium: titleMedium ?? this.titleMedium,
    titleSmall: titleSmall ?? this.titleSmall,
    bodyLarge: bodyLarge ?? this.bodyLarge,
    bodyMedium: bodyMedium ?? this.bodyMedium,
    bodySmall: bodySmall ?? this.bodySmall,
    labelLarge: labelLarge ?? this.labelLarge,
    labelMedium: labelMedium ?? this.labelMedium,
    labelSmall: labelSmall ?? this.labelSmall,
    displayLargeEmphasized:
        displayLargeEmphasized ?? this.displayLargeEmphasized,
    displayMediumEmphasized:
        displayMediumEmphasized ?? this.displayMediumEmphasized,
    displaySmallEmphasized:
        displaySmallEmphasized ?? this.displaySmallEmphasized,
    headlineLargeEmphasized:
        headlineLargeEmphasized ?? this.headlineLargeEmphasized,
    headlineMediumEmphasized:
        headlineMediumEmphasized ?? this.headlineMediumEmphasized,
    headlineSmallEmphasized:
        headlineSmallEmphasized ?? this.headlineSmallEmphasized,
    titleLargeEmphasized: titleLargeEmphasized ?? this.titleLargeEmphasized,
    titleMediumEmphasized: titleMediumEmphasized ?? this.titleMediumEmphasized,
    titleSmallEmphasized: titleSmallEmphasized ?? this.titleSmallEmphasized,
    bodyLargeEmphasized: bodyLargeEmphasized ?? this.bodyLargeEmphasized,
    bodyMediumEmphasized: bodyMediumEmphasized ?? this.bodyMediumEmphasized,
    bodySmallEmphasized: bodySmallEmphasized ?? this.bodySmallEmphasized,
    labelLargeEmphasized: labelLargeEmphasized ?? this.labelLargeEmphasized,
    labelMediumEmphasized: labelMediumEmphasized ?? this.labelMediumEmphasized,
    labelSmallEmphasized: labelSmallEmphasized ?? this.labelSmallEmphasized,
  );

  @override
  TextThemeDelta merge(BaselineTextThemeDelta? other) => other != null
      ? other is TextThemeDelta
            ? copyWith(
                displayLarge:
                    displayLarge?.merge(other.displayLarge) ??
                    other.displayLarge,
                displayMedium:
                    displayMedium?.merge(other.displayMedium) ??
                    other.displayMedium,
                displaySmall:
                    displaySmall?.merge(other.displaySmall) ??
                    other.displaySmall,
                headlineLarge:
                    headlineLarge?.merge(other.headlineLarge) ??
                    other.headlineLarge,
                headlineMedium:
                    headlineMedium?.merge(other.headlineMedium) ??
                    other.headlineMedium,
                headlineSmall:
                    headlineSmall?.merge(other.headlineSmall) ??
                    other.headlineSmall,
                titleLarge:
                    titleLarge?.merge(other.titleLarge) ?? other.titleLarge,
                titleMedium:
                    titleMedium?.merge(other.titleMedium) ?? other.titleMedium,
                titleSmall:
                    titleSmall?.merge(other.titleSmall) ?? other.titleSmall,
                bodyLarge: bodyLarge?.merge(other.bodyLarge) ?? other.bodyLarge,
                bodyMedium:
                    bodyMedium?.merge(other.bodyMedium) ?? other.bodyMedium,
                bodySmall: bodySmall?.merge(other.bodySmall) ?? other.bodySmall,
                labelLarge:
                    labelLarge?.merge(other.labelLarge) ?? other.labelLarge,
                labelMedium:
                    labelMedium?.merge(other.labelMedium) ?? other.labelMedium,
                labelSmall:
                    labelSmall?.merge(other.labelSmall) ?? other.labelSmall,
                displayLargeEmphasized:
                    displayLargeEmphasized?.merge(
                      other.displayLargeEmphasized,
                    ) ??
                    other.displayLargeEmphasized,
                displayMediumEmphasized:
                    displayMediumEmphasized?.merge(
                      other.displayMediumEmphasized,
                    ) ??
                    other.displayMediumEmphasized,
                displaySmallEmphasized:
                    displaySmallEmphasized?.merge(
                      other.displaySmallEmphasized,
                    ) ??
                    other.displaySmallEmphasized,
                headlineLargeEmphasized:
                    headlineLargeEmphasized?.merge(
                      other.headlineLargeEmphasized,
                    ) ??
                    other.headlineLargeEmphasized,
                headlineMediumEmphasized:
                    headlineMediumEmphasized?.merge(
                      other.headlineMediumEmphasized,
                    ) ??
                    other.headlineMediumEmphasized,
                headlineSmallEmphasized:
                    headlineSmallEmphasized?.merge(
                      other.headlineSmallEmphasized,
                    ) ??
                    other.headlineSmallEmphasized,
                titleLargeEmphasized:
                    titleLargeEmphasized?.merge(other.titleLargeEmphasized) ??
                    other.titleLargeEmphasized,
                titleMediumEmphasized:
                    titleMediumEmphasized?.merge(other.titleMediumEmphasized) ??
                    other.titleMediumEmphasized,
                titleSmallEmphasized:
                    titleSmallEmphasized?.merge(other.titleSmallEmphasized) ??
                    other.titleSmallEmphasized,
                bodyLargeEmphasized:
                    bodyLargeEmphasized?.merge(other.bodyLargeEmphasized) ??
                    other.bodyLargeEmphasized,
                bodyMediumEmphasized:
                    bodyMediumEmphasized?.merge(other.bodyMediumEmphasized) ??
                    other.bodyMediumEmphasized,
                bodySmallEmphasized:
                    bodySmallEmphasized?.merge(other.bodySmallEmphasized) ??
                    other.bodySmallEmphasized,
                labelLargeEmphasized:
                    labelLargeEmphasized?.merge(other.labelLargeEmphasized) ??
                    other.labelLargeEmphasized,
                labelMediumEmphasized:
                    labelMediumEmphasized?.merge(other.labelMediumEmphasized) ??
                    other.labelMediumEmphasized,
                labelSmallEmphasized:
                    labelSmallEmphasized?.merge(other.labelSmallEmphasized) ??
                    other.labelSmallEmphasized,
              )
            : copyWith(
                displayLarge:
                    displayLarge?.merge(other.displayLarge) ??
                    other.displayLarge,
                displayMedium:
                    displayMedium?.merge(other.displayMedium) ??
                    other.displayMedium,
                displaySmall:
                    displaySmall?.merge(other.displaySmall) ??
                    other.displaySmall,
                headlineLarge:
                    headlineLarge?.merge(other.headlineLarge) ??
                    other.headlineLarge,
                headlineMedium:
                    headlineMedium?.merge(other.headlineMedium) ??
                    other.headlineMedium,
                headlineSmall:
                    headlineSmall?.merge(other.headlineSmall) ??
                    other.headlineSmall,
                titleLarge:
                    titleLarge?.merge(other.titleLarge) ?? other.titleLarge,
                titleMedium:
                    titleMedium?.merge(other.titleMedium) ?? other.titleMedium,
                titleSmall:
                    titleSmall?.merge(other.titleSmall) ?? other.titleSmall,
                bodyLarge: bodyLarge?.merge(other.bodyLarge) ?? other.bodyLarge,
                bodyMedium:
                    bodyMedium?.merge(other.bodyMedium) ?? other.bodyMedium,
                bodySmall: bodySmall?.merge(other.bodySmall) ?? other.bodySmall,
                labelLarge:
                    labelLarge?.merge(other.labelLarge) ?? other.labelLarge,
                labelMedium:
                    labelMedium?.merge(other.labelMedium) ?? other.labelMedium,
                labelSmall:
                    labelSmall?.merge(other.labelSmall) ?? other.labelSmall,
              )
      : this;

  @override
  TextThemeDelta apply({
    String? fontFamily,
    List<String>? fontFamilyFallback,
    String? package,
    double fontSizeFactor = 1.0,
    double fontSizeDelta = 0.0,
    double letterSpacingFactor = 1.0,
    double letterSpacingDelta = 0.0,
    double wordSpacingFactor = 1.0,
    double wordSpacingDelta = 0.0,
    double heightFactor = 1.0,
    double heightDelta = 0.0,
    Color? displayColor,
    Color? bodyColor,
    TextDecoration? decoration,
    Color? decorationColor,
    TextDecorationStyle? decorationStyle,
    List<FontFeature>? fontFeatures,
    List<FontVariation>? fontVariations,
  }) {
    TextStyle? applyTo(TextStyle? style, Color? color) => style?.apply(
      color: color,
      decoration: decoration,
      decorationColor: decorationColor,
      decorationStyle: decorationStyle,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      fontSizeFactor: fontSizeFactor,
      fontSizeDelta: fontSizeDelta,
      letterSpacingDelta: letterSpacingDelta,
      letterSpacingFactor: letterSpacingFactor,
      wordSpacingDelta: wordSpacingDelta,
      wordSpacingFactor: wordSpacingFactor,
      heightFactor: heightFactor,
      heightDelta: heightDelta,
      package: package,
      fontFeatures: fontFeatures,
      fontVariations: fontVariations,
    );

    return TextThemeDelta(
      displayLarge: applyTo(displayLarge, displayColor),
      displayMedium: applyTo(displayMedium, displayColor),
      displaySmall: applyTo(displaySmall, displayColor),
      headlineLarge: applyTo(headlineLarge, displayColor),
      headlineMedium: applyTo(headlineMedium, displayColor),
      headlineSmall: applyTo(headlineSmall, bodyColor),
      titleLarge: applyTo(titleLarge, bodyColor),
      titleMedium: applyTo(titleMedium, bodyColor),
      titleSmall: applyTo(titleSmall, bodyColor),
      bodyLarge: applyTo(bodyLarge, bodyColor),
      bodyMedium: applyTo(bodyMedium, bodyColor),
      bodySmall: applyTo(bodySmall, displayColor),
      labelLarge: applyTo(labelLarge, bodyColor),
      labelMedium: applyTo(labelMedium, bodyColor),
      labelSmall: applyTo(labelSmall, bodyColor),
      displayLargeEmphasized: applyTo(displayLargeEmphasized, displayColor),
      displayMediumEmphasized: applyTo(displayMediumEmphasized, displayColor),
      displaySmallEmphasized: applyTo(displaySmallEmphasized, displayColor),
      headlineLargeEmphasized: applyTo(headlineLargeEmphasized, displayColor),
      headlineMediumEmphasized: applyTo(headlineMediumEmphasized, displayColor),
      headlineSmallEmphasized: applyTo(headlineSmallEmphasized, bodyColor),
      titleLargeEmphasized: applyTo(titleLargeEmphasized, bodyColor),
      titleMediumEmphasized: applyTo(titleMediumEmphasized, bodyColor),
      titleSmallEmphasized: applyTo(titleSmallEmphasized, bodyColor),
      bodyLargeEmphasized: applyTo(bodyLargeEmphasized, bodyColor),
      bodyMediumEmphasized: applyTo(bodyMediumEmphasized, bodyColor),
      bodySmallEmphasized: applyTo(bodySmallEmphasized, displayColor),
      labelLargeEmphasized: applyTo(labelLargeEmphasized, bodyColor),
      labelMediumEmphasized: applyTo(labelMediumEmphasized, bodyColor),
      labelSmallEmphasized: applyTo(labelSmallEmphasized, bodyColor),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextStyle>(
          "displayLarge",
          displayLarge,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "displayMedium",
          displayMedium,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "displaySmall",
          displaySmall,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "headlineLarge",
          headlineLarge,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "headlineMedium",
          headlineMedium,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "headlineSmall",
          headlineSmall,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "titleLarge",
          titleLarge,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "titleMedium",
          titleMedium,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "titleSmall",
          titleSmall,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "bodyLarge",
          bodyLarge,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "bodyMedium",
          bodyMedium,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "bodySmall",
          bodySmall,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "labelLarge",
          labelLarge,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "labelMedium",
          labelMedium,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "labelSmall",
          labelSmall,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "displayLargeEmphasized",
          displayLargeEmphasized,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "displayMediumEmphasized",
          displayMediumEmphasized,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "displaySmallEmphasized",
          displaySmallEmphasized,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "headlineLargeEmphasized",
          headlineLargeEmphasized,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "headlineMediumEmphasized",
          headlineMediumEmphasized,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "headlineSmallEmphasized",
          headlineSmallEmphasized,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "titleLargeEmphasized",
          titleLargeEmphasized,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "titleMediumEmphasized",
          titleMediumEmphasized,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "titleSmallEmphasized",
          titleSmallEmphasized,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "bodyLargeEmphasized",
          bodyLargeEmphasized,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "bodyMediumEmphasized",
          bodyMediumEmphasized,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "bodySmallEmphasized",
          bodySmallEmphasized,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "labelLargeEmphasized",
          labelLargeEmphasized,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "labelMediumEmphasized",
          labelMediumEmphasized,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "labelSmallEmphasized",
          labelSmallEmphasized,
          defaultValue: null,
        ),
      );
  }

  static TextThemeDelta lerp(
    BaselineTextThemeDelta? a,
    BaselineTextThemeDelta? b,
    double t,
  ) {
    if (identical(a, b) && a != null) {
      return .fromBaseline(a);
    }
    return TextThemeDelta(
      displayLarge: TextStyle.lerp(a?.displayLarge, b?.displayLarge, t),
      displayMedium: TextStyle.lerp(a?.displayMedium, b?.displayMedium, t),
      displaySmall: TextStyle.lerp(a?.displaySmall, b?.displaySmall, t),
      headlineLarge: TextStyle.lerp(a?.headlineLarge, b?.headlineLarge, t),
      headlineMedium: TextStyle.lerp(a?.headlineMedium, b?.headlineMedium, t),
      headlineSmall: TextStyle.lerp(a?.headlineSmall, b?.headlineSmall, t),
      titleLarge: TextStyle.lerp(a?.titleLarge, b?.titleLarge, t),
      titleMedium: TextStyle.lerp(a?.titleMedium, b?.titleMedium, t),
      titleSmall: TextStyle.lerp(a?.titleSmall, b?.titleSmall, t),
      bodyLarge: TextStyle.lerp(a?.bodyLarge, b?.bodyLarge, t),
      bodyMedium: TextStyle.lerp(a?.bodyMedium, b?.bodyMedium, t),
      bodySmall: TextStyle.lerp(a?.bodySmall, b?.bodySmall, t),
      labelLarge: TextStyle.lerp(a?.labelLarge, b?.labelLarge, t),
      labelMedium: TextStyle.lerp(a?.labelMedium, b?.labelMedium, t),
      labelSmall: TextStyle.lerp(a?.labelSmall, b?.labelSmall, t),
      displayLargeEmphasized: TextStyle.lerp(
        a is TextThemeDelta ? a.displayLargeEmphasized : null,
        b is TextThemeDelta ? b.displayLargeEmphasized : null,
        t,
      ),
      displayMediumEmphasized: TextStyle.lerp(
        a is TextThemeDelta ? a.displayMediumEmphasized : null,
        b is TextThemeDelta ? b.displayMediumEmphasized : null,
        t,
      ),
      displaySmallEmphasized: TextStyle.lerp(
        a is TextThemeDelta ? a.displaySmallEmphasized : null,
        b is TextThemeDelta ? b.displaySmallEmphasized : null,
        t,
      ),
      headlineLargeEmphasized: TextStyle.lerp(
        a is TextThemeDelta ? a.headlineLargeEmphasized : null,
        b is TextThemeDelta ? b.headlineLargeEmphasized : null,
        t,
      ),
      headlineMediumEmphasized: TextStyle.lerp(
        a is TextThemeDelta ? a.headlineMediumEmphasized : null,
        b is TextThemeDelta ? b.headlineMediumEmphasized : null,
        t,
      ),
      headlineSmallEmphasized: TextStyle.lerp(
        a is TextThemeDelta ? a.headlineSmallEmphasized : null,
        b is TextThemeDelta ? b.headlineSmallEmphasized : null,
        t,
      ),
      titleLargeEmphasized: TextStyle.lerp(
        a is TextThemeDelta ? a.titleLargeEmphasized : null,
        b is TextThemeDelta ? b.titleLargeEmphasized : null,
        t,
      ),
      titleMediumEmphasized: TextStyle.lerp(
        a is TextThemeDelta ? a.titleMediumEmphasized : null,
        b is TextThemeDelta ? b.titleMediumEmphasized : null,
        t,
      ),
      titleSmallEmphasized: TextStyle.lerp(
        a is TextThemeDelta ? a.titleSmallEmphasized : null,
        b is TextThemeDelta ? b.titleSmallEmphasized : null,
        t,
      ),
      bodyLargeEmphasized: TextStyle.lerp(
        a is TextThemeDelta ? a.bodyLargeEmphasized : null,
        b is TextThemeDelta ? b.bodyLargeEmphasized : null,
        t,
      ),
      bodyMediumEmphasized: TextStyle.lerp(
        a is TextThemeDelta ? a.bodyMediumEmphasized : null,
        b is TextThemeDelta ? b.bodyMediumEmphasized : null,
        t,
      ),
      bodySmallEmphasized: TextStyle.lerp(
        a is TextThemeDelta ? a.bodySmallEmphasized : null,
        b is TextThemeDelta ? b.bodySmallEmphasized : null,
        t,
      ),
      labelLargeEmphasized: TextStyle.lerp(
        a is TextThemeDelta ? a.labelLargeEmphasized : null,
        b is TextThemeDelta ? b.labelLargeEmphasized : null,
        t,
      ),
      labelMediumEmphasized: TextStyle.lerp(
        a is TextThemeDelta ? a.labelMediumEmphasized : null,
        b is TextThemeDelta ? b.labelMediumEmphasized : null,
        t,
      ),
      labelSmallEmphasized: TextStyle.lerp(
        a is TextThemeDelta ? a.labelSmallEmphasized : null,
        b is TextThemeDelta ? b.labelSmallEmphasized : null,
        t,
      ),
    );
  }

  static TextThemeDelta of(BuildContext context) {
    final result = Theme.of(context).textTheme;
    if (result is TextThemeDelta) return result;
    return TextThemeDelta(
      displayLarge: result.displayLarge,
      displayMedium: result.displayMedium,
      displaySmall: result.displaySmall,
      headlineLarge: result.headlineLarge,
      headlineMedium: result.headlineMedium,
      headlineSmall: result.headlineSmall,
      titleLarge: result.titleLarge,
      titleMedium: result.titleMedium,
      titleSmall: result.titleSmall,
      bodyLarge: result.bodyLarge,
      bodyMedium: result.bodyMedium,
      bodySmall: result.bodySmall,
      labelLarge: result.labelLarge,
      labelMedium: result.labelMedium,
      labelSmall: result.labelSmall,
    );
  }
}

final class const _TextThemeDelta({
  @override final TextStyle? displayLarge,
  @override final TextStyle? displayMedium,
  @override final TextStyle? displaySmall,
  @override final TextStyle? headlineLarge,
  @override final TextStyle? headlineMedium,
  @override final TextStyle? headlineSmall,
  @override final TextStyle? titleLarge,
  @override final TextStyle? titleMedium,
  @override final TextStyle? titleSmall,
  @override final TextStyle? bodyLarge,
  @override final TextStyle? bodyMedium,
  @override final TextStyle? bodySmall,
  @override final TextStyle? labelLarge,
  @override final TextStyle? labelMedium,
  @override final TextStyle? labelSmall,
  @override final TextStyle? displayLargeEmphasized,
  @override final TextStyle? displayMediumEmphasized,
  @override final TextStyle? displaySmallEmphasized,
  @override final TextStyle? headlineLargeEmphasized,
  @override final TextStyle? headlineMediumEmphasized,
  @override final TextStyle? headlineSmallEmphasized,
  @override final TextStyle? titleLargeEmphasized,
  @override final TextStyle? titleMediumEmphasized,
  @override final TextStyle? titleSmallEmphasized,
  @override final TextStyle? bodyLargeEmphasized,
  @override final TextStyle? bodyMediumEmphasized,
  @override final TextStyle? bodySmallEmphasized,
  @override final TextStyle? labelLargeEmphasized,
  @override final TextStyle? labelMediumEmphasized,
  @override final TextStyle? labelSmallEmphasized,
}) extends TextThemeDelta {
  this : super._();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _TextThemeDelta &&
          displayLarge == other.displayLarge &&
          displayMedium == other.displayMedium &&
          displaySmall == other.displaySmall &&
          headlineLarge == other.headlineLarge &&
          headlineMedium == other.headlineMedium &&
          headlineSmall == other.headlineSmall &&
          titleLarge == other.titleLarge &&
          titleMedium == other.titleMedium &&
          titleSmall == other.titleSmall &&
          bodyLarge == other.bodyLarge &&
          bodyMedium == other.bodyMedium &&
          bodySmall == other.bodySmall &&
          labelLarge == other.labelLarge &&
          labelMedium == other.labelMedium &&
          labelSmall == other.labelSmall &&
          displayLargeEmphasized == other.displayLargeEmphasized &&
          displayMediumEmphasized == other.displayMediumEmphasized &&
          displaySmallEmphasized == other.displaySmallEmphasized &&
          headlineLargeEmphasized == other.headlineLargeEmphasized &&
          headlineMediumEmphasized == other.headlineMediumEmphasized &&
          headlineSmallEmphasized == other.headlineSmallEmphasized &&
          titleLargeEmphasized == other.titleLargeEmphasized &&
          titleMediumEmphasized == other.titleMediumEmphasized &&
          titleSmallEmphasized == other.titleSmallEmphasized &&
          bodyLargeEmphasized == other.bodyLargeEmphasized &&
          bodyMediumEmphasized == other.bodyMediumEmphasized &&
          bodySmallEmphasized == other.bodySmallEmphasized &&
          labelLargeEmphasized == other.labelLargeEmphasized &&
          labelMediumEmphasized == other.labelMediumEmphasized &&
          labelSmallEmphasized == other.labelSmallEmphasized;

  @override
  int get hashCode => Object.hash(
    Object.hash(
      displayLarge,
      displayMedium,
      displaySmall,
      headlineLarge,
      headlineMedium,
      headlineSmall,
      titleLarge,
      titleMedium,
      titleSmall,
      bodyLarge,
      bodyMedium,
      bodySmall,
      labelLarge,
      labelMedium,
      labelSmall,
      displayLargeEmphasized,
      displayMediumEmphasized,
      displaySmallEmphasized,
      headlineLargeEmphasized,
      headlineMediumEmphasized,
    ),
    headlineSmallEmphasized,
    titleLargeEmphasized,
    titleMediumEmphasized,
    titleSmallEmphasized,
    bodyLargeEmphasized,
    bodyMediumEmphasized,
    bodySmallEmphasized,
    labelLargeEmphasized,
    labelMediumEmphasized,
    labelSmallEmphasized,
  );
}

@immutable
abstract class const TextTheme._()
    with Diagnosticable
    implements TextThemeDelta {
  const factory({
    required TextStyle displayLarge,
    required TextStyle displayMedium,
    required TextStyle displaySmall,
    required TextStyle headlineLarge,
    required TextStyle headlineMedium,
    required TextStyle headlineSmall,
    required TextStyle titleLarge,
    required TextStyle titleMedium,
    required TextStyle titleSmall,
    required TextStyle bodyLarge,
    required TextStyle bodyMedium,
    required TextStyle bodySmall,
    required TextStyle labelLarge,
    required TextStyle labelMedium,
    required TextStyle labelSmall,
    required TextStyle displayLargeEmphasized,
    required TextStyle displayMediumEmphasized,
    required TextStyle displaySmallEmphasized,
    required TextStyle headlineLargeEmphasized,
    required TextStyle headlineMediumEmphasized,
    required TextStyle headlineSmallEmphasized,
    required TextStyle titleLargeEmphasized,
    required TextStyle titleMediumEmphasized,
    required TextStyle titleSmallEmphasized,
    required TextStyle bodyLargeEmphasized,
    required TextStyle bodyMediumEmphasized,
    required TextStyle bodySmallEmphasized,
    required TextStyle labelLargeEmphasized,
    required TextStyle labelMediumEmphasized,
    required TextStyle labelSmallEmphasized,
  }) = _TextTheme;

  @override
  TextStyle get displayLarge;

  @override
  TextStyle get displayMedium;

  @override
  TextStyle get displaySmall;

  @override
  TextStyle get headlineLarge;

  @override
  TextStyle get headlineMedium;

  @override
  TextStyle get headlineSmall;

  @override
  TextStyle get titleLarge;

  @override
  TextStyle get titleMedium;

  @override
  TextStyle get titleSmall;

  @override
  TextStyle get bodyLarge;

  @override
  TextStyle get bodyMedium;

  @override
  TextStyle get bodySmall;

  @override
  TextStyle get labelLarge;

  @override
  TextStyle get labelMedium;

  @override
  TextStyle get labelSmall;

  @override
  TextStyle get displayLargeEmphasized;

  @override
  TextStyle get displayMediumEmphasized;

  @override
  TextStyle get displaySmallEmphasized;

  @override
  TextStyle get headlineLargeEmphasized;

  @override
  TextStyle get headlineMediumEmphasized;

  @override
  TextStyle get headlineSmallEmphasized;

  @override
  TextStyle get titleLargeEmphasized;

  @override
  TextStyle get titleMediumEmphasized;

  @override
  TextStyle get titleSmallEmphasized;

  @override
  TextStyle get bodyLargeEmphasized;

  @override
  TextStyle get bodyMediumEmphasized;

  @override
  TextStyle get bodySmallEmphasized;

  @override
  TextStyle get labelLargeEmphasized;

  @override
  TextStyle get labelMediumEmphasized;

  @override
  TextStyle get labelSmallEmphasized;

  @override
  TextTheme copyWith({
    TextStyle? displayLarge,
    TextStyle? displayMedium,
    TextStyle? displaySmall,
    TextStyle? headlineLarge,
    TextStyle? headlineMedium,
    TextStyle? headlineSmall,
    TextStyle? titleLarge,
    TextStyle? titleMedium,
    TextStyle? titleSmall,
    TextStyle? bodyLarge,
    TextStyle? bodyMedium,
    TextStyle? bodySmall,
    TextStyle? labelLarge,
    TextStyle? labelMedium,
    TextStyle? labelSmall,
    TextStyle? displayLargeEmphasized,
    TextStyle? displayMediumEmphasized,
    TextStyle? displaySmallEmphasized,
    TextStyle? headlineLargeEmphasized,
    TextStyle? headlineMediumEmphasized,
    TextStyle? headlineSmallEmphasized,
    TextStyle? titleLargeEmphasized,
    TextStyle? titleMediumEmphasized,
    TextStyle? titleSmallEmphasized,
    TextStyle? bodyLargeEmphasized,
    TextStyle? bodyMediumEmphasized,
    TextStyle? bodySmallEmphasized,
    TextStyle? labelLargeEmphasized,
    TextStyle? labelMediumEmphasized,
    TextStyle? labelSmallEmphasized,
  }) => TextTheme(
    displayLarge: displayLarge ?? this.displayLarge,
    displayMedium: displayMedium ?? this.displayMedium,
    displaySmall: displaySmall ?? this.displaySmall,
    headlineLarge: headlineLarge ?? this.headlineLarge,
    headlineMedium: headlineMedium ?? this.headlineMedium,
    headlineSmall: headlineSmall ?? this.headlineSmall,
    titleLarge: titleLarge ?? this.titleLarge,
    titleMedium: titleMedium ?? this.titleMedium,
    titleSmall: titleSmall ?? this.titleSmall,
    bodyLarge: bodyLarge ?? this.bodyLarge,
    bodyMedium: bodyMedium ?? this.bodyMedium,
    bodySmall: bodySmall ?? this.bodySmall,
    labelLarge: labelLarge ?? this.labelLarge,
    labelMedium: labelMedium ?? this.labelMedium,
    labelSmall: labelSmall ?? this.labelSmall,
    displayLargeEmphasized:
        displayLargeEmphasized ?? this.displayLargeEmphasized,
    displayMediumEmphasized:
        displayMediumEmphasized ?? this.displayMediumEmphasized,
    displaySmallEmphasized:
        displaySmallEmphasized ?? this.displaySmallEmphasized,
    headlineLargeEmphasized:
        headlineLargeEmphasized ?? this.headlineLargeEmphasized,
    headlineMediumEmphasized:
        headlineMediumEmphasized ?? this.headlineMediumEmphasized,
    headlineSmallEmphasized:
        headlineSmallEmphasized ?? this.headlineSmallEmphasized,
    titleLargeEmphasized: titleLargeEmphasized ?? this.titleLargeEmphasized,
    titleMediumEmphasized: titleMediumEmphasized ?? this.titleMediumEmphasized,
    titleSmallEmphasized: titleSmallEmphasized ?? this.titleSmallEmphasized,
    bodyLargeEmphasized: bodyLargeEmphasized ?? this.bodyLargeEmphasized,
    bodyMediumEmphasized: bodyMediumEmphasized ?? this.bodyMediumEmphasized,
    bodySmallEmphasized: bodySmallEmphasized ?? this.bodySmallEmphasized,
    labelLargeEmphasized: labelLargeEmphasized ?? this.labelLargeEmphasized,
    labelMediumEmphasized: labelMediumEmphasized ?? this.labelMediumEmphasized,
    labelSmallEmphasized: labelSmallEmphasized ?? this.labelSmallEmphasized,
  );

  @override
  TextTheme merge(BaselineTextThemeDelta? other) => other != null
      ? other is TextThemeDelta
            ? copyWith(
                displayLarge: displayLarge.merge(other.displayLarge),
                displayMedium: displayMedium.merge(other.displayMedium),
                displaySmall: displaySmall.merge(other.displaySmall),
                headlineLarge: headlineLarge.merge(other.headlineLarge),
                headlineMedium: headlineMedium.merge(other.headlineMedium),
                headlineSmall: headlineSmall.merge(other.headlineSmall),
                titleLarge: titleLarge.merge(other.titleLarge),
                titleMedium: titleMedium.merge(other.titleMedium),
                titleSmall: titleSmall.merge(other.titleSmall),
                bodyLarge: bodyLarge.merge(other.bodyLarge),
                bodyMedium: bodyMedium.merge(other.bodyMedium),
                bodySmall: bodySmall.merge(other.bodySmall),
                labelLarge: labelLarge.merge(other.labelLarge),
                labelMedium: labelMedium.merge(other.labelMedium),
                labelSmall: labelSmall.merge(other.labelSmall),
                displayLargeEmphasized: displayLargeEmphasized.merge(
                  other.displayLargeEmphasized,
                ),
                displayMediumEmphasized: displayMediumEmphasized.merge(
                  other.displayMediumEmphasized,
                ),
                displaySmallEmphasized: displaySmallEmphasized.merge(
                  other.displaySmallEmphasized,
                ),
                headlineLargeEmphasized: headlineLargeEmphasized.merge(
                  other.headlineLargeEmphasized,
                ),
                headlineMediumEmphasized: headlineMediumEmphasized.merge(
                  other.headlineMediumEmphasized,
                ),
                headlineSmallEmphasized: headlineSmallEmphasized.merge(
                  other.headlineSmallEmphasized,
                ),
                titleLargeEmphasized: titleLargeEmphasized.merge(
                  other.titleLargeEmphasized,
                ),
                titleMediumEmphasized: titleMediumEmphasized.merge(
                  other.titleMediumEmphasized,
                ),
                titleSmallEmphasized: titleSmallEmphasized.merge(
                  other.titleSmallEmphasized,
                ),
                bodyLargeEmphasized: bodyLargeEmphasized.merge(
                  other.bodyLargeEmphasized,
                ),
                bodyMediumEmphasized: bodyMediumEmphasized.merge(
                  other.bodyMediumEmphasized,
                ),
                bodySmallEmphasized: bodySmallEmphasized.merge(
                  other.bodySmallEmphasized,
                ),
                labelLargeEmphasized: labelLargeEmphasized.merge(
                  other.labelLargeEmphasized,
                ),
                labelMediumEmphasized: labelMediumEmphasized.merge(
                  other.labelMediumEmphasized,
                ),
                labelSmallEmphasized: labelSmallEmphasized.merge(
                  other.labelSmallEmphasized,
                ),
              )
            : copyWith(
                displayLarge: displayLarge.merge(other.displayLarge),
                displayMedium: displayMedium.merge(other.displayMedium),
                displaySmall: displaySmall.merge(other.displaySmall),
                headlineLarge: headlineLarge.merge(other.headlineLarge),
                headlineMedium: headlineMedium.merge(other.headlineMedium),
                headlineSmall: headlineSmall.merge(other.headlineSmall),
                titleLarge: titleLarge.merge(other.titleLarge),
                titleMedium: titleMedium.merge(other.titleMedium),
                titleSmall: titleSmall.merge(other.titleSmall),
                bodyLarge: bodyLarge.merge(other.bodyLarge),
                bodyMedium: bodyMedium.merge(other.bodyMedium),
                bodySmall: bodySmall.merge(other.bodySmall),
                labelLarge: labelLarge.merge(other.labelLarge),
                labelMedium: labelMedium.merge(other.labelMedium),
                labelSmall: labelSmall.merge(other.labelSmall),
              )
      : this;

  @override
  TextTheme apply({
    String? fontFamily,
    List<String>? fontFamilyFallback,
    String? package,
    double fontSizeFactor = 1.0,
    double fontSizeDelta = 0.0,
    double letterSpacingFactor = 1.0,
    double letterSpacingDelta = 0.0,
    double wordSpacingFactor = 1.0,
    double wordSpacingDelta = 0.0,
    double heightFactor = 1.0,
    double heightDelta = 0.0,
    Color? displayColor,
    Color? bodyColor,
    TextDecoration? decoration,
    Color? decorationColor,
    TextDecorationStyle? decorationStyle,
    List<FontFeature>? fontFeatures,
    List<FontVariation>? fontVariations,
  }) {
    TextStyle applyTo(TextStyle style, Color? color) => style.apply(
      color: color,
      decoration: decoration,
      decorationColor: decorationColor,
      decorationStyle: decorationStyle,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      fontSizeFactor: fontSizeFactor,
      fontSizeDelta: fontSizeDelta,
      letterSpacingDelta: letterSpacingDelta,
      letterSpacingFactor: letterSpacingFactor,
      wordSpacingDelta: wordSpacingDelta,
      wordSpacingFactor: wordSpacingFactor,
      heightFactor: heightFactor,
      heightDelta: heightDelta,
      package: package,
      fontFeatures: fontFeatures,
      fontVariations: fontVariations,
    );

    return TextTheme(
      displayLarge: applyTo(displayLarge, displayColor),
      displayMedium: applyTo(displayMedium, displayColor),
      displaySmall: applyTo(displaySmall, displayColor),
      headlineLarge: applyTo(headlineLarge, displayColor),
      headlineMedium: applyTo(headlineMedium, displayColor),
      headlineSmall: applyTo(headlineSmall, bodyColor),
      titleLarge: applyTo(titleLarge, bodyColor),
      titleMedium: applyTo(titleMedium, bodyColor),
      titleSmall: applyTo(titleSmall, bodyColor),
      bodyLarge: applyTo(bodyLarge, bodyColor),
      bodyMedium: applyTo(bodyMedium, bodyColor),
      bodySmall: applyTo(bodySmall, displayColor),
      labelLarge: applyTo(labelLarge, bodyColor),
      labelMedium: applyTo(labelMedium, bodyColor),
      labelSmall: applyTo(labelSmall, bodyColor),
      displayLargeEmphasized: applyTo(displayLargeEmphasized, displayColor),
      displayMediumEmphasized: applyTo(displayMediumEmphasized, displayColor),
      displaySmallEmphasized: applyTo(displaySmallEmphasized, displayColor),
      headlineLargeEmphasized: applyTo(headlineLargeEmphasized, displayColor),
      headlineMediumEmphasized: applyTo(headlineMediumEmphasized, displayColor),
      headlineSmallEmphasized: applyTo(headlineSmallEmphasized, bodyColor),
      titleLargeEmphasized: applyTo(titleLargeEmphasized, bodyColor),
      titleMediumEmphasized: applyTo(titleMediumEmphasized, bodyColor),
      titleSmallEmphasized: applyTo(titleSmallEmphasized, bodyColor),
      bodyLargeEmphasized: applyTo(bodyLargeEmphasized, bodyColor),
      bodyMediumEmphasized: applyTo(bodyMediumEmphasized, bodyColor),
      bodySmallEmphasized: applyTo(bodySmallEmphasized, displayColor),
      labelLargeEmphasized: applyTo(labelLargeEmphasized, bodyColor),
      labelMediumEmphasized: applyTo(labelMediumEmphasized, bodyColor),
      labelSmallEmphasized: applyTo(labelSmallEmphasized, bodyColor),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<TextStyle>("displayLarge", displayLarge))
      ..add(DiagnosticsProperty<TextStyle>("displayMedium", displayMedium))
      ..add(DiagnosticsProperty<TextStyle>("displaySmall", displaySmall))
      ..add(DiagnosticsProperty<TextStyle>("headlineLarge", headlineLarge))
      ..add(DiagnosticsProperty<TextStyle>("headlineMedium", headlineMedium))
      ..add(DiagnosticsProperty<TextStyle>("headlineSmall", headlineSmall))
      ..add(DiagnosticsProperty<TextStyle>("titleLarge", titleLarge))
      ..add(DiagnosticsProperty<TextStyle>("titleMedium", titleMedium))
      ..add(DiagnosticsProperty<TextStyle>("titleSmall", titleSmall))
      ..add(DiagnosticsProperty<TextStyle>("bodyLarge", bodyLarge))
      ..add(DiagnosticsProperty<TextStyle>("bodyMedium", bodyMedium))
      ..add(DiagnosticsProperty<TextStyle>("bodySmall", bodySmall))
      ..add(DiagnosticsProperty<TextStyle>("labelLarge", labelLarge))
      ..add(DiagnosticsProperty<TextStyle>("labelMedium", labelMedium))
      ..add(DiagnosticsProperty<TextStyle>("labelSmall", labelSmall))
      ..add(
        DiagnosticsProperty<TextStyle>(
          "displayLargeEmphasized",
          displayLargeEmphasized,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "displayMediumEmphasized",
          displayMediumEmphasized,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "displaySmallEmphasized",
          displaySmallEmphasized,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "headlineLargeEmphasized",
          headlineLargeEmphasized,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "headlineMediumEmphasized",
          headlineMediumEmphasized,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "headlineSmallEmphasized",
          headlineSmallEmphasized,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "titleLargeEmphasized",
          titleLargeEmphasized,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "titleMediumEmphasized",
          titleMediumEmphasized,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "titleSmallEmphasized",
          titleSmallEmphasized,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "bodyLargeEmphasized",
          bodyLargeEmphasized,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "bodyMediumEmphasized",
          bodyMediumEmphasized,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "bodySmallEmphasized",
          bodySmallEmphasized,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "labelLargeEmphasized",
          labelLargeEmphasized,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "labelMediumEmphasized",
          labelMediumEmphasized,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          "labelSmallEmphasized",
          labelSmallEmphasized,
        ),
      );
  }

  /// Linearly interpolate between two text themes.
  ///
  /// {@macro dart.ui.shadow.lerp}
  static TextTheme lerp(TextTheme? a, TextTheme? b, double t) {
    if (identical(a, b) && a != null) {
      return a;
    }
    return TextTheme(
      displayLarge: TextStyle.lerp(a?.displayLarge, b?.displayLarge, t)!,
      displayMedium: TextStyle.lerp(a?.displayMedium, b?.displayMedium, t)!,
      displaySmall: TextStyle.lerp(a?.displaySmall, b?.displaySmall, t)!,
      headlineLarge: TextStyle.lerp(a?.headlineLarge, b?.headlineLarge, t)!,
      headlineMedium: TextStyle.lerp(a?.headlineMedium, b?.headlineMedium, t)!,
      headlineSmall: TextStyle.lerp(a?.headlineSmall, b?.headlineSmall, t)!,
      titleLarge: TextStyle.lerp(a?.titleLarge, b?.titleLarge, t)!,
      titleMedium: TextStyle.lerp(a?.titleMedium, b?.titleMedium, t)!,
      titleSmall: TextStyle.lerp(a?.titleSmall, b?.titleSmall, t)!,
      bodyLarge: TextStyle.lerp(a?.bodyLarge, b?.bodyLarge, t)!,
      bodyMedium: TextStyle.lerp(a?.bodyMedium, b?.bodyMedium, t)!,
      bodySmall: TextStyle.lerp(a?.bodySmall, b?.bodySmall, t)!,
      labelLarge: TextStyle.lerp(a?.labelLarge, b?.labelLarge, t)!,
      labelMedium: TextStyle.lerp(a?.labelMedium, b?.labelMedium, t)!,
      labelSmall: TextStyle.lerp(a?.labelSmall, b?.labelSmall, t)!,
      displayLargeEmphasized: TextStyle.lerp(
        a?.displayLargeEmphasized,
        b?.displayLargeEmphasized,
        t,
      )!,
      displayMediumEmphasized: TextStyle.lerp(
        a?.displayMediumEmphasized,
        b?.displayMediumEmphasized,
        t,
      )!,
      displaySmallEmphasized: TextStyle.lerp(
        a?.displaySmallEmphasized,
        b?.displaySmallEmphasized,
        t,
      )!,
      headlineLargeEmphasized: TextStyle.lerp(
        a?.headlineLargeEmphasized,
        b?.headlineLargeEmphasized,
        t,
      )!,
      headlineMediumEmphasized: TextStyle.lerp(
        a?.headlineMediumEmphasized,
        b?.headlineMediumEmphasized,
        t,
      )!,
      headlineSmallEmphasized: TextStyle.lerp(
        a?.headlineSmallEmphasized,
        b?.headlineSmallEmphasized,
        t,
      )!,
      titleLargeEmphasized: TextStyle.lerp(
        a?.titleLargeEmphasized,
        b?.titleLargeEmphasized,
        t,
      )!,
      titleMediumEmphasized: TextStyle.lerp(
        a?.titleMediumEmphasized,
        b?.titleMediumEmphasized,
        t,
      )!,
      titleSmallEmphasized: TextStyle.lerp(
        a?.titleSmallEmphasized,
        b?.titleSmallEmphasized,
        t,
      )!,
      bodyLargeEmphasized: TextStyle.lerp(
        a?.bodyLargeEmphasized,
        b?.bodyLargeEmphasized,
        t,
      )!,
      bodyMediumEmphasized: TextStyle.lerp(
        a?.bodyMediumEmphasized,
        b?.bodyMediumEmphasized,
        t,
      )!,
      bodySmallEmphasized: TextStyle.lerp(
        a?.bodySmallEmphasized,
        b?.bodySmallEmphasized,
        t,
      )!,
      labelLargeEmphasized: TextStyle.lerp(
        a?.labelLargeEmphasized,
        b?.labelLargeEmphasized,
        t,
      )!,
      labelMediumEmphasized: TextStyle.lerp(
        a?.labelMediumEmphasized,
        b?.labelMediumEmphasized,
        t,
      )!,
      labelSmallEmphasized: TextStyle.lerp(
        a?.labelSmallEmphasized,
        b?.labelSmallEmphasized,
        t,
      )!,
    );
  }

  static TextTheme of(BuildContext context) {
    final result = Theme.of(context).textTheme;
    if (result is TextTheme) return result;
    if (result is TextThemeDelta) {
      return TextTheme(
        displayLarge: result.displayLarge ?? const TextStyle(),
        displayMedium: result.displayMedium ?? const TextStyle(),
        displaySmall: result.displaySmall ?? const TextStyle(),
        headlineLarge: result.headlineLarge ?? const TextStyle(),
        headlineMedium: result.headlineMedium ?? const TextStyle(),
        headlineSmall: result.headlineSmall ?? const TextStyle(),
        titleLarge: result.titleLarge ?? const TextStyle(),
        titleMedium: result.titleMedium ?? const TextStyle(),
        titleSmall: result.titleSmall ?? const TextStyle(),
        bodyLarge: result.bodyLarge ?? const TextStyle(),
        bodyMedium: result.bodyMedium ?? const TextStyle(),
        bodySmall: result.bodySmall ?? const TextStyle(),
        labelLarge: result.labelLarge ?? const TextStyle(),
        labelMedium: result.labelMedium ?? const TextStyle(),
        labelSmall: result.labelSmall ?? const TextStyle(),
        displayLargeEmphasized:
            result.displayLargeEmphasized ?? const TextStyle(),
        displayMediumEmphasized:
            result.displayMediumEmphasized ?? const TextStyle(),
        displaySmallEmphasized:
            result.displaySmallEmphasized ?? const TextStyle(),
        headlineLargeEmphasized:
            result.headlineLargeEmphasized ?? const TextStyle(),
        headlineMediumEmphasized:
            result.headlineMediumEmphasized ?? const TextStyle(),
        headlineSmallEmphasized:
            result.headlineSmallEmphasized ?? const TextStyle(),
        titleLargeEmphasized: result.titleLargeEmphasized ?? const TextStyle(),
        titleMediumEmphasized:
            result.titleMediumEmphasized ?? const TextStyle(),
        titleSmallEmphasized: result.titleSmallEmphasized ?? const TextStyle(),
        bodyLargeEmphasized: result.bodyLargeEmphasized ?? const TextStyle(),
        bodyMediumEmphasized: result.bodyMediumEmphasized ?? const TextStyle(),
        bodySmallEmphasized: result.bodySmallEmphasized ?? const TextStyle(),
        labelLargeEmphasized: result.labelLargeEmphasized ?? const TextStyle(),
        labelMediumEmphasized:
            result.labelMediumEmphasized ?? const TextStyle(),
        labelSmallEmphasized: result.labelSmallEmphasized ?? const TextStyle(),
      );
    }
    return TextTheme(
      displayLarge: result.displayLarge ?? const TextStyle(),
      displayMedium: result.displayMedium ?? const TextStyle(),
      displaySmall: result.displaySmall ?? const TextStyle(),
      headlineLarge: result.headlineLarge ?? const TextStyle(),
      headlineMedium: result.headlineMedium ?? const TextStyle(),
      headlineSmall: result.headlineSmall ?? const TextStyle(),
      titleLarge: result.titleLarge ?? const TextStyle(),
      titleMedium: result.titleMedium ?? const TextStyle(),
      titleSmall: result.titleSmall ?? const TextStyle(),
      bodyLarge: result.bodyLarge ?? const TextStyle(),
      bodyMedium: result.bodyMedium ?? const TextStyle(),
      bodySmall: result.bodySmall ?? const TextStyle(),
      labelLarge: result.labelLarge ?? const TextStyle(),
      labelMedium: result.labelMedium ?? const TextStyle(),
      labelSmall: result.labelSmall ?? const TextStyle(),
      displayLargeEmphasized: const TextStyle(),
      displayMediumEmphasized: const TextStyle(),
      displaySmallEmphasized: const TextStyle(),
      headlineLargeEmphasized: const TextStyle(),
      headlineMediumEmphasized: const TextStyle(),
      headlineSmallEmphasized: const TextStyle(),
      titleLargeEmphasized: const TextStyle(),
      titleMediumEmphasized: const TextStyle(),
      titleSmallEmphasized: const TextStyle(),
      bodyLargeEmphasized: const TextStyle(),
      bodyMediumEmphasized: const TextStyle(),
      bodySmallEmphasized: const TextStyle(),
      labelLargeEmphasized: const TextStyle(),
      labelMediumEmphasized: const TextStyle(),
      labelSmallEmphasized: const TextStyle(),
    );
  }
}

final class const _TextTheme({
  @override required final TextStyle displayLarge,
  @override required final TextStyle displayMedium,
  @override required final TextStyle displaySmall,
  @override required final TextStyle headlineLarge,
  @override required final TextStyle headlineMedium,
  @override required final TextStyle headlineSmall,
  @override required final TextStyle titleLarge,
  @override required final TextStyle titleMedium,
  @override required final TextStyle titleSmall,
  @override required final TextStyle bodyLarge,
  @override required final TextStyle bodyMedium,
  @override required final TextStyle bodySmall,
  @override required final TextStyle labelLarge,
  @override required final TextStyle labelMedium,
  @override required final TextStyle labelSmall,
  @override required final TextStyle displayLargeEmphasized,
  @override required final TextStyle displayMediumEmphasized,
  @override required final TextStyle displaySmallEmphasized,
  @override required final TextStyle headlineLargeEmphasized,
  @override required final TextStyle headlineMediumEmphasized,
  @override required final TextStyle headlineSmallEmphasized,
  @override required final TextStyle titleLargeEmphasized,
  @override required final TextStyle titleMediumEmphasized,
  @override required final TextStyle titleSmallEmphasized,
  @override required final TextStyle bodyLargeEmphasized,
  @override required final TextStyle bodyMediumEmphasized,
  @override required final TextStyle bodySmallEmphasized,
  @override required final TextStyle labelLargeEmphasized,
  @override required final TextStyle labelMediumEmphasized,
  @override required final TextStyle labelSmallEmphasized,
}) extends TextTheme {
  this : super._();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _TextTheme &&
          displayLarge == other.displayLarge &&
          displayMedium == other.displayMedium &&
          displaySmall == other.displaySmall &&
          headlineLarge == other.headlineLarge &&
          headlineMedium == other.headlineMedium &&
          headlineSmall == other.headlineSmall &&
          titleLarge == other.titleLarge &&
          titleMedium == other.titleMedium &&
          titleSmall == other.titleSmall &&
          bodyLarge == other.bodyLarge &&
          bodyMedium == other.bodyMedium &&
          bodySmall == other.bodySmall &&
          labelLarge == other.labelLarge &&
          labelMedium == other.labelMedium &&
          labelSmall == other.labelSmall &&
          displayLargeEmphasized == other.displayLargeEmphasized &&
          displayMediumEmphasized == other.displayMediumEmphasized &&
          displaySmallEmphasized == other.displaySmallEmphasized &&
          headlineLargeEmphasized == other.headlineLargeEmphasized &&
          headlineMediumEmphasized == other.headlineMediumEmphasized &&
          headlineSmallEmphasized == other.headlineSmallEmphasized &&
          titleLargeEmphasized == other.titleLargeEmphasized &&
          titleMediumEmphasized == other.titleMediumEmphasized &&
          titleSmallEmphasized == other.titleSmallEmphasized &&
          bodyLargeEmphasized == other.bodyLargeEmphasized &&
          bodyMediumEmphasized == other.bodyMediumEmphasized &&
          bodySmallEmphasized == other.bodySmallEmphasized &&
          labelLargeEmphasized == other.labelLargeEmphasized &&
          labelMediumEmphasized == other.labelMediumEmphasized &&
          labelSmallEmphasized == other.labelSmallEmphasized;

  @override
  int get hashCode => Object.hash(
    Object.hash(
      displayLarge,
      displayMedium,
      displaySmall,
      headlineLarge,
      headlineMedium,
      headlineSmall,
      titleLarge,
      titleMedium,
      titleSmall,
      bodyLarge,
      bodyMedium,
      bodySmall,
      labelLarge,
      labelMedium,
      labelSmall,
      displayLargeEmphasized,
      displayMediumEmphasized,
      displaySmallEmphasized,
      headlineLargeEmphasized,
      headlineMediumEmphasized,
    ),
    headlineSmallEmphasized,
    titleLargeEmphasized,
    titleMediumEmphasized,
    titleSmallEmphasized,
    bodyLargeEmphasized,
    bodyMediumEmphasized,
    bodySmallEmphasized,
    labelLargeEmphasized,
    labelMediumEmphasized,
    labelSmallEmphasized,
  );
}
