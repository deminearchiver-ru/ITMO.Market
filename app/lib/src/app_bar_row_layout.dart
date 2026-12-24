import 'dart:math' as math;

import 'package:app/flutter.dart';

enum AppBarRowLayoutSlot { leading, middle, trailing }

class const AppBarRowLayout({
  super.key,
  final double leadingAlignment = 0.0,
  final AlignmentGeometry middleAlignment = .center,
  final double trailingAlignment = 0.0,
  final TextDirection? textDirection,
  final Widget? leading,
  final Widget? middle,
  final Widget? trailing,
}) extends SlottedMultiChildRenderObjectWidget<AppBarRowLayoutSlot, RenderBox> {
  @override
  Iterable<AppBarRowLayoutSlot> get slots => AppBarRowLayoutSlot.values;

  @override
  Widget? childForSlot(AppBarRowLayoutSlot slot) => switch (slot) {
    .leading => leading,
    .middle => middle,
    .trailing => trailing,
  };

  @override
  RenderAppBarRowLayout createRenderObject(BuildContext context) =>
      RenderAppBarRowLayout(
        leadingAlignment: leadingAlignment,
        middleAlignment: middleAlignment,
        trailingAlignment: trailingAlignment,
        textDirection: textDirection ?? Directionality.maybeOf(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderAppBarRowLayout renderObject,
  ) {
    renderObject
      ..leadingAlignment = leadingAlignment
      ..middleAlignment = middleAlignment
      ..trailingAlignment = trailingAlignment
      ..textDirection = textDirection ?? Directionality.maybeOf(context);
  }
}

class RenderAppBarRowLayout({
  var double _leadingAlignment = 0.0,
  var AlignmentGeometry _middleAlignment = .center,
  var double _trailingAlignment = 0.0,
  var TextDirection? _textDirection,
}) extends RenderBox
    with SlottedContainerRenderObjectMixin<AppBarRowLayoutSlot, RenderBox> {
  double get leadingAlignment => _leadingAlignment;
  set leadingAlignment(double value) {
    if (_leadingAlignment == value) return;
    _leadingAlignment = value;
    markNeedsLayout();
  }

  AlignmentGeometry get middleAlignment => _middleAlignment;
  set middleAlignment(AlignmentGeometry value) {
    if (_middleAlignment == value) return;
    _middleAlignment = value;
    _resolvedMiddleAlignmentCache = null;
    markNeedsLayout();
  }

  double get trailingAlignment => _trailingAlignment;
  set trailingAlignment(double value) {
    if (_trailingAlignment == value) return;
    _trailingAlignment = value;
    markNeedsLayout();
  }

  TextDirection? get textDirection => _textDirection;
  set textDirection(TextDirection? value) {
    if (_textDirection == value) return;
    _textDirection = value;
    _resolvedMiddleAlignmentCache = null;
    markNeedsLayout();
  }

  Alignment? _resolvedMiddleAlignmentCache;
  Alignment get _resolvedMiddleAlignment =>
      _resolvedMiddleAlignmentCache ??= middleAlignment.resolve(textDirection);

  RenderBox? get _leadingChild => childForSlot(.leading);
  RenderBox? get _middleChild => childForSlot(.middle);
  RenderBox? get _trailingChild => childForSlot(.trailing);

  Size _layout(BoxChildLayoutStrategy strategy, BoxConstraints constraints) {
    final textDirection = this.textDirection ?? .ltr;
    final (leadingChild, trailingChild) = switch (textDirection) {
      .ltr => (_leadingChild, _trailingChild),
      .rtl => (_trailingChild, _leadingChild),
    };
    final middleChild = _middleChild;

    final size = constraints.biggest;

    Size leadingSize = .zero;
    Offset leadingPosition = .zero;
    if (leadingChild != null) {
      final leadingConstraints = constraints.loosen();
      leadingSize = strategy.layoutChildForSize(
        leadingChild,
        leadingConstraints,
      );
      final centerY = (size.height - leadingSize.height) / 2.0;
      final leadingY = centerY + leadingAlignment * centerY;
      leadingPosition = Offset(0.0, leadingY);
      strategy.positionChild(leadingChild, leadingPosition);
    }

    Size trailingSize = .zero;
    Offset trailingPosition = .zero;
    if (trailingChild != null) {
      final trailingConstraints = constraints.loosen();
      trailingSize = strategy.layoutChildForSize(
        trailingChild,
        trailingConstraints,
      );
      trailingPosition = Offset(
        size.width - trailingSize.width,
        (size.height - trailingSize.height) / 2.0,
      );
      strategy.positionChild(trailingChild, trailingPosition);
    }

    Size middleSize = .zero;
    Offset middlePosition = .zero;
    if (middleChild != null) {
      final middleConstraints = BoxConstraints(
        minWidth: 0.0,
        maxWidth: math.max(
          0.0,
          constraints.maxWidth -
              2.0 * math.max(leadingSize.width, trailingSize.width),
        ),
        minHeight: 0.0,
        maxHeight: constraints.maxHeight,
      );
      middleSize = strategy.layoutChildForSize(middleChild, middleConstraints);
      final middleAligment = _resolvedMiddleAlignment;
      final centerY = (size.height - middleSize.height) / 2.0;

      var middleX = (size.width - middleSize.width) / 2.0;
      final middleY = centerY + middleAligment.y * centerY;

      switch (middleAligment.x) {
        case < 0.0:
          middleX = lerpDouble(
            leadingSize.width,
            middleX,
            middleAligment.x + 1.0,
          );
        case > 0.0:
          middleX = lerpDouble(
            middleX,
            size.width - trailingSize.width - middleSize.width,
            middleAligment.x,
          );
      }

      middlePosition = Offset(middleX, middleY);
      strategy.positionChild(middleChild, middlePosition);
    }

    return size;
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _layout(.dry, constraints);

  @override
  void performLayout() {
    size = _layout(.wet, constraints);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    void paintChild(RenderBox? child) {
      if (child == null) return;
      final childParentData = child.parentData! as BoxParentData;
      context.paintChild(child, offset + childParentData.offset);
    }

    paintChild(_leadingChild);
    paintChild(_middleChild);
    paintChild(_trailingChild);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    bool hitTestChild(RenderBox? child) {
      if (child == null) return false;
      final childParentData = child.parentData! as BoxParentData;
      final offset = childParentData.offset;
      return result.addWithPaintOffset(
        offset: offset,
        position: position,
        hitTest: (result, transformed) {
          assert(transformed == position - offset);
          return child.hitTest(result, position: transformed);
        },
      );
    }

    return hitTestChild(_leadingChild) ||
        hitTestChild(_middleChild) ||
        hitTestChild(_trailingChild);
  }
}
