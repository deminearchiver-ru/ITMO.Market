import 'package:app/flutter.dart';

class const ChevronForwardIcon({
  super.key,

  /// The grade (granular stroke weight) for drawing the icon.
  ///
  /// Grade and [weight] both affect a symbol's stroke weight (thickness), but
  /// grade has a smaller impact on the size of the symbol.
  ///
  /// Grade is also available in some text fonts. One can match grade levels
  /// between text and symbols for a harmonious visual effect. For example, if
  /// the text font has a -25 grade value, the symbols can match it with a
  /// suitable value, say -25.
  ///
  /// Defaults to nearest [IconTheme]'s [IconThemeData.grade].
  ///
  /// See also:
  ///  * [weight], for controlling stroke weight in a less granular way.
  ///  * [opticalSize], for controlling optical size.
  ///  * https://fonts.google.com/knowledge/glossary/grade_axis
  final double? grade,

  /// The optical size for drawing the icon.
  ///
  /// For an icon to look the same at different sizes, the stroke weight
  /// (thickness) must change as the icon size scales. Optical size offers a way
  /// to automatically adjust the stroke weight as icon size changes.
  ///
  /// Defaults to nearest [IconTheme]'s [IconThemeData.opticalSize].
  ///
  /// See also:
  ///  * [weight], for controlling stroke weight.
  ///  * [grade], for controlling stroke weight in a more granular way.
  ///  * https://fonts.google.com/knowledge/glossary/optical_size_axis
  final double? opticalSize,

  /// The roundness for drawing the icon.
  final double? roundness,

  /// The stroke weight for drawing the icon.
  ///
  /// Defaults to nearest [IconTheme]'s [IconThemeData.weight].
  ///
  /// See also:
  ///  * [grade], for controlling stroke weight in a more granular way.
  ///  * [opticalSize], for controlling optical size.
  ///  * https://fonts.google.com/knowledge/glossary/weight_axis
  final double? weight,

  /// The size of the icon in logical pixels.
  ///
  /// Icons occupy a square with width and height equal to size.
  ///
  /// Defaults to the nearest [IconTheme]'s [IconThemeData.size].
  ///
  /// If this [Icon] is being placed inside an [IconButton], then use
  /// [IconButton.iconSize] instead, so that the [IconButton] can make the
  /// splash area the appropriate size as well. The [IconButton] uses an
  /// [IconTheme] to pass down the size to the [Icon].
  final double? size,

  /// The color to use when drawing the icon.
  ///
  /// Defaults to the nearest [IconTheme]'s [IconThemeData.color].
  ///
  /// The color (whether specified explicitly here or obtained from the
  /// [IconTheme]) will be further adjusted by the nearest [IconTheme]'s
  /// [IconThemeData.opacity].
  final Color? color,

  /// Whether to scale the size of this widget using the ambient [MediaQuery]'s [TextScaler].
  ///
  /// This is specially useful when you have an icon associated with a text, as
  /// scaling the text without scaling the icon would result in a confusing
  /// interface.
  ///
  /// Defaults to the nearest [IconTheme]'s
  /// [IconThemeData.applyTextScaling].
  final bool? applyTextScaling,

  /// Semantic label for the icon.
  ///
  /// Announced by assistive technologies (e.g TalkBack/VoiceOver).
  /// This label does not show in the UI.
  ///
  ///  * [SemanticsProperties.label], which is set to [semanticLabel] in the
  ///    underlying	 [Semantics] widget.
  final String? semanticLabel,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);

    var size = this.size ?? iconTheme.size;
    final applyTextScaling =
        this.applyTextScaling ?? iconTheme.applyTextScaling;
    size = applyTextScaling
        ? MediaQuery.textScalerOf(context).scale(size)
        : size;

    var color = this.color ?? iconTheme.color;
    final opacity = iconTheme.opacity;
    if (opacity != 1.0) {
      color = color.withValues(alpha: color.a * opacity);
    }

    final grade = this.grade ?? iconTheme.grade;
    final opticalSize = this.opticalSize ?? iconTheme.opticalSize;
    final roundness = this.roundness ?? iconTheme.roundness;
    final weight = this.weight ?? iconTheme.weight;

    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: Align.center(
            child: ChevronForwardIconPaint(
              grad: grade,
              opsz: opticalSize,
              rond: roundness,
              wght: weight,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}

/// A theme-independent paint primitive widget that renders the `chevron_forward` variable icon.
class const ChevronForwardIconPaint({
  super.key,

  /// The `GRAD` axis.
  final double grad = 0.0,

  /// The `opsz` axis.
  final double opsz = 24.0,

  /// The `ROND` axis.
  final double rond = 50.0,

  /// The `wght` axis.
  final double wght = 400.0,

  /// The icon color.
  required final Color color,
}) extends StatelessWidget {
  /// Creates a theme-independent `chevron_forward` variable icon paint primitive.
  this;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: ChevronForwardIconPainter(
      grad: grad,
      opsz: opsz,
      rond: rond,
      wght: wght,
      color: color,
    ),
    size: .infinite,
    isComplex: true,
    willChange: false,
  );
}

/// A [CustomPainter] that paints the `chevron_forward` variable icon.
@immutable
final class const ChevronForwardIconPainter({
  /// The `GRAD` axis.
  final double grad = 0.0,

  /// The `opsz` axis.
  final double opsz = 24.0,

  /// The `ROND` axis.
  final double rond = 50.0,

  /// The `wght` axis.
  final double wght = 400.0,

  /// The icon color.
  required final Color color,
}) extends CustomPainter {
  /// Creates a [CustomPainter] for the `chevron_forward` variable icon.
  this;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a <= 0.0 || size.isEmpty) return;

    final path = ChevronForwardIconPath.create(
      grad: grad,
      opsz: opsz,
      rond: rond,
      wght: wght,
    );
    final paint = Paint()
      ..style = .fill
      ..color = color;

    // Apply "contain" box fit by default.
    final shortestSide = size.shortestSide;
    canvas
      ..save()
      ..translate(
        (size.width - shortestSide) / 2.0,
        (size.height - shortestSide) / 2.0,
      )
      ..scale(shortestSide, shortestSide)
      ..drawPath(path, paint)
      ..restore();
  }

  @override
  bool shouldRepaint(ChevronForwardIconPainter oldDelegate) =>
      grad != oldDelegate.grad ||
      opsz != oldDelegate.opsz ||
      rond != oldDelegate.rond ||
      wght != oldDelegate.wght ||
      color != oldDelegate.color;
}

// dart format off
/// An extension type on [Path] representing the normalized `(0, 0, 1, 1)` vector outline of the `chevron_forward` variable icon.
extension type ChevronForwardIconPath._(Path _) implements Path {
  /// Creates a new normalized `(0, 0, 1, 1)` [Path] for the `chevron_forward` variable icon.
  factory create({
    /// The `GRAD` axis.
    double grad = 0.0,

    /// The `opsz` axis.
    double opsz = 24.0,

    /// The `ROND` axis.
    double rond = 50.0,

    /// The `wght` axis.
    double wght = 400.0,
  }) => ._(_buildPath(Path()..fillType = .nonZero, grad: grad, opsz: opsz, rond: rond, wght: wght));

  /// Resets and populates [path] in place with the normalized `(0, 0, 1, 1)` outline for the `chevron_forward` variable icon.
  static void update(
    Path path, {
    /// The `GRAD` axis.
    double grad = 0.0,

    /// The `opsz` axis.
    double opsz = 24.0,

    /// The `ROND` axis.
    double rond = 50.0,

    /// The `wght` axis.
    double wght = 400.0,
  }) {
    _buildPath(path..reset()..fillType = .nonZero, grad: grad, opsz: opsz, rond: rond, wght: wght);
  }

  static Path _buildPath(Path path, { required double grad, required double opsz, required double rond, required double wght }) {
    grad = _normalizeAxis(grad, -50.0, 0.0, 200.0);
    opsz = _normalizeAxis(opsz, 20.0, 24.0, 48.0);
    rond = _normalizeAxis(rond, 0.0, 50.0, 100.0);
    wght = _mapAvar(_normalizeAxis(wght, 100.0, 400.0, 700.0), _avarWght);
    if (rond >= 0.5) {
      final c = Float64List.fromList(_v0BaseCoords);
      if (grad < 0.0) { for (var i = 0; i < 38; i++) { c[i] -= grad * _v0T0Deltas[i]; } }
      if (grad > 0.0) { for (var i = 0; i < 38; i++) { c[i] += grad * _v0T1Deltas[i]; } }
      if (opsz < 0.0) { for (var i = 0; i < 38; i++) { c[i] -= opsz * _v0T2Deltas[i]; } }
      if (opsz > 0.0) { for (var i = 0; i < 38; i++) { c[i] += opsz * _v0T3Deltas[i]; } }
      if (wght < 0.0) { for (var i = 0; i < 38; i++) { c[i] -= wght * _v0T4Deltas[i]; } }
      if (wght > 0.0) { for (var i = 0; i < 38; i++) { c[i] += wght * _v0T5Deltas[i]; } }
      if (grad < 0.0 && opsz > 0.0) { final s = grad * opsz; for (var i = 0; i < 38; i++) { c[i] -= s * _v0T6Deltas[i]; } }
      if (grad > 0.0 && opsz > 0.0) { final s = grad * opsz; for (var i = 0; i < 38; i++) { c[i] += s * _v0T7Deltas[i]; } }
      if (grad < 0.0 && wght < 0.0) { final s = grad * wght; for (var i = 0; i < 38; i++) { c[i] += s * _v0T8Deltas[i]; } }
      if (grad > 0.0 && wght > 0.0) { final s = grad * wght; for (var i = 0; i < 38; i++) { c[i] += s * _v0T9Deltas[i]; } }
      if (opsz > 0.0 && wght < 0.0) { final s = opsz * wght; for (var i = 0; i < 38; i++) { c[i] -= s * _v0T10Deltas[i]; } }
      if (opsz > 0.0 && wght > 0.0) { final s = opsz * wght; for (var i = 0; i < 38; i++) { c[i] += s * _v0T11Deltas[i]; } }
      return path..moveTo(c[0], c[1])..lineTo(c[2], c[3])..quadraticBezierTo(c[4], c[5], (c[4] + c[6]) * 0.5, (c[5] + c[7]) * 0.5)..quadraticBezierTo(c[6], c[7], (c[6] + c[8]) * 0.5, (c[7] + c[9]) * 0.5)..quadraticBezierTo(c[8], c[9], (c[8] + c[10]) * 0.5, (c[9] + c[11]) * 0.5)..quadraticBezierTo(c[10], c[11], c[12], c[13])..lineTo(c[14], c[15])..quadraticBezierTo(c[16], c[17], (c[16] + c[18]) * 0.5, (c[17] + c[19]) * 0.5)..quadraticBezierTo(c[18], c[19], (c[18] + c[20]) * 0.5, (c[19] + c[21]) * 0.5)..quadraticBezierTo(c[20], c[21], (c[20] + c[22]) * 0.5, (c[21] + c[23]) * 0.5)..quadraticBezierTo(c[22], c[23], c[24], c[25])..lineTo(c[26], c[27])..quadraticBezierTo(c[28], c[29], (c[28] + c[30]) * 0.5, (c[29] + c[31]) * 0.5)..quadraticBezierTo(c[30], c[31], (c[30] + c[32]) * 0.5, (c[31] + c[33]) * 0.5)..quadraticBezierTo(c[32], c[33], (c[32] + c[34]) * 0.5, (c[33] + c[35]) * 0.5)..quadraticBezierTo(c[34], c[35], c[36], c[37])..close();
    }
    final c = Float64List.fromList(_v1BaseCoords);
    if (grad < 0.0) { c[0] -= grad * 0.004166666666667; c[2] -= grad * 0.010416666666667; c[3] -= grad * 0.00625; c[4] -= grad * 0.002083333333333; c[5] -= grad * 0.0125; c[6] += grad * 0.010416666666667; c[8] -= grad * 0.002083333333333; c[9] += grad * 0.0125; c[10] -= grad * 0.010416666666667; c[11] += grad * 0.00625; }
    if (grad > 0.0) { c[0] -= grad * 0.016666666666667; c[1] -= grad * 0.001041666666667; c[2] -= grad * 0.01875; c[3] -= grad * 0.003125; c[5] -= grad * 0.021875; c[6] += grad * 0.020833333333333; c[7] -= grad * 0.001041666666667; c[9] += grad * 0.019791666666667; c[10] -= grad * 0.01875; c[11] += grad * 0.001041666666667; }
    if (opsz < 0.0) { c[0] -= opsz * 0.01875; c[2] -= opsz * 0.013541666666667; c[3] += opsz * 0.005208333333333; c[4] -= opsz * 0.008333333333333; c[6] -= opsz * 0.008333333333333; c[8] -= opsz * 0.008333333333333; c[10] -= opsz * 0.013541666666667; c[11] -= opsz * 0.005208333333333; }
    if (opsz > 0.0) { c[0] += opsz * 0.027083333333333; c[1] -= opsz * 0.001041666666667; c[2] += opsz * 0.0125; c[3] -= opsz * 0.015625; c[4] -= opsz * 0.001041666666667; c[5] -= opsz * 0.002083333333333; c[7] -= opsz * 0.001041666666667; c[8] -= opsz * 0.001041666666667; c[10] += opsz * 0.0125; c[11] += opsz * 0.013541666666667; }
    if (wght < 0.0) { c[0] -= wght * 0.0375; c[2] -= wght * 0.0375; c[5] -= wght * 0.0375; c[6] += wght * 0.0375; c[9] += wght * 0.0375; c[10] -= wght * 0.0375; }
    if (wght > 0.0) { c[0] -= wght * 0.033333333333333; c[2] -= wght * 0.033333333333333; c[5] -= wght * 0.033333333333333; c[6] += wght * 0.033333333333333; c[9] += wght * 0.033333333333333; c[10] -= wght * 0.033333333333333; }
    if (grad < 0.0 && opsz > 0.0) { final s = grad * opsz; c[0] += s * 0.002083333333333; c[2] += s * 0.005208333333333; c[3] += s * 0.003125; c[4] += s * 0.001041666666667; c[5] += s * 0.00625; c[6] -= s * 0.005208333333333; c[8] += s * 0.001041666666667; c[9] -= s * 0.00625; c[10] += s * 0.005208333333333; c[11] -= s * 0.003125; }
    if (grad > 0.0 && opsz > 0.0) { final s = grad * opsz; c[0] += s * 0.008333333333333; c[2] += s * 0.009375; c[3] += s * 0.001041666666667; c[5] += s * 0.010416666666667; c[6] -= s * 0.010416666666667; c[9] -= s * 0.010416666666667; c[10] += s * 0.009375; c[11] -= s * 0.001041666666667; }
    if (grad < 0.0 && wght < 0.0) { final s = grad * wght; c[0] -= s * 0.002083333333333; c[2] -= s * 0.005208333333333; c[3] -= s * 0.003125; c[4] -= s * 0.001041666666667; c[5] -= s * 0.00625; c[6] += s * 0.005208333333333; c[8] -= s * 0.001041666666667; c[9] += s * 0.00625; c[10] -= s * 0.005208333333333; c[11] += s * 0.003125; }
    if (grad > 0.0 && wght > 0.0) { final s = grad * wght; c[0] += s * 0.010416666666667; c[1] += s * 0.001041666666667; c[2] += s * 0.011458333333333; c[3] += s * 0.002083333333333; c[5] += s * 0.013541666666667; c[6] -= s * 0.0125; c[7] += s * 0.001041666666667; c[9] -= s * 0.0125; c[10] += s * 0.011458333333333; c[11] -= s * 0.001041666666667; }
    if (opsz > 0.0 && wght < 0.0) { final s = opsz * wght; c[0] += s * 0.01875; c[1] -= s * 0.001041666666667; c[2] += s * 0.008333333333333; c[3] -= s * 0.010416666666667; c[4] -= s * 0.001041666666667; c[5] -= s * 0.001041666666667; c[7] -= s * 0.001041666666667; c[8] -= s * 0.001041666666667; c[10] += s * 0.008333333333333; c[11] += s * 0.009375; }
    if (opsz > 0.0 && wght > 0.0) { final s = opsz * wght; c[0] += s * 0.008333333333333; c[2] += s * 0.008333333333333; c[5] += s * 0.008333333333333; c[6] -= s * 0.008333333333333; c[9] -= s * 0.008333333333333; c[10] += s * 0.008333333333333; }
    return path..moveTo(c[0], c[1])..lineTo(c[2], c[3])..lineTo(c[4], c[5])..lineTo(c[6], c[7])..lineTo(c[8], c[9])..lineTo(c[10], c[11])..close();
  }

  static double _normalizeAxis(double value, double min, double def, double max) {
    final clamped = clampDouble(value, min, max);
    if (clamped == def) return 0.0;
    return (clamped - def) / (clamped < def ? def - min : max - def);
  }

  static double _mapAvar(double v, List<double> knots) {
    final count = knots.length >> 1;
    if (count == 0) return clampDouble(v, -1.0, 1.0);
    final firstX = knots[0];
    if (v <= firstX) return clampDouble(v + knots[1] - firstX, -1.0, 1.0);
    final lastIdx = (count - 1) << 1;
    final lastX = knots[lastIdx];
    if (v >= lastX) return clampDouble(v + knots[lastIdx + 1] - lastX, -1.0, 1.0);
    for (var i = 0; i < lastIdx; i += 2) {
      final x0 = knots[i];
      final x1 = knots[i + 2];
      if (v >= x0 && v <= x1) {
        final y0 = knots[i + 1];
        final y1 = knots[i + 3];
        return clampDouble(x1 == x0 ? y0 : y0 + (y1 - y0) * (v - x0) / (x1 - x0), -1.0, 1.0);
      }
    }
    return clampDouble(v, -1.0, 1.0);
  }

  static const _avarWght = <double>[-1, -1, -0.66668701171875, -0.76922607421875, -0.33331298828125, -0.3846435546875, 0, 0, 0.33331298828125, 0.2391357421875, 0.66668701171875, 0.56524658203125, 1, 1];
  static const _v0BaseCoords = <double>[0.525, 0.5, 0.3625, 0.3375, 0.351041666666667, 0.326041666666667, 0.351041666666667, 0.290625, 0.373958333333333, 0.267708333333333, 0.409375, 0.267708333333333, 0.420833333333333, 0.279166666666667, 0.6125, 0.470833333333333, 0.61875, 0.477083333333333, 0.623958333333333, 0.491666666666667, 0.623958333333333, 0.508333333333333, 0.61875, 0.522916666666667, 0.6125, 0.529166666666667, 0.420833333333333, 0.720833333333333, 0.409375, 0.732291666666667, 0.373958333333333, 0.732291666666667, 0.351041666666667, 0.709375, 0.351041666666667, 0.673958333333333, 0.3625, 0.6625];
  static const _v0T0Deltas = <double>[0.004166666666667, 0, 0.00625, 0.002083333333333, 0.007291666666667, 0.003125, 0.007291666666667, 0.010416666666667, 0.005208333333333, 0.010416666666667, -0.001041666666667, 0.009375, -0.001041666666667, 0.009375, -0.007291666666667, 0.003125, -0.008333333333333, 0.002083333333333, -0.007291666666667, 0.001041666666667, -0.007291666666667, -0.001041666666667, -0.008333333333333, -0.002083333333333, -0.007291666666667, -0.003125, -0.001041666666667, -0.009375, -0.001041666666667, -0.009375, 0.005208333333333, -0.010416666666667, 0.007291666666667, -0.010416666666667, 0.007291666666667, -0.003125, 0.00625, -0.002083333333333];
  static const _v0T1Deltas = <double>[-0.016666666666667, -0.001041666666667, -0.009375, 0.00625, -0.013541666666667, 0.002083333333333, -0.013541666666667, -0.008333333333333, -0.005208333333333, -0.016666666666667, 0.005208333333333, -0.016666666666667, 0.009375, -0.0125, 0.011458333333333, -0.010416666666667, 0.013541666666667, -0.008333333333333, 0.015625, -0.004166666666667, 0.015625, 0.002083333333333, 0.013541666666667, 0.00625, 0.011458333333333, 0.008333333333333, 0.009375, 0.010416666666667, 0.005208333333333, 0.014583333333333, -0.005208333333333, 0.014583333333333, -0.013541666666667, 0.00625, -0.013541666666667, -0.004166666666667, -0.009375, -0.008333333333333];
  static const _v0T2Deltas = <double>[0.01875, 0, 0.010416666666667, -0.008333333333333, 0.010416666666667, -0.008333333333333, 0.010416666666667, -0.003125, 0.010416666666667, -0.003125, 0.005208333333333, -0.003125, 0.005208333333333, -0.003125, 0.011458333333333, 0.003125, 0.010416666666667, 0.002083333333333, 0.010416666666667, 0.001041666666667, 0.010416666666667, -0.001041666666667, 0.010416666666667, -0.002083333333333, 0.011458333333333, -0.003125, 0.005208333333333, 0.003125, 0.005208333333333, 0.003125, 0.011458333333333, 0.002083333333333, 0.011458333333333, 0.002083333333333, 0.011458333333333, 0.007291666666667, 0.011458333333333, 0.007291666666667];
  static const _v0T3Deltas = <double>[0.027083333333333, -0.001041666666667, 0.005208333333333, -0.022916666666667, 0.007291666666667, -0.020833333333333, 0.008333333333333, -0.010416666666667, 0.004166666666667, -0.00625, -0.005208333333333, -0.00625, -0.007291666666667, -0.008333333333333, 0.007291666666667, 0.00625, 0.00625, 0.005208333333333, 0.005208333333333, 0.001041666666667, 0.005208333333333, -0.003125, 0.00625, -0.007291666666667, 0.007291666666667, -0.008333333333333, -0.008333333333333, 0.007291666666667, -0.00625, 0.005208333333333, 0.004166666666667, 0.004166666666667, 0.008333333333333, 0.008333333333333, 0.008333333333333, 0.017708333333333, 0.00625, 0.019791666666667];
  static const _v0T4Deltas = <double>[0.0375, 0, 0.01875, -0.01875, 0.026041666666667, -0.011458333333333, 0.025, 0.0125, 0.0125, 0.025, -0.0125, 0.025, -0.01875, 0.01875, -0.030208333333333, 0.007291666666667, -0.03125, 0.00625, -0.032291666666667, 0.002083333333333, -0.032291666666667, -0.002083333333333, -0.03125, -0.00625, -0.030208333333333, -0.007291666666667, -0.01875, -0.01875, -0.011458333333333, -0.026041666666667, 0.0125, -0.025, 0.025, -0.0125, 0.025, 0.0125, 0.01875, 0.01875];
  static const _v0T5Deltas = <double>[-0.033333333333333, 0, -0.016666666666667, 0.016666666666667, -0.023958333333333, 0.009375, -0.023958333333333, -0.009375, -0.009375, -0.023958333333333, 0.009375, -0.023958333333333, 0.016666666666667, -0.016666666666667, 0.015625, -0.017708333333333, 0.01875, -0.014583333333333, 0.023958333333333, -0.004166666666667, 0.023958333333333, 0.004166666666667, 0.01875, 0.014583333333333, 0.015625, 0.017708333333333, 0.016666666666667, 0.016666666666667, 0.009375, 0.023958333333333, -0.009375, 0.023958333333333, -0.023958333333333, 0.009375, -0.023958333333333, -0.009375, -0.016666666666667, -0.016666666666667];
  static const _v0T6Deltas = <double>[-0.002083333333333, 0, -0.003125, -0.001041666666667, -0.003125, -0.001041666666667, -0.003125, -0.005208333333333, -0.003125, -0.005208333333333, 0.001041666666667, -0.004166666666667, 0.001041666666667, -0.005208333333333, 0.004166666666667, -0.002083333333333, 0.004166666666667, -0.001041666666667, 0.004166666666667, -0.001041666666667, 0.004166666666667, 0.001041666666667, 0.004166666666667, 0.001041666666667, 0.004166666666667, 0.001041666666667, 0.001041666666667, 0.004166666666667, 0.001041666666667, 0.004166666666667, -0.003125, 0.005208333333333, -0.003125, 0.005208333333333, -0.003125, 0.001041666666667, -0.003125, 0.001041666666667];
  static const _v0T7Deltas = <double>[0.008333333333333, 0, 0.005208333333333, -0.003125, 0.007291666666667, -0.001041666666667, 0.007291666666667, 0.004166666666667, 0.002083333333333, 0.008333333333333, -0.002083333333333, 0.008333333333333, -0.004166666666667, 0.00625, -0.005208333333333, 0.005208333333333, -0.007291666666667, 0.003125, -0.007291666666667, 0.002083333333333, -0.007291666666667, -0.001041666666667, -0.007291666666667, -0.002083333333333, -0.005208333333333, -0.004166666666667, -0.004166666666667, -0.005208333333333, -0.002083333333333, -0.007291666666667, 0.002083333333333, -0.007291666666667, 0.007291666666667, -0.003125, 0.007291666666667, 0.002083333333333, 0.005208333333333, 0.004166666666667];
  static const _v0T8Deltas = <double>[-0.002083333333333, 0, -0.003125, -0.001041666666667, -0.003125, -0.001041666666667, -0.003125, -0.00625, -0.003125, -0.004166666666667, 0.001041666666667, -0.004166666666667, 0.001041666666667, -0.005208333333333, 0.004166666666667, -0.002083333333333, 0.004166666666667, -0.001041666666667, 0.004166666666667, -0.001041666666667, 0.004166666666667, 0.001041666666667, 0.004166666666667, 0.001041666666667, 0.004166666666667, 0.001041666666667, 0.001041666666667, 0.004166666666667, 0.001041666666667, 0.004166666666667, -0.003125, 0.004166666666667, -0.003125, 0.00625, -0.003125, 0.001041666666667, -0.003125, 0.001041666666667];
  static const _v0T9Deltas = <double>[0.010416666666667, 0.001041666666667, 0.00625, -0.004166666666667, 0.008333333333333, -0.001041666666667, 0.008333333333333, 0.005208333333333, 0.003125, 0.010416666666667, -0.003125, 0.010416666666667, -0.00625, 0.007291666666667, -0.007291666666667, 0.00625, -0.008333333333333, 0.005208333333333, -0.009375, 0.002083333333333, -0.009375, -0.001041666666667, -0.008333333333333, -0.004166666666667, -0.007291666666667, -0.005208333333333, -0.00625, -0.00625, -0.003125, -0.009375, 0.003125, -0.009375, 0.008333333333333, -0.004166666666667, 0.008333333333333, 0.002083333333333, 0.00625, 0.005208333333333];
  static const _v0T10Deltas = <double>[-0.01875, 0.001041666666667, -0.003125, 0.015625, -0.005208333333333, 0.014583333333333, -0.005208333333333, 0.00625, -0.003125, 0.005208333333333, 0.004166666666667, 0.005208333333333, 0.005208333333333, 0.00625, -0.005208333333333, -0.004166666666667, -0.005208333333333, -0.004166666666667, -0.003125, -0.001041666666667, -0.003125, 0.002083333333333, -0.005208333333333, 0.00625, -0.005208333333333, 0.00625, 0.00625, -0.005208333333333, 0.005208333333333, -0.004166666666667, -0.003125, -0.003125, -0.005208333333333, -0.005208333333333, -0.005208333333333, -0.0125, -0.004166666666667, -0.013541666666667];
  static const _v0T11Deltas = <double>[0.008333333333333, 0, 0.004166666666667, -0.004166666666667, 0.00625, -0.002083333333333, 0.00625, 0.002083333333333, 0.002083333333333, 0.00625, -0.002083333333333, 0.00625, -0.004166666666667, 0.004166666666667, -0.004166666666667, 0.004166666666667, -0.005208333333333, 0.003125, -0.00625, 0.001041666666667, -0.00625, -0.001041666666667, -0.005208333333333, -0.003125, -0.004166666666667, -0.004166666666667, -0.004166666666667, -0.004166666666667, -0.002083333333333, -0.00625, 0.002083333333333, -0.00625, 0.00625, -0.002083333333333, 0.00625, 0.002083333333333, 0.004166666666667, 0.004166666666667];
  static const _v1BaseCoords = <double>[0.525, 0.5, 0.333333333333333, 0.308333333333333, 0.391666666666667, 0.25, 0.641666666666667, 0.5, 0.391666666666667, 0.75, 0.333333333333333, 0.691666666666667];
}
// dart format on
