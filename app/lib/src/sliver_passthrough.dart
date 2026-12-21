// Leave this ignore here. Don't move into a shared library.

// ignore_for_file: use_setters_to_change_properties

import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:app/flutter.dart';

// /////////////////////////////////////////////////////////////////////////////
// Polymorphic Clients & Link Architecture
// /////////////////////////////////////////////////////////////////////////////

/// Base contract for participants registered with a [SliverPassthroughLink].
abstract interface class SliverPassthroughClient {
  /// Whether this client is currently attached to a rendering pipeline.
  @visibleForOverriding
  bool get attached;
}

/// Polymorphic contract for the sliver-side host of a [SliverPassthroughLink].
abstract interface class SliverPassthroughHostClient
    implements SliverPassthroughClient {
  /// Marks the host render object as needing layout.
  @visibleForOverriding
  void markNeedsLayout();

  /// Whether this host's [PipelineOwner] is currently inside layout in debug
  /// builds.
  ///
  /// Always returns `false` in release builds.
  @visibleForOverriding
  bool get debugIsOwnerDoingLayout;
}

/// Polymorphic contract for the box-side target of a [SliverPassthroughLink].
abstract interface class SliverPassthroughTargetClient
    implements SliverPassthroughClient {
  /// Whether the hosted inner sliver requests guaranteed semantics inclusion.
  bool get ensureSemantics;

  /// The [RenderSliver.centerOffsetAdjustment] of the hosted inner sliver.
  double get centerOffsetAdjustment;

  /// The most recently computed [SliverGeometry] of the hosted inner sliver,
  /// if any.
  SliverGeometry? get sliverGeometry;

  /// The signed difference between the host's cross-axis extent and the target
  /// box's cross-axis extent observed during the most recent box layout.
  double get crossAxisDelta;

  /// Performs early layout of the hosted inner sliver using the host's
  /// [outerConstraints] adjusted by the predicted cross-axis extent.
  @visibleForOverriding
  SliverGeometry layoutSliver(SliverConstraints outerConstraints);

  /// Resets the cross-axis relayout flag before a box layout pass.
  @visibleForOverriding
  void resetDidReLayoutCrossAxis();

  /// Returns whether the target re-laid out its inner sliver due to a
  /// cross-axis extent change since the last [resetDidReLayoutCrossAxis] call,
  /// and resets the flag.
  @visibleForOverriding
  bool consumeDidReLayoutCrossAxis();

  /// Notifies the target that the host's paint offset or effective axis
  /// direction changed, so paint and semantics transforms must be refreshed
  /// even when the target's box layout constraints did not change.
  @visibleForOverriding
  void onHostPaintOffsetChanged();

  /// Debug-only ancestry verification hook.
  ///
  /// Asserts that this target is a descendant of [hostRenderObject] with no
  /// intervening [RenderAbstractViewport] boundary.
  @visibleForOverriding
  bool debugAssertValidAncestor(RenderObject hostRenderObject);
}

/// Polymorphic contract for a sliver-side invalidation proxy connected to a
/// [SliverPassthroughLink].
abstract interface class SliverPassthroughProxyClient
    implements SliverPassthroughClient;

/// Coordinates synchronous layout, paint offset, and invalidation between a
/// sliver-side host ([RenderSliverPassthrough]) and a box-side target
/// ([RenderBoxToSliverPassthrough]) separated by an arbitrary box subtree.
///
/// A [SliverPassthroughLink] can be provided explicitly to both
/// [SliverPassthrough] and [BoxToSliverPassthrough], or omitted to use the
/// link automatically scoped by the nearest ancestor [SliverPassthrough].
final class SliverPassthroughLink {
  final _hosts = <SliverPassthroughHostClient>[];
  final _targets = <SliverPassthroughTargetClient>[];
  final _proxies = <SliverPassthroughProxyClient>[];

  SliverConstraints? _outerConstraints;
  SliverGeometry? _lastHostInnerGeometry;
  var _hasHostLaidOut = false;
  var _isPerformingHostLayout = false;
  var _isPerformingTargetLayout = false;
  var _overlapAdjustment = 0.0;
  var _boxMainAxisExtent = 0.0;
  var _hostBoxPaintOffset = Offset.zero;
  var _hasScheduledPostFrameHostLayout = false;
  var _debugPostFrameRelayoutCount = 0;

  /// Number of times this link scheduled a post-frame host relayout in debug
  /// builds.
  ///
  /// In normal usage (including scrolling, `clipOverlap` toggles, cross-axis
  /// `Padding`/`Flex` updates, and `LayoutBuilder` transitions), this remains
  /// `0`.
  @visibleForTesting
  int get debugPostFrameRelayoutCount => _debugPostFrameRelayoutCount;

  SliverPassthroughHostClient? get _activeHost =>
      _hosts.isNotEmpty ? _hosts.last : null;

  SliverPassthroughTargetClient? get _activeTarget =>
      _targets.isNotEmpty ? _targets.last : null;

  /// Whether a sliver-side host is currently registered with this link.
  bool get hasHost => _hosts.isNotEmpty;

  /// Whether a box-side target is currently registered with this link.
  bool get hasTarget => _targets.isNotEmpty;

  /// Returns the nearest ambient [SliverPassthroughLink] provided by an
  /// ancestor [SliverPassthrough], or `null` if none exists in scope.
  static SliverPassthroughLink? maybeOf(BuildContext context) =>
      _SliverPassthroughScope.maybeOf(context);

  /// Returns the nearest ambient [SliverPassthroughLink] provided by an
  /// ancestor [SliverPassthrough].
  ///
  /// Throws a [FlutterError] if no [SliverPassthrough] ancestor is found in
  /// scope.
  static SliverPassthroughLink of(BuildContext context) {
    assert(debugCheckHasSliverPassthrough(context));
    final link = maybeOf(context);
    if (link == null) {
      throw FlutterError.fromParts(<DiagnosticsNode>[
        ErrorSummary("No SliverPassthrough widget ancestor found."),
        ErrorDescription(
          "${context.widget.runtimeType} widgets require a SliverPassthrough "
          "widget ancestor or an explicit SliverPassthroughLink.",
        ),
        context.describeWidget(
          "The specific widget that could not find a SliverPassthrough "
          "ancestor was",
        ),
        context.describeOwnershipChain(
          "The ownership chain for the affected widget is",
        ),
        ErrorHint(
          "Ensure that BoxToSliverPassthrough is placed inside the box "
          "subtree of a SliverPassthrough widget, or pass an explicit "
          "SliverPassthroughLink.",
        ),
      ]);
    }
    return link;
  }

  /// Registers a sliver-side [host] with this link and returns a handle that
  /// must be disposed when the host detaches or switches links.
  SliverPassthroughHostHandle registerHost(SliverPassthroughHostClient host) {
    assert(() {
      if (_hosts.contains(host)) {
        throw FlutterError(
          "Attempted to register an already registered SliverPassthroughHostClient.\n"
          "Host $host was registered previously.",
        );
      }
      return true;
    }());
    _hosts.add(host);
    if (_hosts.length > 1) {
      for (final registeredHost in _hosts) {
        if (registeredHost.attached && !_isPerformingHostLayout) {
          registeredHost.markNeedsLayout();
        }
      }
    } else if (_targets.isNotEmpty &&
        host.attached &&
        !_isPerformingHostLayout) {
      _markHostNeedsLayout();
    }
    return ._(link: this, host: host);
  }

  void _unregisterHost(SliverPassthroughHostClient host) {
    assert(() {
      if (!_hosts.contains(host)) {
        throw FlutterError(
          "Attempted to unregister a SliverPassthroughHostClient which was "
          "not registered.\n"
          "Host $host wasn't registered.",
        );
      }
      return true;
    }());
    _hosts.remove(host);
    if (_hosts.isEmpty) {
      _outerConstraints = null;
      _lastHostInnerGeometry = null;
      _hasHostLaidOut = false;
      _isPerformingHostLayout = false;
      _overlapAdjustment = 0.0;
      _boxMainAxisExtent = 0.0;
      _hostBoxPaintOffset = .zero;
    }
  }

  /// Registers a box-side [target] with this link and returns a handle that
  /// must be disposed when the target detaches or switches links.
  SliverPassthroughTargetHandle registerTarget(
    SliverPassthroughTargetClient target,
  ) {
    assert(() {
      if (_targets.contains(target)) {
        throw FlutterError(
          "Attempted to register an already registered SliverPassthroughTargetClient.\n"
          "Target $target was registered previously.",
        );
      }
      return true;
    }());
    _targets.add(target);
    _markHostNeedsLayout();
    return ._(link: this, target: target);
  }

  void _unregisterTarget(SliverPassthroughTargetClient target) {
    assert(() {
      if (!_targets.contains(target)) {
        throw FlutterError(
          "Attempted to unregister a SliverPassthroughTargetClient which was "
          "not registered.\n"
          "Target $target wasn't registered.",
        );
      }
      return true;
    }());
    _targets.remove(target);
    _markHostNeedsLayout();
  }

  /// Registers a sliver invalidation [proxy] with this link and returns a
  /// handle that must be disposed when the proxy detaches or switches links.
  SliverPassthroughProxyHandle registerProxy(
    SliverPassthroughProxyClient proxy,
  ) {
    assert(() {
      if (_proxies.contains(proxy)) {
        throw FlutterError(
          "Attempted to register an already registered SliverPassthroughProxyClient.\n"
          "Proxy $proxy was registered previously.",
        );
      }
      return true;
    }());
    _proxies.add(proxy);
    return ._(link: this, proxy: proxy);
  }

  void _unregisterProxy(SliverPassthroughProxyClient proxy) {
    assert(() {
      if (!_proxies.contains(proxy)) {
        throw FlutterError(
          "Attempted to unregister a SliverPassthroughProxyClient which was "
          "not registered.\n"
          "Proxy $proxy wasn't registered.",
        );
      }
      return true;
    }());
    _proxies.remove(proxy);
  }

  void _schedulePostFrameHostLayout() {
    if (_hasScheduledPostFrameHostLayout) return;
    _hasScheduledPostFrameHostLayout = true;
    assert(() {
      _debugPostFrameRelayoutCount += 1;
      return true;
    }());
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _hasScheduledPostFrameHostLayout = false;
      final host = _activeHost;
      if (host != null && host.attached && !_isPerformingHostLayout) {
        host.markNeedsLayout();
      }
    });
  }

  void _markHostNeedsLayout() {
    final host = _activeHost;
    if (host == null || !host.attached || _isPerformingHostLayout) return;
    if (_isPerformingTargetLayout || host.debugIsOwnerDoingLayout) {
      _schedulePostFrameHostLayout();
      return;
    }
    host.markNeedsLayout();
  }

  void _onTargetCrossAxisChanged(SliverGeometry? updatedGeometry) {
    if (_isPerformingHostLayout) return;
    if (!_sliverGeometryEquals(updatedGeometry, _lastHostInnerGeometry)) {
      _schedulePostFrameHostLayout();
    }
  }

  bool _debugAssertValidForLayout(
    SliverPassthroughHostClient host,
    RenderObject hostRenderObject,
  ) {
    assert(() {
      if (_hosts.length > 1) {
        throw FlutterError.fromParts(<DiagnosticsNode>[
          ErrorSummary(
            "Multiple SliverPassthrough hosts are attached to the same "
            "SliverPassthroughLink.",
          ),
          ErrorDescription(
            "Found ${_hosts.length} hosts registered on $this. A "
            "SliverPassthroughLink supports at most one active host at a time.",
          ),
        ]);
      }
      if (_targets.length > 1) {
        throw FlutterError.fromParts(<DiagnosticsNode>[
          ErrorSummary(
            "Multiple BoxToSliverPassthrough targets are attached to the same "
            "SliverPassthroughLink.",
          ),
          ErrorDescription(
            "Found ${_targets.length} targets registered on $this. A single "
            "SliverPassthrough supports at most one active "
            "BoxToSliverPassthrough descendant.",
          ),
        ]);
      }
      if (_targets.length == 1) {
        assert(_targets.first.debugAssertValidAncestor(hostRenderObject));
      }
      return true;
    }());
    return true;
  }

  @override
  String toString() =>
      "${objectRuntimeType(this, "SliverPassthroughLink")}#"
      "${shortHash(this)}("
      "hosts: ${_hosts.length}, "
      "targets: ${_targets.length}"
      ")";
}

/// Base handle representing an active registration on a
/// [SliverPassthroughLink].
sealed class SliverPassthroughLinkHandle<
  ClientType extends SliverPassthroughClient
>._(ClientType client) {
  ClientType? _client = client;

  /// The client associated with this handle.
  ClientType get client {
    assert(debugAssertNotDisposed(this));
    assert(_client != null);
    return _client!;
  }

  var _debugDisposed = false;

  /// Disconnects [client] from the associated [SliverPassthroughLink] and
  /// releases all resources owned by this handle.
  @mustCallSuper
  void dispose() {
    assert(debugAssertNotDisposed(this));
    assert(() {
      _debugDisposed = true;
      return true;
    }());
    _client = null;
  }

  /// Asserts in debug mode that [handle] has not been disposed.
  static bool debugAssertNotDisposed(SliverPassthroughLinkHandle handle) {
    assert(() {
      if (handle._debugDisposed) {
        throw FlutterError(
          "A ${handle.runtimeType} was used after being disposed.\n"
          "Once you have called dispose() on ${handle.runtimeType}, "
          "it can no longer be used.",
        );
      }
      return true;
    }());
    return true;
  }
}

/// Handle returned by [SliverPassthroughLink.registerHost].
final class SliverPassthroughHostHandle._({
  required SliverPassthroughLink link,
  required SliverPassthroughHostClient host,
}) extends SliverPassthroughLinkHandle<SliverPassthroughHostClient> {
  this : super._(host);

  SliverPassthroughLink? _linkOrNull = link;

  SliverPassthroughLink get _link {
    assert(SliverPassthroughLinkHandle.debugAssertNotDisposed(this));
    assert(_linkOrNull != null);
    return _linkOrNull!;
  }

  /// Whether an active box-side target is registered on the connected link.
  bool get hasTarget => _link._activeTarget != null;

  /// Whether the active target's inner sliver requests guaranteed semantics.
  bool get targetEnsureSemantics =>
      _link._activeTarget?.ensureSemantics ?? false;

  /// The [RenderSliver.centerOffsetAdjustment] reported by the active target's
  /// inner sliver.
  double get targetCenterOffsetAdjustment =>
      _link._activeTarget?.centerOffsetAdjustment ?? 0.0;

  /// The latest [SliverGeometry] reported by the active target's inner sliver.
  SliverGeometry? get targetSliverGeometry =>
      _link._activeTarget?.sliverGeometry;

  /// The latest cross-axis extent delta observed by the active target.
  double get targetCrossAxisDelta => _link._activeTarget?.crossAxisDelta ?? 0.0;

  /// Marks the start of the host's layout pass and publishes [constraints].
  void beginHostLayout(SliverConstraints constraints) {
    _link
      .._isPerformingHostLayout = true
      .._hasHostLaidOut = true
      .._outerConstraints = constraints;
  }

  /// Publishes the host's resolved overlap trim, target box main-axis extent,
  /// and applied inner geometry.
  void updateHostMetrics({
    required double overlapAdjustment,
    required double boxMainAxisExtent,
    required SliverGeometry? innerGeometry,
  }) {
    _link
      .._overlapAdjustment = overlapAdjustment
      .._boxMainAxisExtent = boxMainAxisExtent
      .._lastHostInnerGeometry = innerGeometry;
  }

  /// Publishes the host's resolved paint offset for its box child.
  void updateHostBoxPaintOffset(Offset paintOffset) {
    _link._hostBoxPaintOffset = paintOffset;
  }

  /// Marks the end of the host's layout pass.
  void endHostLayout() {
    _link._isPerformingHostLayout = false;
  }

  /// Performs early layout of the active target's inner sliver.
  SliverGeometry layoutTargetSliver(SliverConstraints constraints) {
    final target = _link._activeTarget;
    if (target == null) return .zero;
    return target.layoutSliver(constraints);
  }

  /// Resets the active target's cross-axis relayout flag before a box layout
  /// pass.
  void resetTargetDidReLayout() {
    _link._activeTarget?.resetDidReLayoutCrossAxis();
  }

  /// Consumes and returns the active target's cross-axis relayout flag.
  bool consumeTargetDidReLayout() =>
      _link._activeTarget?.consumeDidReLayoutCrossAxis() ?? false;

  /// Notifies the active target that the host's paint offset or effective axis
  /// direction changed.
  void notifyTargetPaintOffsetChanged() {
    _link._activeTarget?.onHostPaintOffsetChanged();
  }

  /// Validates link invariants and host/target ancestry in debug builds.
  bool debugAssertValidForLayout(RenderObject hostRenderObject) =>
      _link._debugAssertValidForLayout(client, hostRenderObject);

  @override
  void dispose() {
    assert(SliverPassthroughLinkHandle.debugAssertNotDisposed(this));
    _linkOrNull?._unregisterHost(client);
    _linkOrNull = null;
    super.dispose();
  }
}

/// Handle returned by [SliverPassthroughLink.registerTarget].
final class SliverPassthroughTargetHandle._({
  required SliverPassthroughLink link,
  required SliverPassthroughTargetClient target,
}) extends SliverPassthroughLinkHandle<SliverPassthroughTargetClient> {
  this : super._(target);

  SliverPassthroughLink? _linkOrNull = link;

  SliverPassthroughLink get _link {
    assert(SliverPassthroughLinkHandle.debugAssertNotDisposed(this));
    assert(_linkOrNull != null);
    return _linkOrNull!;
  }

  /// Whether the connected host has completed at least one layout pass.
  bool get hasHostLaidOut => _link._activeHost != null && _link._hasHostLaidOut;

  /// Whether the connected host is currently inside `performLayout`.
  bool get isPerformingHostLayout => _link._isPerformingHostLayout;

  /// The most recent [SliverConstraints] supplied to the connected host.
  SliverConstraints? get outerConstraints => _link._outerConstraints;

  /// The host's current overlap adjustment.
  double get hostOverlapAdjustment => _link._overlapAdjustment;

  /// The host's current target main-axis extent for its box subtree.
  double get hostBoxMainAxisExtent => _link._boxMainAxisExtent;

  /// The host's current paint offset applied to its box child.
  Offset get hostBoxPaintOffset => _link._hostBoxPaintOffset;

  /// Marks the start of the target's box layout pass.
  void beginTargetLayout() {
    _link._isPerformingTargetLayout = true;
  }

  /// Marks the end of the target's box layout pass.
  void endTargetLayout() {
    _link._isPerformingTargetLayout = false;
  }

  /// Notifies the connected host that the target itself needs layout.
  void onTargetNeedsLayout() {
    _link._markHostNeedsLayout();
  }

  /// Notifies the link that the target re-laid out its inner sliver at a new
  /// cross-axis extent.
  void onTargetCrossAxisChanged(SliverGeometry? updatedGeometry) {
    _link._onTargetCrossAxisChanged(updatedGeometry);
  }

  @override
  void dispose() {
    assert(SliverPassthroughLinkHandle.debugAssertNotDisposed(this));
    _linkOrNull?._unregisterTarget(client);
    _linkOrNull = null;
    super.dispose();
  }
}

/// Handle returned by [SliverPassthroughLink.registerProxy].
final class SliverPassthroughProxyHandle._({
  required SliverPassthroughLink link,
  required SliverPassthroughProxyClient proxy,
}) extends SliverPassthroughLinkHandle<SliverPassthroughProxyClient> {
  this : super._(proxy);

  SliverPassthroughLink? _linkOrNull = link;

  SliverPassthroughLink get _link {
    assert(SliverPassthroughLinkHandle.debugAssertNotDisposed(this));
    assert(_linkOrNull != null);
    return _linkOrNull!;
  }

  /// Notifies the connected host that the inner sliver subtree needs layout.
  void onProxyNeedsLayout() {
    _link._markHostNeedsLayout();
  }

  @override
  void dispose() {
    assert(SliverPassthroughLinkHandle.debugAssertNotDisposed(this));
    _linkOrNull?._unregisterProxy(client);
    _linkOrNull = null;
    super.dispose();
  }
}

/// Asserts that [context] has a [SliverPassthrough] ancestor in scope.
bool debugCheckHasSliverPassthrough(BuildContext context) {
  assert(() {
    if (context.widget is! _SliverPassthroughScope &&
        _SliverPassthroughScope.maybeOf(context) == null) {
      throw FlutterError.fromParts(<DiagnosticsNode>[
        ErrorSummary("No SliverPassthrough widget ancestor found."),
        ErrorDescription(
          "${context.widget.runtimeType} widgets require a SliverPassthrough "
          "widget ancestor or an explicit SliverPassthroughLink.",
        ),
        context.describeWidget(
          "The specific widget that could not find a SliverPassthrough "
          "ancestor was",
        ),
        context.describeOwnershipChain(
          "The ownership chain for the affected widget is",
        ),
        ErrorHint(
          "Ensure that BoxToSliverPassthrough is placed inside the box "
          "subtree of a SliverPassthrough widget, or pass an explicit "
          "SliverPassthroughLink.",
        ),
      ]);
    }
    return true;
  }());
  return true;
}

class const _SliverPassthroughScope({
  required final SliverPassthroughLink? link,
  required super.child,
}) extends InheritedWidget {
  @override
  bool updateShouldNotify(_SliverPassthroughScope oldWidget) =>
      link != oldWidget.link;

  static SliverPassthroughLink? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_SliverPassthroughScope>()
      ?.link;
}

/// Value-equality comparison for [SliverGeometry], which inherits identity
/// equality from [Object].
bool _sliverGeometryEquals(SliverGeometry? a, SliverGeometry? b) {
  if (identical(a, b)) return true;
  if (a == null || b == null) return false;
  return a.scrollExtent == b.scrollExtent &&
      a.paintExtent == b.paintExtent &&
      a.paintOrigin == b.paintOrigin &&
      a.layoutExtent == b.layoutExtent &&
      a.maxPaintExtent == b.maxPaintExtent &&
      a.maxScrollObstructionExtent == b.maxScrollObstructionExtent &&
      a.crossAxisExtent == b.crossAxisExtent &&
      a.hitTestExtent == b.hitTestExtent &&
      a.visible == b.visible &&
      a.hasVisualOverflow == b.hasVisualOverflow &&
      a.scrollOffsetCorrection == b.scrollOffsetCorrection &&
      a.cacheExtent == b.cacheExtent;
}

// /////////////////////////////////////////////////////////////////////////////
// SliverPassthrough (Sliver -> Box Host)
// /////////////////////////////////////////////////////////////////////////////

/// A sliver that wraps a box [child] while allowing a single descendant
/// [BoxToSliverPassthrough] to continue participating in the ancestor
/// viewport's sliver layout protocol.
///
/// Unlike a plain [SliverToBoxAdapter], [SliverPassthrough] lays out its
/// descendant sliver synchronously in the same layout pass, sizes the box
/// wrapper to the sliver's visible extent, and forwards scroll, paint,
/// hit-testing, semantics, and reveal geometry seamlessly across the box layer.
///
/// When no [BoxToSliverPassthrough] descendant is attached, this sliver
/// degrades gracefully to standard [SliverToBoxAdapter] behavior.
///
/// When [clipOverlap] is true (the default), any positive
/// [SliverConstraints.overlap] from preceding slivers (such as a pinned app bar
/// or pinned search bar) trims the leading edge of the box wrapper so that the
/// wrapper's shape and clip boundary stay flush below the overlapping header,
/// while the inner sliver continues scrolling smoothly behind it.
///
/// An explicit [link] may be provided to coordinate manually with a matching
/// [BoxToSliverPassthrough.link]. When omitted, an internal
/// [SliverPassthroughLink] is created and scoped automatically to descendants.
class const SliverPassthrough({
  super.key,
  final SliverPassthroughLink? link,
  final bool clipOverlap = true,
  required final Widget child,
}) extends StatefulWidget {
  @override
  State<SliverPassthrough> createState() => _SliverPassthroughState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<SliverPassthroughLink>(
          "link",
          link,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          "clipOverlap",
          clipOverlap,
          defaultValue: true,
        ),
      );
  }
}

class _SliverPassthroughState extends State<SliverPassthrough> {
  SliverPassthroughLink? _ownedLink;

  SliverPassthroughLink get _effectiveLink =>
      widget.link ?? (_ownedLink ??= .new());

  @override
  void didUpdateWidget(SliverPassthrough oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.link != null) {
      _ownedLink = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final link = _effectiveLink;
    return _SliverPassthrough(
      link: link,
      clipOverlap: widget.clipOverlap,
      child: _SliverPassthroughScope(link: link, child: widget.child),
    );
  }
}

class const _SliverPassthrough({
  required final SliverPassthroughLink link,
  required final bool clipOverlap,
  required Widget super.child,
}) extends SingleChildRenderObjectWidget {
  @override
  RenderSliverPassthrough createRenderObject(BuildContext context) =>
      .new(link: link, clipOverlap: clipOverlap);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSliverPassthrough renderObject,
  ) {
    renderObject
      ..link = link
      ..clipOverlap = clipOverlap;
  }
}

/// Render object for [SliverPassthrough].
class RenderSliverPassthrough({
  var SliverPassthroughLink? _link,
  var bool _clipOverlap = true,
  // ignore: use_declaring_parameters
  RenderBox? child,
}) extends RenderSliver
    with RenderObjectWithChildMixin<RenderBox>, RenderSliverHelpers
    implements SliverPassthroughHostClient {
  this {
    this.child = child;
  }

  SliverPassthroughHostHandle? _linkHandle;

  /// The [SliverPassthroughLink] connecting this sliver host to a matching
  /// [RenderBoxToSliverPassthrough] target.
  SliverPassthroughLink? get link => _link;

  set link(SliverPassthroughLink? value) {
    if (_link == value) return;
    _linkHandle?.dispose();
    _linkHandle = null;
    _link = value;
    if (value != null && attached) {
      _linkHandle = value.registerHost(this);
    }
    markNeedsLayout();
  }

  /// Whether positive incoming [SliverConstraints.overlap] trims the leading
  /// edge of the box wrapper while keeping the inner sliver scrolling behind
  /// it.
  bool get clipOverlap => _clipOverlap;

  set clipOverlap(bool value) {
    if (_clipOverlap == value) return;
    _clipOverlap = value;
    markNeedsLayout();
  }

  var _overlapAdjustment = 0.0;
  var _boxMainAxisExtent = 0.0;
  var _boxPaintOffset = Offset.zero;
  var _isPassthroughLayout = false;
  AxisDirection? _effectiveAxisDirection;

  @override
  bool get debugIsOwnerDoingLayout => owner?.debugDoingLayout ?? false;

  @override
  bool get ensureSemantics =>
      _linkHandle?.targetEnsureSemantics ?? super.ensureSemantics;

  @override
  double get centerOffsetAdjustment =>
      _linkHandle?.targetCenterOffsetAdjustment ?? super.centerOffsetAdjustment;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    assert(_linkHandle == null);
    if (_link case final link?) {
      _linkHandle = link.registerHost(this);
    }
  }

  @override
  void detach() {
    _linkHandle?.dispose();
    _linkHandle = null;
    super.detach();
  }

  @override
  void dispose() {
    _linkHandle?.dispose();
    _linkHandle = null;
    super.dispose();
  }

  @pragma("wasm:prefer-inline")
  @pragma("vm:prefer-inline")
  @pragma("dart2js:prefer-inline")
  SliverPhysicalParentData _childParentData(RenderBox child) {
    assert(child.parentData != null);
    assert(child.parentData is SliverPhysicalParentData);
    return child.parentData! as SliverPhysicalParentData;
  }

  @override
  void setupParentData(RenderObject child) {
    if (child.parentData is! SliverPhysicalParentData) {
      child.parentData = SliverPhysicalParentData();
    }
  }

  void _resetLayoutMetrics(SliverPassthroughHostHandle? handle) {
    _overlapAdjustment = 0.0;
    _boxMainAxisExtent = 0.0;
    _boxPaintOffset = .zero;
    _isPassthroughLayout = false;
    _effectiveAxisDirection = null;
    handle
      ?..updateHostMetrics(
        overlapAdjustment: 0.0,
        boxMainAxisExtent: 0.0,
        innerGeometry: null,
      )
      ..updateHostBoxPaintOffset(.zero);
  }

  void _applyScrollOffsetCorrection(
    SliverGeometry innerGeometry,
    SliverPassthroughHostHandle handle,
  ) {
    _overlapAdjustment = 0.0;
    _boxMainAxisExtent = 0.0;
    _boxPaintOffset = .zero;
    _isPassthroughLayout = false;
    handle
      ..updateHostMetrics(
        overlapAdjustment: 0.0,
        boxMainAxisExtent: 0.0,
        innerGeometry: innerGeometry,
      )
      ..updateHostBoxPaintOffset(.zero);
    geometry = .new(
      scrollOffsetCorrection: innerGeometry.scrollOffsetCorrection,
    );
  }

  void _performFallbackBoxLayout(
    RenderBox child,
    SliverPassthroughHostHandle? handle, {
    bool stopIfTargetAttached = false,
  }) {
    final constraints = this.constraints;
    _overlapAdjustment = 0.0;
    _boxMainAxisExtent = 0.0;
    _boxPaintOffset = .zero;
    _isPassthroughLayout = false;
    handle
      ?..updateHostMetrics(
        overlapAdjustment: 0.0,
        boxMainAxisExtent: 0.0,
        innerGeometry: null,
      )
      ..updateHostBoxPaintOffset(.zero);

    final childSize = BoxChildLayoutStrategy.wet.layoutChildForSize(
      child,
      constraints.asBoxConstraints(),
    );

    // If an intermediate LayoutBuilder mounted a BoxToSliverPassthrough during
    // fallback box layout, hand off immediately to passthrough layout in this
    // very same frame.
    if (stopIfTargetAttached && handle != null && handle.hasTarget) {
      return;
    }

    final childExtent = switch (constraints.axis) {
      .horizontal => childSize.width,
      .vertical => childSize.height,
    };
    _boxMainAxisExtent = childExtent;
    handle?.updateHostMetrics(
      overlapAdjustment: 0.0,
      boxMainAxisExtent: childExtent,
      innerGeometry: null,
    );

    final paintedChildSize = calculatePaintOffset(
      constraints,
      from: 0.0,
      to: childExtent,
    );
    final cacheExtent = calculateCacheOffset(
      constraints,
      from: 0.0,
      to: childExtent,
    );

    assert(paintedChildSize.isFinite);
    assert(paintedChildSize >= 0.0);

    final resolvedGeometry = SliverGeometry(
      scrollExtent: childExtent,
      paintExtent: paintedChildSize,
      cacheExtent: cacheExtent,
      maxPaintExtent: childExtent,
      hitTestExtent: paintedChildSize,
      hasVisualOverflow:
          childExtent > constraints.remainingPaintExtent ||
          constraints.scrollOffset > 0.0,
    );
    geometry = resolvedGeometry;

    final effectiveAxisDirection = applyGrowthDirectionToAxisDirection(
      constraints.axisDirection,
      constraints.growthDirection,
    );
    _effectiveAxisDirection = effectiveAxisDirection;

    final paintOffset = switch (effectiveAxisDirection) {
      .up => Offset(
        0.0,
        resolvedGeometry.paintExtent +
            constraints.scrollOffset -
            resolvedGeometry.scrollExtent,
      ),
      .left => Offset(
        resolvedGeometry.paintExtent +
            constraints.scrollOffset -
            resolvedGeometry.scrollExtent,
        0.0,
      ),
      .right => Offset(-constraints.scrollOffset, 0.0),
      .down => Offset(0.0, -constraints.scrollOffset),
    };
    _boxPaintOffset = paintOffset;
    _childParentData(child).paintOffset = paintOffset;
  }

  void _applyInnerGeometry(
    SliverGeometry innerGeometry,
    SliverPassthroughHostHandle handle, {
    double? resolvedCrossAxisExtent,
  }) {
    final constraints = this.constraints;
    final overlapAdjustment = _clipOverlap && constraints.overlap > 0.0
        ? clampDouble(
            constraints.overlap - innerGeometry.paintOrigin,
            0.0,
            innerGeometry.paintExtent,
          )
        : 0.0;
    final boxMainAxisExtent = math.max(
      0.0,
      innerGeometry.paintExtent - overlapAdjustment,
    );
    _overlapAdjustment = overlapAdjustment;
    _boxMainAxisExtent = boxMainAxisExtent;

    handle.updateHostMetrics(
      overlapAdjustment: overlapAdjustment,
      boxMainAxisExtent: boxMainAxisExtent,
      innerGeometry: innerGeometry,
    );

    final innerCrossAxisExtent = innerGeometry.crossAxisExtent;
    final crossAxisExtent = resolvedCrossAxisExtent != null
        ? clampDouble(resolvedCrossAxisExtent, 0.0, constraints.crossAxisExtent)
        : innerCrossAxisExtent != null
        ? clampDouble(
            innerCrossAxisExtent + handle.targetCrossAxisDelta,
            0.0,
            constraints.crossAxisExtent,
          )
        : null;

    geometry = .new(
      scrollExtent: innerGeometry.scrollExtent,
      paintOrigin: innerGeometry.paintOrigin,
      paintExtent: innerGeometry.paintExtent,
      layoutExtent: innerGeometry.layoutExtent,
      maxPaintExtent: innerGeometry.maxPaintExtent,
      maxScrollObstructionExtent: innerGeometry.maxScrollObstructionExtent,
      crossAxisExtent: crossAxisExtent,
      hitTestExtent: innerGeometry.hitTestExtent,
      visible: innerGeometry.visible,
      hasVisualOverflow: innerGeometry.hasVisualOverflow,
      cacheExtent: innerGeometry.cacheExtent,
    );
  }

  BoxConstraints _createBoxConstraints({
    required bool hasConstrainedCrossAxis,
  }) {
    final constraints = this.constraints;
    final crossAxisExtent = constraints.crossAxisExtent;
    final mainAxisExtent = _boxMainAxisExtent;
    // Keep constraints non-tight whenever crossAxisExtent > 0 so the direct
    // box child is not turned into a relayout boundary and cross-axis updates
    // (such as Padding changes or Flex rails) invalidate this sliver
    // synchronously in the same frame. When the inner sliver constrains its
    // own cross-axis extent (e.g. SliverConstrainedCrossAxis), allow the box
    // wrapper to shrink-wrap along the cross axis up to crossAxisExtent.
    final minCrossAxisExtent = !hasConstrainedCrossAxis && mainAxisExtent > 0.0
        ? crossAxisExtent
        : 0.0;
    return switch (constraints.axis) {
      .vertical => .new(
        minWidth: minCrossAxisExtent,
        maxWidth: crossAxisExtent,
        minHeight: 0.0,
        maxHeight: mainAxisExtent,
      ),
      .horizontal => .new(
        minWidth: 0.0,
        maxWidth: mainAxisExtent,
        minHeight: minCrossAxisExtent,
        maxHeight: crossAxisExtent,
      ),
    };
  }

  Offset _resolvePassthroughBoxPaintOffset({
    required Size childSize,
    required AxisDirection effectiveAxisDirection,
  }) {
    final paintExtent = geometry!.paintExtent;
    return switch (effectiveAxisDirection) {
      .down => Offset(0.0, _overlapAdjustment),
      .right => Offset(_overlapAdjustment, 0.0),
      .up => Offset(0.0, paintExtent - childSize.height - _overlapAdjustment),
      .left => Offset(paintExtent - childSize.width - _overlapAdjustment, 0.0),
    };
  }

  void _performPassthroughLayout(
    RenderBox child,
    SliverPassthroughHostHandle handle,
  ) {
    final constraints = this.constraints;
    final previousBoxPaintOffset = _boxPaintOffset;
    final previousEffectiveAxisDirection = _effectiveAxisDirection;

    final initialGeometry = handle.layoutTargetSliver(constraints);
    if (initialGeometry.scrollOffsetCorrection != null) {
      _applyScrollOffsetCorrection(initialGeometry, handle);
      return;
    }

    var appliedInnerGeometry = initialGeometry;
    _applyInnerGeometry(appliedInnerGeometry, handle);

    const maxLayoutPasses = 4;
    late Size childSize;
    for (var pass = 0; pass < maxLayoutPasses; pass++) {
      handle.resetTargetDidReLayout();
      childSize = BoxChildLayoutStrategy.wet.layoutChildForSize(
        child,
        _createBoxConstraints(
          hasConstrainedCrossAxis: appliedInnerGeometry.crossAxisExtent != null,
        ),
      );

      if (!handle.hasTarget) {
        // An intermediate LayoutBuilder unmounted BoxToSliverPassthrough during
        // this pass; transition immediately to fallback box layout.
        _performFallbackBoxLayout(child, handle);
        return;
      }

      if (!handle.consumeTargetDidReLayout()) {
        break;
      }

      final updatedGeometry = handle.targetSliverGeometry;
      if (updatedGeometry == null) {
        break;
      }

      if (updatedGeometry.scrollOffsetCorrection != null) {
        _applyScrollOffsetCorrection(updatedGeometry, handle);
        return;
      }

      final previousBoxMainAxisExtent = _boxMainAxisExtent;
      final hadConstrainedCrossAxis =
          appliedInnerGeometry.crossAxisExtent != null;
      appliedInnerGeometry = updatedGeometry;
      _applyInnerGeometry(appliedInnerGeometry, handle);
      if (_boxMainAxisExtent == previousBoxMainAxisExtent &&
          (appliedInnerGeometry.crossAxisExtent != null) ==
              hadConstrainedCrossAxis) {
        break;
      }
    }

    if (appliedInnerGeometry.crossAxisExtent != null) {
      final childCrossAxisExtent = switch (constraints.axis) {
        .vertical => childSize.width,
        .horizontal => childSize.height,
      };
      _applyInnerGeometry(
        appliedInnerGeometry,
        handle,
        resolvedCrossAxisExtent: childCrossAxisExtent,
      );
    }

    _isPassthroughLayout = true;

    final effectiveAxisDirection = applyGrowthDirectionToAxisDirection(
      constraints.axisDirection,
      constraints.growthDirection,
    );
    _effectiveAxisDirection = effectiveAxisDirection;

    final boxPaintOffset = _resolvePassthroughBoxPaintOffset(
      childSize: childSize,
      effectiveAxisDirection: effectiveAxisDirection,
    );
    _boxPaintOffset = boxPaintOffset;
    _childParentData(child).paintOffset = boxPaintOffset;
    handle.updateHostBoxPaintOffset(boxPaintOffset);

    if (previousEffectiveAxisDirection != null &&
        (boxPaintOffset != previousBoxPaintOffset ||
            effectiveAxisDirection != previousEffectiveAxisDirection)) {
      handle.notifyTargetPaintOffsetChanged();
    }
  }

  bool _debugAssertHostValidForLayout(SliverPassthroughHostHandle handle) {
    assert(() {
      try {
        return handle.debugAssertValidForLayout(this);
      } catch (_) {
        geometry = .zero;
        rethrow;
      }
    }());
    return true;
  }

  @override
  void performLayout() {
    final child = this.child;
    final handle = _linkHandle;

    if (child == null) {
      _resetLayoutMetrics(handle);
      geometry = .zero;
      return;
    }

    if (handle == null) {
      _performFallbackBoxLayout(child, null);
      return;
    }

    assert(_debugAssertHostValidForLayout(handle));

    handle.beginHostLayout(constraints);
    try {
      if (!handle.hasTarget) {
        _performFallbackBoxLayout(child, handle, stopIfTargetAttached: true);
        if (!handle.hasTarget) {
          return;
        }
        assert(_debugAssertHostValidForLayout(handle));
      }

      _performPassthroughLayout(child, handle);
    } finally {
      handle.endHostLayout();
    }
  }

  @override
  double childMainAxisPosition(RenderBox child) {
    assert(child == this.child);
    return _isPassthroughLayout
        ? _overlapAdjustment
        : -constraints.scrollOffset;
  }

  @override
  double? childScrollOffset(RenderObject child) {
    assert(child.parent == this);
    return _isPassthroughLayout
        ? constraints.scrollOffset + _overlapAdjustment
        : 0.0;
  }

  @override
  void applyPaintTransform(covariant RenderBox child, Matrix4 transform) {
    assert(child == this.child);
    _childParentData(child).applyPaintTransform(transform);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    final geometry = this.geometry;
    if (child == null || geometry == null || !geometry.visible) return;
    if (_isPassthroughLayout && _boxMainAxisExtent <= 0.0) return;
    context.paintChild(child, offset + _childParentData(child).paintOffset);
  }

  @override
  bool hitTestChildren(
    SliverHitTestResult result, {
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) {
    final child = this.child;
    final geometry = this.geometry;
    if (child == null || geometry == null || geometry.hitTestExtent <= 0.0) {
      return false;
    }
    if (_isPassthroughLayout && _boxMainAxisExtent <= 0.0) {
      return false;
    }
    return hitTestBoxChild(
      .wrap(result),
      child,
      mainAxisPosition: mainAxisPosition,
      crossAxisPosition: crossAxisPosition,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<SliverPassthroughLink>(
          "link",
          link,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          "clipOverlap",
          clipOverlap,
          defaultValue: true,
        ),
      )
      ..add(
        DoubleProperty(
          "overlapAdjustment",
          _overlapAdjustment,
          defaultValue: 0.0,
        ),
      )
      ..add(
        DoubleProperty(
          "boxMainAxisExtent",
          _boxMainAxisExtent,
          defaultValue: 0.0,
        ),
      );
  }
}

// /////////////////////////////////////////////////////////////////////////////
// BoxToSliverPassthrough (Box -> Sliver Target)
// /////////////////////////////////////////////////////////////////////////////

/// A box widget that hosts a [sliver] inside an ancestor [SliverPassthrough],
/// resuming the sliver layout protocol where the ancestor [SliverPassthrough]
/// transitioned into box layout.
///
/// Intermediate box widgets placed between [SliverPassthrough] and
/// [BoxToSliverPassthrough] can clip, decorate, paint borders, or apply
/// cross-axis insets (such as horizontal padding or a side rail) around the
/// scrolling sliver. For main-axis padding that scrolls with the sliver
/// content, wrap [sliver] with [SliverPadding].
///
/// If [link] is omitted, this widget binds automatically to the
/// [SliverPassthroughLink] scoped by the nearest ancestor [SliverPassthrough].
class const BoxToSliverPassthrough({
  super.key,
  final SliverPassthroughLink? link,
  required final Widget sliver,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final effectiveLink = link ?? SliverPassthroughLink.of(context);
    return _BoxToSliverPassthrough(
      link: effectiveLink,
      child: _SliverPassthroughProxy(
        link: effectiveLink,
        sliver: _SliverPassthroughScope(link: null, child: sliver),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<SliverPassthroughLink>(
        "link",
        link,
        defaultValue: null,
      ),
    );
  }
}

class const _BoxToSliverPassthrough({
  required final SliverPassthroughLink link,
  required Widget super.child,
}) extends SingleChildRenderObjectWidget {
  @override
  RenderBoxToSliverPassthrough createRenderObject(BuildContext context) =>
      .new(link: link);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderBoxToSliverPassthrough renderObject,
  ) {
    renderObject.link = link;
  }
}

/// Render object for [BoxToSliverPassthrough].
class RenderBoxToSliverPassthrough({
  var SliverPassthroughLink? _link,
  // ignore: use_declaring_parameters
  RenderSliver? child,
}) extends RenderBox
    with RenderObjectWithChildMixin<RenderSliver>
    implements SliverPassthroughTargetClient {
  this {
    this.child = child;
  }

  SliverPassthroughTargetHandle? _linkHandle;

  /// The [SliverPassthroughLink] connecting this box target to a matching
  /// [RenderSliverPassthrough] host.
  SliverPassthroughLink? get link => _link;

  set link(SliverPassthroughLink? value) {
    if (_link == value) return;
    _linkHandle?.dispose();
    _linkHandle = null;
    _lastCrossAxisExtent = null;
    _crossAxisDelta = 0.0;
    _didReLayoutCrossAxis = false;
    _link = value;
    if (value != null && attached) {
      _linkHandle = value.registerTarget(this);
    }
    markNeedsLayout();
  }

  var _crossAxisDelta = 0.0;
  double? _lastCrossAxisExtent;
  var _didReLayoutCrossAxis = false;

  @override
  bool get ensureSemantics => child?.ensureSemantics ?? false;

  @override
  double get centerOffsetAdjustment => child?.centerOffsetAdjustment ?? 0.0;

  @override
  SliverGeometry? get sliverGeometry => child?.geometry;

  @override
  double get crossAxisDelta => _crossAxisDelta;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    assert(_linkHandle == null);
    if (_link case final link?) {
      _linkHandle = link.registerTarget(this);
    }
  }

  @override
  void detach() {
    _linkHandle?.dispose();
    _linkHandle = null;
    _lastCrossAxisExtent = null;
    _crossAxisDelta = 0.0;
    _didReLayoutCrossAxis = false;
    super.detach();
  }

  @override
  void dispose() {
    _linkHandle?.dispose();
    _linkHandle = null;
    super.dispose();
  }

  @override
  void markNeedsLayout() {
    super.markNeedsLayout();
    _linkHandle?.onTargetNeedsLayout();
  }

  @override
  void setupParentData(RenderObject child) {
    if (child.parentData is! SliverPhysicalParentData) {
      child.parentData = SliverPhysicalParentData();
    }
  }

  @override
  bool debugAssertValidAncestor(RenderObject hostRenderObject) {
    assert(() {
      var ancestor = parent;
      while (ancestor != null) {
        if (identical(ancestor, hostRenderObject)) {
          return true;
        }
        if (ancestor is RenderAbstractViewport) {
          throw FlutterError.fromParts(<DiagnosticsNode>[
            ErrorSummary(
              "BoxToSliverPassthrough cannot span across a RenderAbstractViewport.",
            ),
            ErrorDescription(
              "A RenderAbstractViewport ($ancestor) was encountered between "
              "$this and its linked SliverPassthrough host ($hostRenderObject).",
            ),
            ErrorHint(
              "Each SliverPassthrough and BoxToSliverPassthrough pair must "
              "reside within the same viewport without an intervening scroll "
              "view.",
            ),
          ]);
        }
        ancestor = ancestor.parent;
      }
      throw FlutterError.fromParts(<DiagnosticsNode>[
        ErrorSummary(
          "BoxToSliverPassthrough is not a descendant of its linked "
          "SliverPassthrough host.",
        ),
        ErrorDescription(
          "Could not find host $hostRenderObject among the ancestors of $this.",
        ),
        ErrorHint(
          "Ensure that BoxToSliverPassthrough is placed inside the box "
          "subtree of the SliverPassthrough using the same "
          "SliverPassthroughLink.",
        ),
      ]);
    }());
    return true;
  }

  bool _debugThrowIfNotCheckingIntrinsics() {
    assert(() {
      if (!RenderObject.debugCheckingIntrinsics) {
        throw FlutterError.fromParts(<DiagnosticsNode>[
          ErrorSummary(
            "$runtimeType does not support returning intrinsic dimensions.",
          ),
          ErrorDescription(
            "Calculating intrinsic dimensions would require eagerly measuring "
            "the hosted sliver, defeating lazy sliver layout.",
          ),
        ]);
      }
      return true;
    }());
    return true;
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    assert(_debugThrowIfNotCheckingIntrinsics());
    return 0.0;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    assert(_debugThrowIfNotCheckingIntrinsics());
    return 0.0;
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    assert(_debugThrowIfNotCheckingIntrinsics());
    return 0.0;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    assert(_debugThrowIfNotCheckingIntrinsics());
    return 0.0;
  }

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) => null;

  Size _computeSize(BoxConstraints constraints) {
    final handle = _linkHandle;
    if (handle != null && handle.hasHostLaidOut) {
      final outerConstraints = handle.outerConstraints;
      if (outerConstraints != null) {
        final preferredCrossAxisExtent =
            child?.geometry?.crossAxisExtent ??
            outerConstraints.crossAxisExtent;
        final preferredSize = switch (outerConstraints.axis) {
          .vertical => Size(
            preferredCrossAxisExtent,
            handle.hostBoxMainAxisExtent,
          ),
          .horizontal => Size(
            handle.hostBoxMainAxisExtent,
            preferredCrossAxisExtent,
          ),
        };
        return constraints.constrain(preferredSize);
      }
    }
    return constraints.smallest;
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _computeSize(constraints);

  @override
  SliverGeometry layoutSliver(SliverConstraints outerConstraints) {
    final child = this.child;
    if (child == null) return .zero;
    final predictedCrossAxisExtent = math.max(
      0.0,
      outerConstraints.crossAxisExtent - _crossAxisDelta,
    );
    _lastCrossAxisExtent = predictedCrossAxisExtent;
    SliverChildLayoutStrategy.wet.layoutChild(
      child,
      outerConstraints.copyWith(crossAxisExtent: predictedCrossAxisExtent),
    );
    return child.geometry ?? .zero;
  }

  @override
  void resetDidReLayoutCrossAxis() {
    _didReLayoutCrossAxis = false;
  }

  @override
  bool consumeDidReLayoutCrossAxis() {
    final result = _didReLayoutCrossAxis;
    _didReLayoutCrossAxis = false;
    return result;
  }

  @override
  void onHostPaintOffsetChanged() {
    if (!attached) return;
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  @override
  void performLayout() {
    size = _computeSize(constraints);

    final child = this.child;
    final handle = _linkHandle;
    if (child == null || handle == null || !handle.hasHostLaidOut) return;

    final outerConstraints = handle.outerConstraints;
    if (outerConstraints == null) return;

    handle.beginTargetLayout();
    try {
      final boxCrossAxisExtent = switch (outerConstraints.axis) {
        .vertical => size.width,
        .horizontal => size.height,
      };
      final availableCrossAxisExtent = switch (outerConstraints.axis) {
        .vertical =>
          constraints.hasBoundedWidth ? constraints.maxWidth : size.width,
        .horizontal =>
          constraints.hasBoundedHeight ? constraints.maxHeight : size.height,
      };
      final observedDelta = child.geometry?.crossAxisExtent != null
          ? outerConstraints.crossAxisExtent - availableCrossAxisExtent
          : outerConstraints.crossAxisExtent - boxCrossAxisExtent;
      final crossAxisChanged =
          _lastCrossAxisExtent != boxCrossAxisExtent ||
          _crossAxisDelta != observedDelta ||
          child.geometry == null;

      _crossAxisDelta = observedDelta;
      _lastCrossAxisExtent = boxCrossAxisExtent;

      SliverChildLayoutStrategy.wet.layoutChild(
        child,
        outerConstraints.copyWith(crossAxisExtent: boxCrossAxisExtent),
      );

      if (crossAxisChanged) {
        if (handle.isPerformingHostLayout) {
          _didReLayoutCrossAxis = true;
        } else {
          handle.onTargetCrossAxisChanged(child.geometry);
        }
      }
    } finally {
      handle.endTargetLayout();
    }
  }

  Offset get _sliverPaintOffset {
    final handle = _linkHandle;
    if (handle == null || !handle.hasHostLaidOut) return .zero;
    final hostPaintOffset = handle.hostBoxPaintOffset;
    return hostPaintOffset == .zero ? .zero : -hostPaintOffset;
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    final paintOffset = _sliverPaintOffset;
    if (paintOffset != .zero) {
      transform.translateByDouble(paintOffset.dx, paintOffset.dy, 0.0, 1.0);
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null || size.isEmpty) return;
    final geometry = child.geometry;
    if (geometry == null || !geometry.visible) return;
    context.paintChild(child, offset + _sliverPaintOffset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    final handle = _linkHandle;
    if (child == null ||
        handle == null ||
        !handle.hasHostLaidOut ||
        size.isEmpty) {
      return false;
    }
    final outerConstraints = handle.outerConstraints;
    final geometry = child.geometry;
    if (outerConstraints == null ||
        geometry == null ||
        geometry.hitTestExtent <= 0.0) {
      return false;
    }

    final paintOffset = _sliverPaintOffset;
    final (
      mainAxisPosition,
      crossAxisPosition,
    ) = switch (applyGrowthDirectionToAxisDirection(
      outerConstraints.axisDirection,
      outerConstraints.growthDirection,
    )) {
      .down => (position.dy - paintOffset.dy, position.dx),
      .right => (position.dx - paintOffset.dx, position.dy),
      .up => (
        geometry.paintExtent - (position.dy - paintOffset.dy),
        position.dx,
      ),
      .left => (
        geometry.paintExtent - (position.dx - paintOffset.dx),
        position.dy,
      ),
    };

    if (paintOffset == .zero) {
      return child.hitTest(
        .wrap(result),
        mainAxisPosition: mainAxisPosition,
        crossAxisPosition: crossAxisPosition,
      );
    }

    return result.addWithOutOfBandPosition(
      paintOffset: paintOffset,
      hitTest: (result) => child.hitTest(
        .wrap(result),
        mainAxisPosition: mainAxisPosition,
        crossAxisPosition: crossAxisPosition,
      ),
    );
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    final child = this.child;
    if (child == null) return;
    final geometry = child.geometry;
    if (geometry == null) return;
    if (geometry.visible ||
        geometry.cacheExtent > 0.0 ||
        child.ensureSemantics) {
      visitor(child);
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<SliverPassthroughLink>(
          "link",
          link,
          defaultValue: null,
        ),
      )
      ..add(
        DoubleProperty("crossAxisDelta", _crossAxisDelta, defaultValue: 0.0),
      );
  }
}

// /////////////////////////////////////////////////////////////////////////////
// Internal Sliver Invalidation Proxy
// /////////////////////////////////////////////////////////////////////////////

/// Internal proxy sliver created by [BoxToSliverPassthrough] to act as a
/// relayout boundary during early sliver layout while forwarding dirty
/// notifications to the connected [SliverPassthroughLink].
class const _SliverPassthroughProxy({
  required final SliverPassthroughLink link,
  required Widget sliver,
}) extends SingleChildRenderObjectWidget {
  this : super(child: sliver);

  @override
  _RenderSliverPassthroughProxy createRenderObject(BuildContext context) =>
      .new(link: link);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSliverPassthroughProxy renderObject,
  ) {
    renderObject.link = link;
  }
}

class _RenderSliverPassthroughProxy({var SliverPassthroughLink? _link})
    extends RenderProxySliver
    implements SliverPassthroughProxyClient {
  SliverPassthroughProxyHandle? _linkHandle;

  SliverPassthroughLink? get link => _link;

  set link(SliverPassthroughLink? value) {
    if (_link == value) return;
    _linkHandle?.dispose();
    _linkHandle = null;
    _link = value;
    if (value != null && attached) {
      _linkHandle = value.registerProxy(this);
    }
    markNeedsLayout();
  }

  @override
  bool get ensureSemantics => child?.ensureSemantics ?? super.ensureSemantics;

  @override
  double get centerOffsetAdjustment =>
      child?.centerOffsetAdjustment ?? super.centerOffsetAdjustment;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    assert(_linkHandle == null);
    if (_link case final link?) {
      _linkHandle = link.registerProxy(this);
    }
  }

  @override
  void detach() {
    _linkHandle?.dispose();
    _linkHandle = null;
    super.detach();
  }

  @override
  void dispose() {
    _linkHandle?.dispose();
    _linkHandle = null;
    super.dispose();
  }

  @override
  void markNeedsLayout() {
    super.markNeedsLayout();
    _linkHandle?.onProxyNeedsLayout();
  }
}
