/// Which scroll boundary is actively being pulled.
enum EdgeSwipeBoundary {
  /// No edge pull is in progress.
  none,

  /// Pulling past `minScrollExtent` (left in LTR, right in RTL, or top vertically).
  start,

  /// Pulling past `maxScrollExtent` (right in LTR, left in RTL, or bottom vertically).
  end,
}

/// Snapshot emitted during scroll interactions inside [EdgeSwipeTabBridge].
///
/// Useful for debug overlays, analytics, or custom pull-progress animations.
class EdgeSwipeTelemetry {
  /// Creates an immutable telemetry snapshot.
  const EdgeSwipeTelemetry({
    required this.pixels,
    required this.minScrollExtent,
    required this.maxScrollExtent,
    required this.startedAtStartEdge,
    required this.startedAtEndEdge,
    required this.accumulatedPull,
    required this.threshold,
  });

  /// Current scroll offset of the inner scrollable.
  final double pixels;

  /// Minimum scroll extent reported by the inner scrollable.
  final double minScrollExtent;

  /// Maximum scroll extent reported by the inner scrollable.
  final double maxScrollExtent;

  /// Whether the active drag gesture began at the start boundary.
  final bool startedAtStartEdge;

  /// Whether the active drag gesture began at the end boundary.
  final bool startedAtEndEdge;

  /// Cumulative overscroll distance pulled during the current edge drag.
  final double accumulatedPull;

  /// Configured swipe threshold in logical pixels.
  final double threshold;

  /// Normalized pull progress in `[0.0, 1.0]` toward firing the edge callback.
  double get progress =>
      threshold <= 0 ? 0.0 : (accumulatedPull / threshold).clamp(0.0, 1.0);

  /// The boundary currently being pulled, if any.
  EdgeSwipeBoundary get activeBoundary {
    if (accumulatedPull <= 0) return EdgeSwipeBoundary.none;
    if (startedAtStartEdge) return EdgeSwipeBoundary.start;
    if (startedAtEndEdge) return EdgeSwipeBoundary.end;
    return EdgeSwipeBoundary.none;
  }
}
