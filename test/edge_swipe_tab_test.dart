import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:edge_swipe_tab/edge_swipe_tab.dart';

Widget _buildHarness({
  required ScrollController controller,
  VoidCallback? onStartEdge,
  VoidCallback? onEndEdge,
  double swipeThreshold = 48.0,
  bool enabled = true,
}) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: SizedBox(
        width: 300,
        height: 200,
        child: EdgeSwipeTabBridge(
          swipeThreshold: swipeThreshold,
          enabled: enabled,
          onSwipeStartEdge: onStartEdge,
          onSwipeEndEdge: onEndEdge,
          child: SingleChildScrollView(
            controller: controller,
            scrollDirection: Axis.horizontal,
            physics: const ClampingScrollPhysics(),
            child: const SizedBox(width: 900, height: 200),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('triggers onSwipeStartEdge when fresh drag begins at x = 0', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    var startTriggers = 0;

    await tester.pumpWidget(
      _buildHarness(
        controller: controller,
        onStartEdge: () => startTriggers++,
      ),
    );

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(120, 0),
    );
    await tester.pumpAndSettle();

    expect(startTriggers, 1);
  });

  testWidgets(
    'does NOT trigger onSwipeStartEdge when scrolling back from deep right offset',
    (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      var startTriggers = 0;

      await tester.pumpWidget(
        _buildHarness(
          controller: controller,
          onStartEdge: () => startTriggers++,
        ),
      );

      // Jump deep into a long horizontal line
      controller.jumpTo(150);
      await tester.pump();

      // Drag far enough right to hit x = 0 and overscroll in the SAME gesture
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(280, 0),
      );
      await tester.pumpAndSettle();

      expect(controller.offset, 0.0);
      expect(startTriggers, 0);

      // Now a fresh drag starting at x = 0 SHOULD trigger
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(120, 0),
      );
      await tester.pumpAndSettle();
      expect(startTriggers, 1);
    },
  );

  testWidgets('ignores drags smaller than swipeThreshold', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    var startTriggers = 0;

    await tester.pumpWidget(
      _buildHarness(
        controller: controller,
        swipeThreshold: 80.0,
        onStartEdge: () => startTriggers++,
      ),
    );

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(40, 0),
    );
    await tester.pumpAndSettle();

    expect(startTriggers, 0);
  });

  testWidgets('triggers onSwipeEndEdge when fresh drag begins at maxScrollExtent', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    var endTriggers = 0;

    await tester.pumpWidget(
      _buildHarness(
        controller: controller,
        onEndEdge: () => endTriggers++,
      ),
    );

    controller.jumpTo(controller.position.maxScrollExtent);
    await tester.pump();

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(-120, 0),
    );
    await tester.pumpAndSettle();

    expect(endTriggers, 1);
  });

  testWidgets('does not trigger when enabled is false', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    var startTriggers = 0;

    await tester.pumpWidget(
      _buildHarness(
        controller: controller,
        enabled: false,
        onStartEdge: () => startTriggers++,
      ),
    );

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(120, 0),
    );
    await tester.pumpAndSettle();

    expect(startTriggers, 0);
  });
}
