// ignore_for_file: deprecated_member_use

import 'package:app/flutter.dart';
import 'package:material_ui/material_ui.dart' as flutter;

typedef BaselineColorScheme = flutter.ColorScheme;

@immutable
abstract class const ColorScheme() with Diagnosticable {
  const factory values({
    required Color background,
    required Color onBackground,
    required Color surface,
    required Color surfaceDim,
    required Color surfaceBright,
    required Color surfaceContainerLowest,
    required Color surfaceContainerLow,
    required Color surfaceContainer,
    required Color surfaceContainerHigh,
    required Color surfaceContainerHighest,
    required Color onSurface,
    required Color surfaceVariant,
    required Color onSurfaceVariant,
    required Color outline,
    required Color outlineVariant,
    required Color inverseSurface,
    required Color inverseOnSurface,
    required Color shadow,
    required Color scrim,
    required Color surfaceTint,
    required Color primary,
    required Color onPrimary,
    required Color primaryContainer,
    required Color onPrimaryContainer,
    required Color primaryFixed,
    required Color primaryFixedDim,
    required Color onPrimaryFixed,
    required Color onPrimaryFixedVariant,
    required Color inversePrimary,
    required Color secondary,
    required Color onSecondary,
    required Color secondaryContainer,
    required Color onSecondaryContainer,
    required Color secondaryFixed,
    required Color secondaryFixedDim,
    required Color onSecondaryFixed,
    required Color onSecondaryFixedVariant,
    required Color tertiary,
    required Color onTertiary,
    required Color tertiaryContainer,
    required Color onTertiaryContainer,
    required Color tertiaryFixed,
    required Color tertiaryFixedDim,
    required Color onTertiaryFixed,
    required Color onTertiaryFixedVariant,
    required Color error,
    required Color onError,
    required Color errorContainer,
    required Color onErrorContainer,
  }) = _ColorScheme;

  const factory fromBaseline(BaselineColorScheme baselineColorScheme) =
      _ColorSchemeFromBaseline;

  factory fromDynamicScheme(DynamicScheme scheme) => .values(
    background: Color(scheme.background),
    onBackground: Color(scheme.onBackground),
    surface: Color(scheme.surface),
    surfaceDim: Color(scheme.surfaceDim),
    surfaceBright: Color(scheme.surfaceBright),
    surfaceContainerLowest: Color(scheme.surfaceContainerLowest),
    surfaceContainerLow: Color(scheme.surfaceContainerLow),
    surfaceContainer: Color(scheme.surfaceContainer),
    surfaceContainerHigh: Color(scheme.surfaceContainerHigh),
    surfaceContainerHighest: Color(scheme.surfaceContainerHighest),
    onSurface: Color(scheme.onSurface),
    surfaceVariant: Color(scheme.surfaceVariant),
    onSurfaceVariant: Color(scheme.onSurfaceVariant),
    outline: Color(scheme.outline),
    outlineVariant: Color(scheme.outlineVariant),
    inverseSurface: Color(scheme.inverseSurface),
    inverseOnSurface: Color(scheme.inverseOnSurface),
    shadow: Color(scheme.shadow),
    scrim: Color(scheme.scrim),
    surfaceTint: Color(scheme.surfaceTint),
    primary: Color(scheme.primary),
    onPrimary: Color(scheme.onPrimary),
    primaryContainer: Color(scheme.primaryContainer),
    onPrimaryContainer: Color(scheme.onPrimaryContainer),
    primaryFixed: Color(scheme.primaryFixed),
    primaryFixedDim: Color(scheme.primaryFixedDim),
    onPrimaryFixed: Color(scheme.onPrimaryFixed),
    onPrimaryFixedVariant: Color(scheme.onPrimaryFixedVariant),
    inversePrimary: Color(scheme.inversePrimary),
    secondary: Color(scheme.secondary),
    onSecondary: Color(scheme.onSecondary),
    secondaryContainer: Color(scheme.secondaryContainer),
    onSecondaryContainer: Color(scheme.onSecondaryContainer),
    secondaryFixed: Color(scheme.secondaryFixed),
    secondaryFixedDim: Color(scheme.secondaryFixedDim),
    onSecondaryFixed: Color(scheme.onSecondaryFixed),
    onSecondaryFixedVariant: Color(scheme.onSecondaryFixedVariant),
    tertiary: Color(scheme.tertiary),
    onTertiary: Color(scheme.onTertiary),
    tertiaryContainer: Color(scheme.tertiaryContainer),
    onTertiaryContainer: Color(scheme.onTertiaryContainer),
    tertiaryFixed: Color(scheme.tertiaryFixed),
    tertiaryFixedDim: Color(scheme.tertiaryFixedDim),
    onTertiaryFixed: Color(scheme.onTertiaryFixed),
    onTertiaryFixedVariant: Color(scheme.onTertiaryFixedVariant),
    error: Color(scheme.error),
    onError: Color(scheme.onError),
    errorContainer: Color(scheme.errorContainer),
    onErrorContainer: Color(scheme.onErrorContainer),
  );

  // Color get primaryPaletteKeyColor; SEED

  // Color get secondaryPaletteKeyColor; SEED

  // Color get tertiaryPaletteKeyColor; SEED

  // Color get neutralPaletteKeyColor; SEED

  // Color get neutralVariantPaletteKeyColor; SEED

  // Color get errorPaletteKeyColor; SEED

  /// `md.sys.color.background`
  Color get background;

  /// `md.sys.color.on-background`
  Color get onBackground;

  /// `md.sys.color.surface`
  Color get surface;

  /// `md.sys.color.surface-dim`
  Color get surfaceDim;

  /// `md.sys.color.surface-bright`
  Color get surfaceBright;

  /// `md.sys.color.surface-container-lowest`
  Color get surfaceContainerLowest;

  /// `md.sys.color.surface-container-low`
  Color get surfaceContainerLow;

  /// `md.sys.color.surface-container`
  Color get surfaceContainer;

  /// `md.sys.color.surface-container-high`
  Color get surfaceContainerHigh;

  /// `md.sys.color.surface-container-highest`
  Color get surfaceContainerHighest;

  /// `md.sys.color.on-surface`
  Color get onSurface;

  /// `md.sys.color.surface-variant`
  Color get surfaceVariant;

  /// `md.sys.color.on-surface-variant`
  Color get onSurfaceVariant;

  /// `md.sys.color.outline`
  Color get outline;

  /// `md.sys.color.outline-variant`
  Color get outlineVariant;

  /// `md.sys.color.inverse-surface`
  Color get inverseSurface;

  /// `md.sys.color.inverse-on-surface`
  Color get inverseOnSurface;

  /// `md.sys.color.shadow`
  Color get shadow;

  /// `md.sys.color.scrim`
  Color get scrim;

  /// `md.sys.color.surface-tint`
  Color get surfaceTint;

  /// `md.sys.color.primary`
  Color get primary;

  // Color get primaryDim; WATCH

  /// `md.sys.color.on-primary`
  Color get onPrimary;

  /// `md.sys.color.primary-container`
  Color get primaryContainer;

  /// `md.sys.color.on-primary-container`
  Color get onPrimaryContainer;

  /// `md.sys.color.primary-fixed`
  Color get primaryFixed;

  /// `md.sys.color.primary-fixed-dim`
  Color get primaryFixedDim;

  /// `md.sys.color.on-primary-fixed`
  Color get onPrimaryFixed;

  /// `md.sys.color.on-primary-fixed-variant`
  Color get onPrimaryFixedVariant;

  /// `md.sys.color.inverse-primary`
  Color get inversePrimary;

  /// `md.sys.color.secondary`
  Color get secondary;

  // Color get secondaryDim; WATCH

  /// `md.sys.color.on-secondary`
  Color get onSecondary;

  /// `md.sys.color.secondary-container`
  Color get secondaryContainer;

  /// `md.sys.color.on-secondary-container`
  Color get onSecondaryContainer;

  /// `md.sys.color.secondary-fixed`
  Color get secondaryFixed;

  /// `md.sys.color.secondary-fixed-dim`
  Color get secondaryFixedDim;

  /// `md.sys.color.on-secondary-fixed`
  Color get onSecondaryFixed;

  /// `md.sys.color.on-secondary-fixed-variant`
  Color get onSecondaryFixedVariant;

  /// `md.sys.color.tertiary`
  Color get tertiary;

  // Color get tertiaryDim; WATCH

  /// `md.sys.color.on-tertiary`
  Color get onTertiary;

  /// `md.sys.color.tertiary-container`
  Color get tertiaryContainer;

  /// `md.sys.color.on-tertiary-container`
  Color get onTertiaryContainer;

  /// `md.sys.color.tertiary-fixed`
  Color get tertiaryFixed;

  /// `md.sys.color.tertiary-fixed-dim`
  Color get tertiaryFixedDim;

  /// `md.sys.color.on-tertiary-fixed`
  Color get onTertiaryFixed;

  /// `md.sys.color.on-tertiary-fixed-variant`
  Color get onTertiaryFixedVariant;

  /// `md.sys.color.error`
  Color get error;

  // Color get errorDim; WATCH

  /// `md.sys.color.on-error`
  Color get onError;

  /// `md.sys.color.error-container`
  Color get errorContainer;

  /// `md.sys.color.on-error-container`
  Color get onErrorContainer;

  // Color get controlActivated; ANDROID

  // Color get controlNormal; ANDROID

  // Color get controlHighlight; ANDROID

  // Color get textPrimaryInverse; ANDROID

  // Color get textSecondaryAndTertiaryInverse; ANDROID

  // Color get textPrimaryInverseDisableOnly; ANDROID

  // Color get textSecondaryAndTertiaryInverseDisabled; ANDROID

  // Color get textHintInverse; ANDROID

  ColorScheme copyWith({
    Color? background,
    Color? onBackground,
    Color? surface,
    Color? surfaceDim,
    Color? surfaceBright,
    Color? surfaceContainerLowest,
    Color? surfaceContainerLow,
    Color? surfaceContainer,
    Color? surfaceContainerHigh,
    Color? surfaceContainerHighest,
    Color? onSurface,
    Color? surfaceVariant,
    Color? onSurfaceVariant,
    Color? outline,
    Color? outlineVariant,
    Color? inverseSurface,
    Color? inverseOnSurface,
    Color? shadow,
    Color? scrim,
    Color? surfaceTint,
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? primaryFixed,
    Color? primaryFixedDim,
    Color? onPrimaryFixed,
    Color? onPrimaryFixedVariant,
    Color? inversePrimary,
    Color? secondary,
    Color? onSecondary,
    Color? secondaryContainer,
    Color? onSecondaryContainer,
    Color? secondaryFixed,
    Color? secondaryFixedDim,
    Color? onSecondaryFixed,
    Color? onSecondaryFixedVariant,
    Color? tertiary,
    Color? onTertiary,
    Color? tertiaryContainer,
    Color? onTertiaryContainer,
    Color? tertiaryFixed,
    Color? tertiaryFixedDim,
    Color? onTertiaryFixed,
    Color? onTertiaryFixedVariant,
    Color? error,
    Color? onError,
    Color? errorContainer,
    Color? onErrorContainer,
  }) => .values(
    background: background ?? this.background,
    onBackground: onBackground ?? this.onBackground,
    surface: surface ?? this.surface,
    surfaceDim: surfaceDim ?? this.surfaceDim,
    surfaceBright: surfaceBright ?? this.surfaceBright,
    surfaceContainerLowest:
        surfaceContainerLowest ?? this.surfaceContainerLowest,
    surfaceContainerLow: surfaceContainerLow ?? this.surfaceContainerLow,
    surfaceContainer: surfaceContainer ?? this.surfaceContainer,
    surfaceContainerHigh: surfaceContainerHigh ?? this.surfaceContainerHigh,
    surfaceContainerHighest:
        surfaceContainerHighest ?? this.surfaceContainerHighest,
    onSurface: onSurface ?? this.onSurface,
    surfaceVariant: surfaceVariant ?? this.surfaceVariant,
    onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
    outline: outline ?? this.outline,
    outlineVariant: outlineVariant ?? this.outlineVariant,
    inverseSurface: inverseSurface ?? this.inverseSurface,
    inverseOnSurface: inverseOnSurface ?? this.inverseOnSurface,
    shadow: shadow ?? this.shadow,
    scrim: scrim ?? this.scrim,
    surfaceTint: surfaceTint ?? this.surfaceTint,
    primary: primary ?? this.primary,
    onPrimary: onPrimary ?? this.onPrimary,
    primaryContainer: primaryContainer ?? this.primaryContainer,
    onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
    primaryFixed: primaryFixed ?? this.primaryFixed,
    primaryFixedDim: primaryFixedDim ?? this.primaryFixedDim,
    onPrimaryFixed: onPrimaryFixed ?? this.onPrimaryFixed,
    onPrimaryFixedVariant: onPrimaryFixedVariant ?? this.onPrimaryFixedVariant,
    inversePrimary: inversePrimary ?? this.inversePrimary,
    secondary: secondary ?? this.secondary,
    onSecondary: onSecondary ?? this.onSecondary,
    secondaryContainer: secondaryContainer ?? this.secondaryContainer,
    onSecondaryContainer: onSecondaryContainer ?? this.onSecondaryContainer,
    secondaryFixed: secondaryFixed ?? this.secondaryFixed,
    secondaryFixedDim: secondaryFixedDim ?? this.secondaryFixedDim,
    onSecondaryFixed: onSecondaryFixed ?? this.onSecondaryFixed,
    onSecondaryFixedVariant:
        onSecondaryFixedVariant ?? this.onSecondaryFixedVariant,
    tertiary: tertiary ?? this.tertiary,
    onTertiary: onTertiary ?? this.onTertiary,
    tertiaryContainer: tertiaryContainer ?? this.tertiaryContainer,
    onTertiaryContainer: onTertiaryContainer ?? this.onTertiaryContainer,
    tertiaryFixed: tertiaryFixed ?? this.tertiaryFixed,
    tertiaryFixedDim: tertiaryFixedDim ?? this.tertiaryFixedDim,
    onTertiaryFixed: onTertiaryFixed ?? this.onTertiaryFixed,
    onTertiaryFixedVariant:
        onTertiaryFixedVariant ?? this.onTertiaryFixedVariant,
    error: error ?? this.error,
    onError: onError ?? this.onError,
    errorContainer: errorContainer ?? this.errorContainer,
    onErrorContainer: onErrorContainer ?? this.onErrorContainer,
  );

  BaselineColorScheme toBaseline() => BaselineColorScheme(
    brightness: ThemeData.estimateBrightnessForColor(surface),
    background: background,
    onBackground: onBackground,
    surface: surface,
    surfaceDim: surfaceDim,
    surfaceBright: surfaceBright,
    surfaceContainerLowest: surfaceContainerLowest,
    surfaceContainerLow: surfaceContainerLow,
    surfaceContainer: surfaceContainer,
    surfaceContainerHigh: surfaceContainerHigh,
    surfaceContainerHighest: surfaceContainerHighest,
    onSurface: onSurface,
    surfaceVariant: surfaceVariant,
    onSurfaceVariant: onSurfaceVariant,
    outline: outline,
    outlineVariant: outlineVariant,
    inverseSurface: inverseSurface,
    onInverseSurface: inverseOnSurface,
    shadow: shadow,
    scrim: scrim,
    surfaceTint: surfaceTint,
    primary: primary,
    onPrimary: onPrimary,
    primaryContainer: primaryContainer,
    onPrimaryContainer: onPrimaryContainer,
    primaryFixed: primaryFixed,
    primaryFixedDim: primaryFixedDim,
    onPrimaryFixed: onPrimaryFixed,
    onPrimaryFixedVariant: onPrimaryFixedVariant,
    inversePrimary: inversePrimary,
    secondary: secondary,
    onSecondary: onSecondary,
    secondaryContainer: secondaryContainer,
    onSecondaryContainer: onSecondaryContainer,
    secondaryFixed: secondaryFixed,
    secondaryFixedDim: secondaryFixedDim,
    onSecondaryFixed: onSecondaryFixed,
    onSecondaryFixedVariant: onSecondaryFixedVariant,
    tertiary: tertiary,
    onTertiary: onTertiary,
    tertiaryContainer: tertiaryContainer,
    onTertiaryContainer: onTertiaryContainer,
    tertiaryFixed: tertiaryFixed,
    tertiaryFixedDim: tertiaryFixedDim,
    onTertiaryFixed: onTertiaryFixed,
    onTertiaryFixedVariant: onTertiaryFixedVariant,
    error: error,
    onError: onError,
    errorContainer: errorContainer,
    onErrorContainer: onErrorContainer,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty("background", background))
      ..add(ColorProperty("onBackground", onBackground))
      ..add(ColorProperty("surface", surface))
      ..add(ColorProperty("surfaceDim", surfaceDim))
      ..add(ColorProperty("surfaceBright", surfaceBright))
      ..add(ColorProperty("surfaceContainerLowest", surfaceContainerLowest))
      ..add(ColorProperty("surfaceContainerLow", surfaceContainerLow))
      ..add(ColorProperty("surfaceContainer", surfaceContainer))
      ..add(ColorProperty("surfaceContainerHigh", surfaceContainerHigh))
      ..add(ColorProperty("surfaceContainerHighest", surfaceContainerHighest))
      ..add(ColorProperty("onSurface", onSurface))
      ..add(ColorProperty("surfaceVariant", surfaceVariant))
      ..add(ColorProperty("onSurfaceVariant", onSurfaceVariant))
      ..add(ColorProperty("outline", outline))
      ..add(ColorProperty("outlineVariant", outlineVariant))
      ..add(ColorProperty("inverseSurface", inverseSurface))
      ..add(ColorProperty("inverseOnSurface", inverseOnSurface))
      ..add(ColorProperty("shadow", shadow))
      ..add(ColorProperty("scrim", scrim))
      ..add(ColorProperty("surfaceTint", surfaceTint))
      ..add(ColorProperty("primary", primary))
      ..add(ColorProperty("onPrimary", onPrimary))
      ..add(ColorProperty("primaryContainer", primaryContainer))
      ..add(ColorProperty("onPrimaryContainer", onPrimaryContainer))
      ..add(ColorProperty("primaryFixed", primaryFixed))
      ..add(ColorProperty("primaryFixedDim", primaryFixedDim))
      ..add(ColorProperty("onPrimaryFixed", onPrimaryFixed))
      ..add(ColorProperty("onPrimaryFixedVariant", onPrimaryFixedVariant))
      ..add(ColorProperty("inversePrimary", inversePrimary))
      ..add(ColorProperty("secondary", secondary))
      ..add(ColorProperty("onSecondary", onSecondary))
      ..add(ColorProperty("secondaryContainer", secondaryContainer))
      ..add(ColorProperty("onSecondaryContainer", onSecondaryContainer))
      ..add(ColorProperty("secondaryFixed", secondaryFixed))
      ..add(ColorProperty("secondaryFixedDim", secondaryFixedDim))
      ..add(ColorProperty("onSecondaryFixed", onSecondaryFixed))
      ..add(ColorProperty("onSecondaryFixedVariant", onSecondaryFixedVariant))
      ..add(ColorProperty("tertiary", tertiary))
      ..add(ColorProperty("onTertiary", onTertiary))
      ..add(ColorProperty("tertiaryContainer", tertiaryContainer))
      ..add(ColorProperty("onTertiaryContainer", onTertiaryContainer))
      ..add(ColorProperty("tertiaryFixed", tertiaryFixed))
      ..add(ColorProperty("tertiaryFixedDim", tertiaryFixedDim))
      ..add(ColorProperty("onTertiaryFixed", onTertiaryFixed))
      ..add(ColorProperty("onTertiaryFixedVariant", onTertiaryFixedVariant))
      ..add(ColorProperty("error", error))
      ..add(ColorProperty("onError", onError))
      ..add(ColorProperty("errorContainer", errorContainer))
      ..add(ColorProperty("onErrorContainer", onErrorContainer));
  }

  // static ColorScheme? maybeOf(BuildContext context) => context
  //     .dependOnInheritedWidgetOfExactType<DefaultColorScheme>()
  //     ?.colorScheme ;

  static ColorScheme of(BuildContext context) {
    final colorScheme = context
        .dependOnInheritedWidgetOfExactType<DefaultColorScheme>()
        ?.colorScheme;
    if (colorScheme != null) return colorScheme;
    final baselineColorScheme = BaselineColorScheme.of(context);
    return .fromBaseline(baselineColorScheme);
  }
}

final class const _ColorScheme({
  @override required final Color background,
  @override required final Color onBackground,
  @override required final Color surface,
  @override required final Color surfaceDim,
  @override required final Color surfaceBright,
  @override required final Color surfaceContainerLowest,
  @override required final Color surfaceContainerLow,
  @override required final Color surfaceContainer,
  @override required final Color surfaceContainerHigh,
  @override required final Color surfaceContainerHighest,
  @override required final Color onSurface,
  @override required final Color surfaceVariant,
  @override required final Color onSurfaceVariant,
  @override required final Color outline,
  @override required final Color outlineVariant,
  @override required final Color inverseSurface,
  @override required final Color inverseOnSurface,
  @override required final Color shadow,
  @override required final Color scrim,
  @override required final Color surfaceTint,
  @override required final Color primary,
  @override required final Color onPrimary,
  @override required final Color primaryContainer,
  @override required final Color onPrimaryContainer,
  @override required final Color primaryFixed,
  @override required final Color primaryFixedDim,
  @override required final Color onPrimaryFixed,
  @override required final Color onPrimaryFixedVariant,
  @override required final Color inversePrimary,
  @override required final Color secondary,
  @override required final Color onSecondary,
  @override required final Color secondaryContainer,
  @override required final Color onSecondaryContainer,
  @override required final Color secondaryFixed,
  @override required final Color secondaryFixedDim,
  @override required final Color onSecondaryFixed,
  @override required final Color onSecondaryFixedVariant,
  @override required final Color tertiary,
  @override required final Color onTertiary,
  @override required final Color tertiaryContainer,
  @override required final Color onTertiaryContainer,
  @override required final Color tertiaryFixed,
  @override required final Color tertiaryFixedDim,
  @override required final Color onTertiaryFixed,
  @override required final Color onTertiaryFixedVariant,
  @override required final Color error,
  @override required final Color onError,
  @override required final Color errorContainer,
  @override required final Color onErrorContainer,
}) extends ColorScheme {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _ColorScheme &&
          background == other.background &&
          onBackground == other.onBackground &&
          surface == other.surface &&
          surfaceDim == other.surfaceDim &&
          surfaceBright == other.surfaceBright &&
          surfaceContainerLowest == other.surfaceContainerLowest &&
          surfaceContainerLow == other.surfaceContainerLow &&
          surfaceContainer == other.surfaceContainer &&
          surfaceContainerHigh == other.surfaceContainerHigh &&
          surfaceContainerHighest == other.surfaceContainerHighest &&
          onSurface == other.onSurface &&
          surfaceVariant == other.surfaceVariant &&
          onSurfaceVariant == other.onSurfaceVariant &&
          outline == other.outline &&
          outlineVariant == other.outlineVariant &&
          inverseSurface == other.inverseSurface &&
          inverseOnSurface == other.inverseOnSurface &&
          shadow == other.shadow &&
          scrim == other.scrim &&
          surfaceTint == other.surfaceTint &&
          primary == other.primary &&
          onPrimary == other.onPrimary &&
          primaryContainer == other.primaryContainer &&
          onPrimaryContainer == other.onPrimaryContainer &&
          primaryFixed == other.primaryFixed &&
          primaryFixedDim == other.primaryFixedDim &&
          onPrimaryFixed == other.onPrimaryFixed &&
          onPrimaryFixedVariant == other.onPrimaryFixedVariant &&
          inversePrimary == other.inversePrimary &&
          secondary == other.secondary &&
          onSecondary == other.onSecondary &&
          secondaryContainer == other.secondaryContainer &&
          onSecondaryContainer == other.onSecondaryContainer &&
          secondaryFixed == other.secondaryFixed &&
          secondaryFixedDim == other.secondaryFixedDim &&
          onSecondaryFixed == other.onSecondaryFixed &&
          onSecondaryFixedVariant == other.onSecondaryFixedVariant &&
          tertiary == other.tertiary &&
          onTertiary == other.onTertiary &&
          tertiaryContainer == other.tertiaryContainer &&
          onTertiaryContainer == other.onTertiaryContainer &&
          tertiaryFixed == other.tertiaryFixed &&
          tertiaryFixedDim == other.tertiaryFixedDim &&
          onTertiaryFixed == other.onTertiaryFixed &&
          onTertiaryFixedVariant == other.onTertiaryFixedVariant &&
          error == other.error &&
          onError == other.onError &&
          errorContainer == other.errorContainer &&
          onErrorContainer == other.onErrorContainer;

  @override
  int get hashCode => Object.hash(
    Object.hash(
      Object.hash(
        background,
        onBackground,
        surface,
        surfaceDim,
        surfaceBright,
        surfaceContainerLowest,
        surfaceContainerLow,
        surfaceContainer,
        surfaceContainerHigh,
        surfaceContainerHighest,
        onSurface,
        surfaceVariant,
        onSurfaceVariant,
        outline,
        outlineVariant,
        inverseSurface,
        inverseOnSurface,
        shadow,
        scrim,
        surfaceTint,
      ),
      primary,
      onPrimary,
      primaryContainer,
      onPrimaryContainer,
      primaryFixed,
      primaryFixedDim,
      onPrimaryFixed,
      onPrimaryFixedVariant,
      inversePrimary,
      secondary,
      onSecondary,
      secondaryContainer,
      onSecondaryContainer,
      secondaryFixed,
      secondaryFixedDim,
      onSecondaryFixed,
      onSecondaryFixedVariant,
      tertiary,
      onTertiary,
    ),
    tertiaryContainer,
    onTertiaryContainer,
    tertiaryFixed,
    tertiaryFixedDim,
    onTertiaryFixed,
    onTertiaryFixedVariant,
    error,
    onError,
    errorContainer,
    onErrorContainer,
  );
}

final class const _ColorSchemeFromBaseline(
  final BaselineColorScheme _baselineColorScheme,
) extends ColorScheme {
  @override
  Color get background => _baselineColorScheme.background;

  @override
  Color get onBackground => _baselineColorScheme.onBackground;

  @override
  Color get surface => _baselineColorScheme.surface;

  @override
  Color get surfaceDim => _baselineColorScheme.surfaceDim;

  @override
  Color get surfaceBright => _baselineColorScheme.surfaceBright;

  @override
  Color get surfaceContainerLowest =>
      _baselineColorScheme.surfaceContainerLowest;

  @override
  Color get surfaceContainerLow => _baselineColorScheme.surfaceContainerLow;

  @override
  Color get surfaceContainer => _baselineColorScheme.surfaceContainer;

  @override
  Color get surfaceContainerHigh => _baselineColorScheme.surfaceContainerHigh;

  @override
  Color get surfaceContainerHighest =>
      _baselineColorScheme.surfaceContainerHighest;

  @override
  Color get onSurface => _baselineColorScheme.onSurface;

  @override
  Color get surfaceVariant => _baselineColorScheme.surfaceVariant;

  @override
  Color get onSurfaceVariant => _baselineColorScheme.onSurfaceVariant;

  @override
  Color get outline => _baselineColorScheme.outline;

  @override
  Color get outlineVariant => _baselineColorScheme.outlineVariant;

  @override
  Color get inverseSurface => _baselineColorScheme.inverseSurface;

  @override
  Color get inverseOnSurface => _baselineColorScheme.onInverseSurface;

  @override
  Color get shadow => _baselineColorScheme.shadow;

  @override
  Color get scrim => _baselineColorScheme.scrim;

  @override
  Color get surfaceTint => _baselineColorScheme.surfaceTint;

  @override
  Color get primary => _baselineColorScheme.primary;

  @override
  Color get onPrimary => _baselineColorScheme.onPrimary;

  @override
  Color get primaryContainer => _baselineColorScheme.primaryContainer;

  @override
  Color get onPrimaryContainer => _baselineColorScheme.onPrimaryContainer;

  @override
  Color get primaryFixed => _baselineColorScheme.primaryFixed;

  @override
  Color get primaryFixedDim => _baselineColorScheme.primaryFixedDim;

  @override
  Color get onPrimaryFixed => _baselineColorScheme.onPrimaryFixed;

  @override
  Color get onPrimaryFixedVariant => _baselineColorScheme.onPrimaryFixedVariant;

  @override
  Color get inversePrimary => _baselineColorScheme.inversePrimary;

  @override
  Color get secondary => _baselineColorScheme.secondary;

  @override
  Color get onSecondary => _baselineColorScheme.onSecondary;

  @override
  Color get secondaryContainer => _baselineColorScheme.secondaryContainer;

  @override
  Color get onSecondaryContainer => _baselineColorScheme.onSecondaryContainer;

  @override
  Color get secondaryFixed => _baselineColorScheme.secondaryFixed;

  @override
  Color get secondaryFixedDim => _baselineColorScheme.secondaryFixedDim;

  @override
  Color get onSecondaryFixed => _baselineColorScheme.onSecondaryFixed;

  @override
  Color get onSecondaryFixedVariant =>
      _baselineColorScheme.onSecondaryFixedVariant;

  @override
  Color get tertiary => _baselineColorScheme.tertiary;

  @override
  Color get onTertiary => _baselineColorScheme.onTertiary;

  @override
  Color get tertiaryContainer => _baselineColorScheme.tertiaryContainer;

  @override
  Color get onTertiaryContainer => _baselineColorScheme.onTertiaryContainer;

  @override
  Color get tertiaryFixed => _baselineColorScheme.tertiaryFixed;

  @override
  Color get tertiaryFixedDim => _baselineColorScheme.tertiaryFixedDim;

  @override
  Color get onTertiaryFixed => _baselineColorScheme.onTertiaryFixed;

  @override
  Color get onTertiaryFixedVariant =>
      _baselineColorScheme.onTertiaryFixedVariant;

  @override
  Color get error => _baselineColorScheme.error;

  @override
  Color get onError => _baselineColorScheme.onError;

  @override
  Color get errorContainer => _baselineColorScheme.errorContainer;

  @override
  Color get onErrorContainer => _baselineColorScheme.onErrorContainer;

  @override
  BaselineColorScheme toBaseline() => _baselineColorScheme;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _ColorSchemeFromBaseline &&
          _baselineColorScheme == other._baselineColorScheme;

  @override
  int get hashCode => _baselineColorScheme.hashCode;
}

// final class const _ColorSchemeToBaseline(final ColorScheme _colorScheme)
//     with Diagnosticable
//     implements BaselineColorScheme {
//   @override
//   Brightness get brightness => ThemeData.estimateBrightnessForColor(surface);

//   @override
//   Color get background => _colorScheme.background;

//   @override
//   Color get onBackground => _colorScheme.onBackground;

//   @override
//   Color get surface => _colorScheme.surface;

//   @override
//   Color get surfaceDim => _colorScheme.surfaceDim;

//   @override
//   Color get surfaceBright => _colorScheme.surfaceBright;

//   @override
//   Color get surfaceContainerLowest => _colorScheme.surfaceContainerLowest;

//   @override
//   Color get surfaceContainerLow => _colorScheme.surfaceContainerLow;

//   @override
//   Color get surfaceContainer => _colorScheme.surfaceContainer;

//   @override
//   Color get surfaceContainerHigh => _colorScheme.surfaceContainerHigh;

//   @override
//   Color get surfaceContainerHighest => _colorScheme.surfaceContainerHighest;

//   @override
//   Color get onSurface => _colorScheme.onSurface;

//   @override
//   Color get surfaceVariant => _colorScheme.surfaceVariant;

//   @override
//   Color get onSurfaceVariant => _colorScheme.onSurfaceVariant;

//   @override
//   Color get outline => _colorScheme.outline;

//   @override
//   Color get outlineVariant => _colorScheme.outlineVariant;

//   @override
//   Color get inverseSurface => _colorScheme.inverseSurface;

//   @override
//   Color get onInverseSurface => _colorScheme.inverseOnSurface;

//   @override
//   Color get shadow => _colorScheme.shadow;

//   @override
//   Color get scrim => _colorScheme.scrim;

//   @override
//   Color get surfaceTint => _colorScheme.surfaceTint;

//   @override
//   Color get primary => _colorScheme.primary;

//   @override
//   Color get onPrimary => _colorScheme.onPrimary;

//   @override
//   Color get primaryContainer => _colorScheme.primaryContainer;

//   @override
//   Color get onPrimaryContainer => _colorScheme.onPrimaryContainer;

//   @override
//   Color get primaryFixed => _colorScheme.primaryFixed;

//   @override
//   Color get primaryFixedDim => _colorScheme.primaryFixedDim;

//   @override
//   Color get onPrimaryFixed => _colorScheme.onPrimaryFixed;

//   @override
//   Color get onPrimaryFixedVariant => _colorScheme.onPrimaryFixedVariant;

//   @override
//   Color get inversePrimary => _colorScheme.inversePrimary;

//   @override
//   Color get secondary => _colorScheme.secondary;

//   @override
//   Color get onSecondary => _colorScheme.onSecondary;

//   @override
//   Color get secondaryContainer => _colorScheme.secondaryContainer;

//   @override
//   Color get onSecondaryContainer => _colorScheme.onSecondaryContainer;

//   @override
//   Color get secondaryFixed => _colorScheme.secondaryFixed;

//   @override
//   Color get secondaryFixedDim => _colorScheme.secondaryFixedDim;

//   @override
//   Color get onSecondaryFixed => _colorScheme.onSecondaryFixed;

//   @override
//   Color get onSecondaryFixedVariant => _colorScheme.onSecondaryFixedVariant;

//   @override
//   Color get tertiary => _colorScheme.tertiary;

//   @override
//   Color get onTertiary => _colorScheme.onTertiary;

//   @override
//   Color get tertiaryContainer => _colorScheme.tertiaryContainer;

//   @override
//   Color get onTertiaryContainer => _colorScheme.onTertiaryContainer;

//   @override
//   Color get tertiaryFixed => _colorScheme.tertiaryFixed;

//   @override
//   Color get tertiaryFixedDim => _colorScheme.tertiaryFixedDim;

//   @override
//   Color get onTertiaryFixed => _colorScheme.onTertiaryFixed;

//   @override
//   Color get onTertiaryFixedVariant => _colorScheme.onTertiaryFixedVariant;

//   @override
//   Color get error => _colorScheme.error;

//   @override
//   Color get onError => _colorScheme.onError;

//   @override
//   Color get errorContainer => _colorScheme.errorContainer;

//   @override
//   Color get onErrorContainer => _colorScheme.onErrorContainer;

//   @override
//   bool operator ==(Object other) =>
//       identical(this, other) ||
//       other is _ColorSchemeToBaseline && _colorScheme == other._colorScheme;

//   @override
//   int get hashCode => _colorScheme.hashCode;

//   @override
//   Base copyWith({Brightness? brightness, Color? primary, Color? onPrimary, Color? primaryContainer, Color? onPrimaryContainer, Color? primaryFixed, Color? primaryFixedDim, Color? onPrimaryFixed, Color? onPrimaryFixedVariant, Color? secondary, Color? onSecondary, Color? secondaryContainer, Color? onSecondaryContainer, Color? secondaryFixed, Color? secondaryFixedDim, Color? onSecondaryFixed, Color? onSecondaryFixedVariant, Color? tertiary, Color? onTertiary, Color? tertiaryContainer, Color? onTertiaryContainer, Color? tertiaryFixed, Color? tertiaryFixedDim, Color? onTertiaryFixed, Color? onTertiaryFixedVariant, Color? error, Color? onError, Color? errorContainer, Color? onErrorContainer, Color? surface, Color? onSurface, Color? surfaceDim, Color? surfaceBright, Color? surfaceContainerLowest, Color? surfaceContainerLow, Color? surfaceContainer, Color? surfaceContainerHigh, Color? surfaceContainerHighest, Color? onSurfaceVariant, Color? outline, Color? outlineVariant, Color? shadow, Color? scrim, Color? inverseSurface, Color? onInverseSurface, Color? inversePrimary, Color? surfaceTint, Color? background, Color? onBackground, Color? surfaceVariant}) {
//     // TODO: implement copyWith
//     throw UnimplementedError();
//   }
// }

class const DefaultColorScheme({
  super.key,
  required final ColorScheme colorScheme,
  required super.child,
}) extends InheritedTheme {
  @override
  bool updateShouldNotify(DefaultColorScheme oldWidget) =>
      colorScheme != oldWidget.colorScheme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      DefaultColorScheme(colorScheme: colorScheme, child: child);
}
