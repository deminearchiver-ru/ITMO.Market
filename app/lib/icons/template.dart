// ignore_for_file: prefer_const_constructors, unused_local_variable

import 'package:app/flutter.dart';

class const CustomIcon({
  super.key,
  final double? fill,
  final double? grade,
  final double? opticalSize,
  final double? roundness,
  final double? weight,
  final double? size,
  final Color? color,
  final String? semanticLabel,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);

    final size = this.size ?? iconTheme.size;
    var color = this.color ?? iconTheme.color;
    final opacity = iconTheme.opacity;
    if (opacity != 1.0) {
      color = color.withValues(alpha: color.a * opacity);
    }

    final fill = this.fill ?? iconTheme.fill;
    final grade = this.grade ?? iconTheme.grade;
    final opticalSize = this.opticalSize ?? iconTheme.opticalSize;
    final roundness = this.roundness ?? iconTheme.roundness;
    final weight = this.weight ?? iconTheme.weight;

    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: Align.center(child: const Placeholder()),
        ),
      ),
    );
  }
}
