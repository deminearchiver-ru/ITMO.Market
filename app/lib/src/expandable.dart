import 'dart:math' as math;

import 'package:app/flutter.dart';

class const AnimatedExpandableLayout({
  super.key,
  required final ValueListenable<double> expandedFraction,
  required final Widget header,
  required final Widget content,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => _AnimatedExpandableLayout(
    expandedFraction: expandedFraction,
    header: header,
    content: content,
  );
}

enum _ExpandableLayoutSlot { header, content }

class const _AnimatedExpandableLayout({
  required final ValueListenable<double> expandedFraction,
  required final Widget header,
  required final Widget content,
}) extends
    SlottedMultiChildRenderObjectWidget<_ExpandableLayoutSlot, RenderBox> {
  @override
  Iterable<_ExpandableLayoutSlot> get slots => _ExpandableLayoutSlot.values;

  @override
  Widget? childForSlot(_ExpandableLayoutSlot slot) => switch (slot) {
    .header => header,
    .content => content,
  };

  @override
  _RenderAnimatedExpandableLayout createRenderObject(BuildContext context) =>
      _RenderAnimatedExpandableLayout(expandedFraction: expandedFraction);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderAnimatedExpandableLayout renderObject,
  ) {
    renderObject.expandedFraction = expandedFraction;
  }
}

class _RenderAnimatedExpandableLayout({
  required var ValueListenable<double> _expandedFraction,
}) extends RenderBox
    with SlottedContainerRenderObjectMixin<_ExpandableLayoutSlot, RenderBox> {
  ValueListenable<double> get expandedFraction => _expandedFraction;
  set expandedFraction(ValueListenable<double> value) {
    if (_expandedFraction == value) return;
    if (attached) {
      _expandedFraction.removeListener(markNeedsLayout);
    }
    _expandedFraction = value;
    if (attached) {
      _expandedFraction.addListener(markNeedsLayout);
    }
    markNeedsLayout();
  }

  RenderBox? get _header => childForSlot(.header);
  RenderBox? get _content => childForSlot(.content);

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    expandedFraction.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    super.detach();
    expandedFraction.removeListener(markNeedsLayout);
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _header?.getMinIntrinsicWidth(height) ?? 0.0,
    _content?.getMinIntrinsicWidth(height) ?? 0.0,
  );

  @override
  double computeMaxIntrinsicWidth(double height) => math.max(
    _header?.getMaxIntrinsicWidth(height) ?? 0.0,
    _content?.getMaxIntrinsicWidth(height) ?? 0.0,
  );

  @override
  double computeMinIntrinsicHeight(double width) {
    final headerHeight = _header?.getMinIntrinsicHeight(width) ?? 0.0;
    final contentHeight =
        (_content?.getMaxIntrinsicHeight(width) ?? 0.0) *
        expandedFraction.value;
    return math.max(0.0, headerHeight + contentHeight);
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final headerHeight = _header?.getMaxIntrinsicHeight(width) ?? 0.0;
    final contentHeight =
        (_content?.getMaxIntrinsicHeight(width) ?? 0.0) *
        expandedFraction.value;
    return math.max(0.0, headerHeight + contentHeight);
  }

  Size _computeLayout(
    BoxChildLayoutStrategy strategy,
    BoxConstraints constraints,
  ) {
    final header = _header;
    final content = _content;
    final contentHeightFactor = expandedFraction.value;

    Size headerSize = .zero;
    if (header != null) {
      final headerConstraints = BoxConstraints(
        minWidth: constraints.minWidth,
        maxWidth: constraints.maxWidth,
        minHeight: 0.0,
        maxHeight: constraints.maxHeight,
      );
      headerSize = strategy.layoutChildForSize(header, headerConstraints);
    }

    Size contentSize = .zero;
    var factoredContentHeight = 0.0;
    if (content != null) {
      final remainingMaxHeight = math.max(
        0.0,
        constraints.maxHeight - headerSize.height,
      );
      factoredContentHeight =
          content.getMaxIntrinsicHeight(constraints.maxWidth) *
          contentHeightFactor;
      final contentHeight = clampDouble(
        factoredContentHeight,
        0.0,
        remainingMaxHeight,
      );
      final contentConstraints = BoxConstraints(
        minWidth: constraints.minWidth,
        maxWidth: constraints.maxWidth,
        minHeight: contentHeight,
        maxHeight: contentHeight,
      );
      contentSize = strategy.layoutChildForSize(content, contentConstraints);
    }

    final effectiveContentHeight = factoredContentHeight < 0.0
        ? factoredContentHeight
        : contentSize.height;
    final size = Size(
      constraints.constrainWidth(math.max(headerSize.width, contentSize.width)),
      constraints.constrainHeight(headerSize.height + effectiveContentHeight),
    );

    if (header != null) {
      strategy.positionChild(
        header,
        .new((size.width - headerSize.width) / 2.0, 0.0),
      );
    }
    if (content != null) {
      strategy.positionChild(
        content,
        Offset(
          (size.width - contentSize.width) / 2.0,
          math.min(headerSize.height, size.height),
        ),
      );
    }
    return size;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _computeLayout(.dry, constraints);

  @override
  void performLayout() {
    size = _computeLayout(.wet, constraints);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    void paintChild(RenderBox? child) {
      if (child == null) return;
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }

    paintChild(_content);
    paintChild(_header);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    bool hitTestChild(RenderBox? child) {
      if (child == null) return false;
      final childParentData = child.parentData! as BoxParentData;
      return result.addWithPaintOffset(
        offset: childParentData.offset,
        position: position,
        hitTest: (result, transformed) {
          assert(transformed == position - childParentData.offset);
          return child.hitTest(result, position: transformed);
        },
      );
    }

    if (hitTestChild(_header)) return true;
    if (hitTestChild(_content)) return true;
    return false;
  }
}
