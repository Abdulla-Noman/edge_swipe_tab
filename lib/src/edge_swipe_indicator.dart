import 'package:flutter/widgets.dart';

import 'edge_swipe_telemetry.dart';

/// Subtle visual pull indicator rendered along the active boundary of
/// [EdgeSwipeTabBridge] while the user drags past an edge.
class EdgeSwipePullIndicator extends StatelessWidget {
  /// Creates an edge pull progress pill.
  const EdgeSwipePullIndicator({
    super.key,
    required this.axis,
    required this.boundary,
    required this.progress,
    this.color = const Color(0xFF027DFD),
  });

  /// Scroll axis of the bridged scrollable.
  final Axis axis;

  /// Active boundary currently being pulled.
  final EdgeSwipeBoundary boundary;

  /// Normalized pull progress in `[0.0, 1.0]`.
  final double progress;

  /// Accent color for the pull bar.
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (boundary == EdgeSwipeBoundary.none || progress <= 0.02) {
      return const SizedBox.shrink();
    }

    final clamped = progress.clamp(0.0, 1.0);
    final isHorizontal = axis == Axis.horizontal;

    final AlignmentGeometry alignment = switch ((isHorizontal, boundary)) {
      (true, EdgeSwipeBoundary.start) => AlignmentDirectional.centerStart,
      (true, EdgeSwipeBoundary.end) => AlignmentDirectional.centerEnd,
      (false, EdgeSwipeBoundary.start) => Alignment.topCenter,
      (false, EdgeSwipeBoundary.end) => Alignment.bottomCenter,
      (_, EdgeSwipeBoundary.none) => Alignment.center,
    };

    final double barWidth = isHorizontal
        ? 6 + (10 * clamped)
        : 36 + (44 * clamped);
    final double barHeight = isHorizontal
        ? 36 + (44 * clamped)
        : 6 + (10 * clamped);

    return IgnorePointer(
      child: Align(
        alignment: alignment,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Opacity(
            opacity: (0.25 + 0.75 * clamped).clamp(0.0, 1.0),
            child: Container(
              width: barWidth,
              height: barHeight,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
