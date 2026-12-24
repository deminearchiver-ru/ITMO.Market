import 'dart:async';

import 'package:app/flutter.dart';

PreferredSizeWidget buildDefaultPullToRefreshBottom(
  BuildContext context,
  DefaultPullToRefreshController controller,
) => buildBottomPullToRefresh(
  context: context,
  states: controller,
  child: Align.center(
    child: PullToRefreshFadeTransition(
      states: controller,
      endFraction: 0.4,
      dismissedScale: 0.4,
      child: PullToRefreshLoadingIndicator(states: controller),
    ),
  ),
);

PreferredSizeWidget buildBottomPullToRefresh({
  required BuildContext context,
  required DefaultPullToRefreshStates states,
  double maxHeight = PullToRefreshController.defaultThreshold,
  required Widget child,
}) {
  final isRefreshing = states.isRefreshing;
  final verticalOffset = states.verticalOffset;
  final layoutHeight = states.layoutHeight;
  return PreferredSize(
    preferredSize: Size(.infinity, layoutHeight),
    child: SizedBox(
      height: layoutHeight,
      child: OverflowBox(
        alignment: .topCenter,
        minHeight: verticalOffset,
        maxHeight: verticalOffset,
        child: OverflowBox(
          alignment: .center,
          minHeight: 0.0,
          maxHeight: maxHeight,
          child: Visibility(
            visible: isRefreshing || verticalOffset > 0.0,
            child: child,
          ),
        ),
      ),
    ),
  );
}

mixin DefaultPullToRefreshStates implements PullToRefreshStates {
  double get layoutFraction;

  double get layoutHeight;
}

class DefaultPullToRefreshController({
  super.onRefresh,
  super.enabled,
  super.threshold,
  super.isRefreshing,
  required super.vsync,
  super.spring,
  super.debugLabel,
}) extends PullToRefreshSpringController implements DefaultPullToRefreshStates {
  Simulation? _simulation;

  double get _velocity {
    if (_simulation case final simulation? when isAnimating) {
      return simulation.dx(
        lastElapsedDuration.inMicroseconds / Duration.microsecondsPerSecond,
      );
    }
    return 0.0;
  }

  double _layoutFraction = 0.0;

  @override
  double get layoutFraction => _layoutFraction;

  @override
  double get layoutHeight => layoutFraction * threshold;

  Simulation _createSimulation(double targetValue) => SpringSimulation(
    spring,
    _layoutFraction,
    targetValue,
    _velocity,
    snapToEnd: true,
  );

  @override
  void tick() {
    super.tick();
    if (_simulation case final simulation?) {
      _layoutFraction = simulation.x(lastElapsedInSeconds);
      if (simulation.isDone(lastElapsedInSeconds)) {
        _simulation = null;
      }
    }
  }

  @override
  void animateToThreshold() {
    final simulation = _createSimulation(0.0);
    super.animateToThreshold();
    _simulation = simulation;
    _layoutFraction = simulation.x(0.0);
  }

  @override
  void animateToHidden() {
    final simulation = _createSimulation(0.0);
    super.animateToHidden();
    _simulation = simulation;
    _layoutFraction = simulation.x(0.0);
  }

  @override
  void snapTo(double targetValue) {
    super.snapTo(targetValue);
    if (!isRefreshing) {
      _simulation = null;
      _layoutFraction = targetValue;
    }
  }

  @mustCallSuper
  @override
  void stop({bool canceled = true}) {
    super.stop(canceled: canceled);
    _simulation = null;
  }
}

typedef DefaultPullToRefreshBuilder = Widget Function(
  BuildContext context,
  DefaultPullToRefreshController controller,
);

class const DefaultPullToRefresh({
  super.key,
  required final RefreshCallback onRefresh,
  final bool enabled = true,
  final SpringDescription? spring,
  final double threshold = PullToRefreshController.defaultThreshold,
  required final DefaultPullToRefreshBuilder builder,
}) extends StatefulWidget {
  @override
  DefaultPullToRefreshState createState() => DefaultPullToRefreshState();
}

class DefaultPullToRefreshState extends State<DefaultPullToRefresh>
    with SingleTickerProviderStateMixin {
  late DefaultPullToRefreshController _controller;

  Future<void>? _refreshFuture;

  void _onRefresh() {
    if (!mounted) return;

    final completer = Completer<void>();
    _refreshFuture = completer.future;
    _controller.isRefreshing = true;

    unawaited(
      widget.onRefresh().whenComplete(() {
        if (!mounted) return;

        _controller.isRefreshing = false;
        if (!completer.isCompleted) {
          completer.complete();
        }
        _refreshFuture = null;
      }),
    );
  }

  Future<void> show() {
    if (!mounted) return .value();
    if (_refreshFuture case final refreshFuture?) return refreshFuture;
    _onRefresh();
    return _refreshFuture ?? .value();
  }

  @override
  void initState() {
    super.initState();
    _controller = DefaultPullToRefreshController(
      onRefresh: _onRefresh,
      enabled: widget.enabled,
      threshold: widget.threshold,
      vsync: this,
      spring: widget.spring ?? PullToRefreshSpringController.defaultSpring,
    );
  }

  @override
  void didUpdateWidget(covariant DefaultPullToRefresh oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.spring != oldWidget.spring) {
      _controller.spring =
          widget.spring ?? PullToRefreshSpringController.defaultSpring;
    }
    _controller.enabled = widget.enabled;
    _controller.threshold = widget.threshold;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controller);
}
