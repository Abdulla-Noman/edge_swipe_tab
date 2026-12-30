import 'package:flutter/widgets.dart';

import 'edge_swipe_indicator.dart';
import 'edge_swipe_telemetry.dart';

/// Bridges a scrollable child (such as a horizontal source code viewer, wide
/// data table, or nested feed) with an outer `TabBarView` or [PageView].
///
/// Supports both Android-style [ClampingScrollPhysics] (via
/// [OverscrollNotification]) and iOS/macOS-style [BouncingScrollPhysics] (via
/// out-of-range [ScrollUpdateNotification] offsets).
///
/// Only triggers [onSwipeStartEdge] or [onSwipeEndEdge] when the active user
/// drag gesture *started* at that boundary and crosses [swipeThreshold].
/// Returning from a deep scroll back to the boundary stops cleanly without
/// accidentally switching tabs or pages.
class EdgeSwipeTabBridge extends StatefulWidget {
  /// Creates an edge-guarded scroll-to-tab swipe bridge.
  const EdgeSwipeTabBridge({
    super.key,
    required this.child,
    this.onSwipeStartEdge,
    this.onSwipeEndEdge,
    this.axis = Axis.horizontal,
    this.swipeThreshold = 48.0,
    this.edgeTolerance = 1.0,
    this.enabled = true,
    this.showEdgeIndicator = false,
    this.indicatorColor = const Color(0xFF027DFD),
    this.onTelemetryChanged,
  })  : assert(swipeThreshold > 0, 'swipeThreshold must be positive'),
        assert(edgeTolerance >= 0, 'edgeTolerance cannot be negative');

  /// Convenience constructor wired directly to an outer [PageController].
  ///
  /// Swiping past the start edge animates to [PageController.previousPage], and
  /// swiping past the end edge animates to [PageController.nextPage].
  factory EdgeSwipeTabBridge.forPageController({
    Key? key,
    required PageController controller,
    required Widget child,
    Duration duration = const Duration(milliseconds: 280),
    Curve curve = Curves.easeOutCubic,
    Axis axis = Axis.horizontal,
    double swipeThreshold = 48.0,
    double edgeTolerance = 1.0,
    bool enabled = true,
    bool showEdgeIndicator = false,
    Color indicatorColor = const Color(0xFF027DFD),
    ValueChanged<EdgeSwipeTelemetry>? onTelemetryChanged,
  }) {
    return EdgeSwipeTabBridge(
      key: key,
      axis: axis,
      swipeThreshold: swipeThreshold,
      edgeTolerance: edgeTolerance,
      enabled: enabled,
      showEdgeIndicator: showEdgeIndicator,
      indicatorColor: indicatorColor,
      onTelemetryChanged: onTelemetryChanged,
      onSwipeStartEdge: () {
        if (controller.hasClients) {
          controller.previousPage(duration: duration, curve: curve);
        }
      },
      onSwipeEndEdge: () {
        if (controller.hasClients) {
          controller.nextPage(duration: duration, curve: curve);
        }
      },
      child: child,
    );
  }

  /// The widget subtree containing one or more [Scrollable]s along [axis].
  final Widget child;

  /// Fired when a drag that began at `minScrollExtent` pulls past [swipeThreshold].
  final VoidCallback? onSwipeStartEdge;

  /// Fired when a drag that began at `maxScrollExtent` pulls past [swipeThreshold].
  final VoidCallback? onSwipeEndEdge;

  /// Scroll axis monitored by this bridge (defaults to [Axis.horizontal]).
  final Axis axis;

  /// Minimum cumulative overscroll distance in logical pixels before firing.
  final double swipeThreshold;

  /// Sub-pixel tolerance around `minScrollExtent` and `maxScrollExtent`.
  final double edgeTolerance;

  /// Disables edge interception when false while leaving child scrolling intact.
  final bool enabled;

  /// Renders a subtle visual pull bar along the active boundary while dragging.
  final bool showEdgeIndicator;

  /// Accent color used when [showEdgeIndicator] is true.
  final Color indicatorColor;

  /// Optional observer invoked whenever scroll boundary state or pull updates.
  final ValueChanged<EdgeSwipeTelemetry>? onTelemetryChanged;

  @override
  State<EdgeSwipeTabBridge> createState() => _EdgeSwipeTabBridgeState();
}

class _EdgeSwipeTabBridgeState extends State<EdgeSwipeTabBridge> {
  bool _startedAtStartEdge = false;
  bool _startedAtEndEdge = false;
  double _accumulatedPull = 0.0;

  void _reset() {
    final hadPull = _accumulatedPull > 0;
    _startedAtStartEdge = false;
    _startedAtEndEdge = false;
    _accumulatedPull = 0.0;
    if (hadPull && widget.showEdgeIndicator && mounted) {
      setState(() {});
    }
  }

  void _updatePull(double nextPull, ScrollMetrics metrics) {
    _accumulatedPull = nextPull;
    _emit(metrics);
    if (widget.showEdgeIndicator && mounted) {
      setState(() {});
    }
  }

  void _emit(ScrollMetrics metrics) {
    final listener = widget.onTelemetryChanged;
    if (listener == null) return;
    listener(
      EdgeSwipeTelemetry(
        pixels: metrics.pixels,
        minScrollExtent: metrics.minScrollExtent,
        maxScrollExtent: metrics.maxScrollExtent,
        startedAtStartEdge: _startedAtStartEdge,
        startedAtEndEdge: _startedAtEndEdge,
        accumulatedPull: _accumulatedPull,
        threshold: widget.swipeThreshold,
      ),
    );
  }

  bool _handleNotification(ScrollNotification notification) {
    if (!widget.enabled || notification.metrics.axis != widget.axis) {
      return false;
    }

    final metrics = notification.metrics;

    if (notification is ScrollStartNotification) {
      final isUserDrag = notification.dragDetails != null;
      _startedAtStartEdge = isUserDrag &&
          metrics.pixels <= metrics.minScrollExtent + widget.edgeTolerance;
      _startedAtEndEdge = isUserDrag &&
          metrics.pixels >= metrics.maxScrollExtent - widget.edgeTolerance;
      _accumulatedPull = 0.0;
      _emit(metrics);
      return false;
    }

    // Android / ClampingScrollPhysics path
    if (notification is OverscrollNotification) {
      if (notification.dragDetails == null) {
        _reset();
        _emit(metrics);
        return false;
      }

      if (_startedAtStartEdge &&
          notification.overscroll < 0 &&
          widget.onSwipeStartEdge != null) {
        _updatePull(_accumulatedPull + (-notification.overscroll), metrics);
        if (_accumulatedPull >= widget.swipeThreshold) {
          _reset();
          widget.onSwipeStartEdge!();
        }
      } else if (_startedAtEndEdge &&
          notification.overscroll > 0 &&
          widget.onSwipeEndEdge != null) {
        _updatePull(_accumulatedPull + notification.overscroll, metrics);
        if (_accumulatedPull >= widget.swipeThreshold) {
          _reset();
          widget.onSwipeEndEdge!();
        }
      }
      return false;
    }

    // iOS / macOS BouncingScrollPhysics path + boundary exit check
    if (notification is ScrollUpdateNotification) {
      final isUserDrag = notification.dragDetails != null;

      if (isUserDrag &&
          _startedAtStartEdge &&
          metrics.pixels < metrics.minScrollExtent &&
          widget.onSwipeStartEdge != null) {
        final bouncePull = metrics.minScrollExtent - metrics.pixels;
        _updatePull(bouncePull, metrics);
        if (_accumulatedPull >= widget.swipeThreshold) {
          _reset();
          widget.onSwipeStartEdge!();
        }
        return false;
      }

      if (isUserDrag &&
          _startedAtEndEdge &&
          metrics.pixels > metrics.maxScrollExtent &&
          widget.onSwipeEndEdge != null) {
        final bouncePull = metrics.pixels - metrics.maxScrollExtent;
        _updatePull(bouncePull, metrics);
        if (_accumulatedPull >= widget.swipeThreshold) {
          _reset();
          widget.onSwipeEndEdge!();
        }
        return false;
      }

      if (_startedAtStartEdge &&
          metrics.pixels > metrics.minScrollExtent + widget.edgeTolerance) {
        _startedAtStartEdge = false;
        _updatePull(0.0, metrics);
        return false;
      }
      if (_startedAtEndEdge &&
          metrics.pixels < metrics.maxScrollExtent - widget.edgeTolerance) {
        _startedAtEndEdge = false;
        _updatePull(0.0, metrics);
        return false;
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
    final listener = NotificationListener<ScrollNotification>(
      onNotification: _handleNotification,
      child: widget.child,
    );

    if (!widget.showEdgeIndicator) {
      return listener;
    }

    final boundary = _accumulatedPull <= 0
        ? EdgeSwipeBoundary.none
        : _startedAtStartEdge
            ? EdgeSwipeBoundary.start
            : _startedAtEndEdge
                ? EdgeSwipeBoundary.end
                : EdgeSwipeBoundary.none;
    final progress = (_accumulatedPull / widget.swipeThreshold).clamp(0.0, 1.0);

    return Stack(
      fit: StackFit.passthrough,
      children: [
        listener,
        Positioned.fill(
          child: EdgeSwipePullIndicator(
            axis: widget.axis,
            boundary: boundary,
            progress: progress,
            color: widget.indicatorColor,
          ),
        ),
      ],
    );
  }
}
