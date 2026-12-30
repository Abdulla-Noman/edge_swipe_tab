import 'package:flutter/widgets.dart';

/// Snapshot emitted during horizontal scroll interactions inside
/// [EdgeSwipeTabBridge]. Useful for telemetry overlays or gesture debugging.
class EdgeSwipeTelemetry {
  const EdgeSwipeTelemetry({
    required this.pixels,
    required this.maxScrollExtent,
    required this.startedAtStartEdge,
    required this.startedAtEndEdge,
    required this.accumulatedPull,
  });

  final double pixels;
  final double maxScrollExtent;
  final bool startedAtStartEdge;
  final bool startedAtEndEdge;
  final double accumulatedPull;
}

/// Bridges a horizontally scrollable child (such as a source code viewer or wide
/// data table) with an outer [TabBarView] or [PageView].
///
/// Only triggers [onSwipeStartEdge] or [onSwipeEndEdge] when the active user
/// drag gesture *started* at that boundary and crosses [swipeThreshold].
/// Returning from a deep horizontal scroll back to offset 0 stops cleanly
/// without accidentally switching tabs.
class EdgeSwipeTabBridge extends StatefulWidget {
  const EdgeSwipeTabBridge({
    super.key,
    required this.child,
    this.onSwipeStartEdge,
    this.onSwipeEndEdge,
    this.swipeThreshold = 48.0,
    this.edgeTolerance = 1.0,
    this.enabled = true,
    this.onTelemetryChanged,
  })  : assert(swipeThreshold > 0, 'swipeThreshold must be positive'),
        assert(edgeTolerance >= 0, 'edgeTolerance cannot be negative');

  /// The widget subtree containing one or more horizontal [Scrollable]s.
  final Widget child;

  /// Called when the user starts dragging at the start edge (`pixels <= edgeTolerance`)
  /// and pulls beyond [swipeThreshold] in the overscroll direction.
  final VoidCallback? onSwipeStartEdge;

  /// Called when the user starts dragging at the end edge
  /// (`pixels >= maxScrollExtent - edgeTolerance`) and pulls beyond [swipeThreshold].
  final VoidCallback? onSwipeEndEdge;

  /// Minimum cumulative overscroll distance in logical pixels before firing.
  final double swipeThreshold;

  /// Tolerance around scroll boundaries to account for sub-pixel rounding.
  final double edgeTolerance;

  /// Disables edge interception when false while keeping child scrolling intact.
  final bool enabled;

  /// Optional observer invoked whenever edge state or pull distance updates.
  final ValueChanged<EdgeSwipeTelemetry>? onTelemetryChanged;

  @override
  State<EdgeSwipeTabBridge> createState() => _EdgeSwipeTabBridgeState();
}

class _EdgeSwipeTabBridgeState extends State<EdgeSwipeTabBridge> {
  bool _startedAtStartEdge = false;
  bool _startedAtEndEdge = false;
  double _accumulatedPull = 0.0;

  void _reset() {
    _startedAtStartEdge = false;
    _startedAtEndEdge = false;
    _accumulatedPull = 0.0;
  }

  void _emit(ScrollMetrics metrics) {
    final listener = widget.onTelemetryChanged;
    if (listener == null) return;
    listener(
      EdgeSwipeTelemetry(
        pixels: metrics.pixels,
        maxScrollExtent: metrics.maxScrollExtent,
        startedAtStartEdge: _startedAtStartEdge,
        startedAtEndEdge: _startedAtEndEdge,
        accumulatedPull: _accumulatedPull,
      ),
    );
  }

  bool _handleNotification(ScrollNotification notification) {
    if (!widget.enabled || notification.metrics.axis != Axis.horizontal) {
      return false;
    }

    final metrics = notification.metrics;

    if (notification is ScrollStartNotification) {
      final isUserDrag = notification.dragDetails != null;
      _startedAtStartEdge =
          isUserDrag && metrics.pixels <= metrics.minScrollExtent + widget.edgeTolerance;
      _startedAtEndEdge =
          isUserDrag && metrics.pixels >= metrics.maxScrollExtent - widget.edgeTolerance;
      _accumulatedPull = 0.0;
      _emit(metrics);
      return false;
    }

    if (notification is OverscrollNotification) {
      if (notification.dragDetails == null) {
        _reset();
        _emit(metrics);
        return false;
      }

      if (_startedAtStartEdge &&
          notification.overscroll < 0 &&
          widget.onSwipeStartEdge != null) {
        _accumulatedPull += -notification.overscroll;
        _emit(metrics);
        if (_accumulatedPull >= widget.swipeThreshold) {
          _reset();
          widget.onSwipeStartEdge!();
        }
      } else if (_startedAtEndEdge &&
          notification.overscroll > 0 &&
          widget.onSwipeEndEdge != null) {
        _accumulatedPull += notification.overscroll;
        _emit(metrics);
        if (_accumulatedPull >= widget.swipeThreshold) {
          _reset();
          widget.onSwipeEndEdge!();
        }
      }
      return false;
    }

    if (notification is ScrollUpdateNotification) {
      if (_startedAtStartEdge &&
          metrics.pixels > metrics.minScrollExtent + widget.edgeTolerance) {
        _startedAtStartEdge = false;
        _accumulatedPull = 0.0;
      }
      if (_startedAtEndEdge &&
          metrics.pixels < metrics.maxScrollExtent - widget.edgeTolerance) {
        _startedAtEndEdge = false;
        _accumulatedPull = 0.0;
      }
      _emit(metrics);
      return false;
    }

    if (notification is ScrollEndNotification) {
      _reset();
      _emit(metrics);
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: _handleNotification,
      child: widget.child,
    );
  }
}
