import 'package:app/flutter.dart';

typedef CombiningWidgetBuilder = Widget Function(
  BuildContext context,
  Widget child,
);

class const CombiningBuilder({
  super.key,

  required final bool useOuterContext,

  required final List<CombiningWidgetBuilder> builders,

  /// The child widget to pass to the last of [builders].
  required final Widget child,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => builders.reversed.fold(
    child,
    (child, builder) => useOuterContext
        ? builder(context, child)
        : _CombiningBuilder(builder: builder, child: child),
  );
}

class const _CombiningBuilder({
  required final CombiningWidgetBuilder builder,
  required final Widget child,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => builder(context, child);
}
