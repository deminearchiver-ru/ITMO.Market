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
  Widget build(BuildContext context) {
    var result = child;
    if (useOuterContext) {
      for (var i = builders.length - 1; i >= 0; i--) {
        result = builders[i](context, result);
      }
    } else {
      for (var i = builders.length - 1; i >= 0; i--) {
        result = _CombiningBuilder(builder: builders[i], child: result);
      }
    }
    return result;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          "useOuterContext",
          value: useOuterContext,
          ifTrue: "using outer context",
          ifFalse: "using inner context",
        ),
      )
      ..add(IterableProperty<CombiningWidgetBuilder>("builders", builders));
  }
}

class const _CombiningBuilder({
  required final CombiningWidgetBuilder builder,
  required final Widget child,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => builder(context, child);
}
