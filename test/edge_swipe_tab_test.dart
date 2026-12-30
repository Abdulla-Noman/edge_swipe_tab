import 'package:edge_swipe_tab/edge_swipe_tab.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _buildHarness({
  required ScrollController controller,
  ScrollPhysics physics = const ClampingScrollPhysics(),
  Axis axis = Axis.horizontal,
  TextDirection direction = TextDirection.ltr,
  VoidCallback? onStartEdge,
  VoidCallback? onEndEdge,
  double swipeThreshold = 48.0,
  bool enabled = true,
  bool showEdgeIndicator = false,
  ValueChanged<EdgeSwipeTelemetry>? onTelemetryChanged,
}) {
  return Directionality(
    textDirection: direction,
    child: Center(
      child: SizedBox(
        width: 300,
        height: 240,
        child: EdgeSwipeTabBridge(
          axis: axis,
          swipeThreshold: swipeThreshold,
          enabled: enabled,
          showEdgeIndicator: showEdgeIndicator,
          onSwipeStartEdge: onStartEdge,
          onSwipeEndEdge: onEndEdge,
          onTelemetryChanged: onTelemetryChanged,
          child: SingleChildScrollView(
            controller: controller,
            scrollDirection: axis,
            physics: physics,
            child: axis == Axis.horizontal
                ? const SizedBox(width: 900, height: 240)
                : const SizedBox(width: 300, height: 900),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('ClampingScrollPhysics (Android)', () {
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
      'does NOT trigger onSwipeStartEdge when returning from deep right offset',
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

        controller.jumpTo(150);
        await tester.pump();

        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(280, 0),
        );
        await tester.pumpAndSettle();

        expect(controller.offset, 0.0);
        expect(startTriggers, 0);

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

    testWidgets(
      'triggers onSwipeEndEdge when fresh drag begins at maxScrollExtent',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        var endTriggers = 0;

        await tester.pumpWidget(
          _buildHarness(controller: controller, onEndEdge: () => endTriggers++),
        );

        controller.jumpTo(controller.position.maxScrollExtent);
        await tester.pump();

        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(-120, 0),
        );
        await tester.pumpAndSettle();

        expect(endTriggers, 1);
      },
    );
  });

  group('BouncingScrollPhysics (iOS / macOS)', () {
    testWidgets('triggers onSwipeStartEdge on fresh start-edge bounce', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      var startTriggers = 0;

      await tester.pumpWidget(
        _buildHarness(
          controller: controller,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          swipeThreshold: 40.0,
          onStartEdge: () => startTriggers++,
        ),
      );

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(180, 0),
      );
      await tester.pumpAndSettle();

      expect(startTriggers, 1);
    });

    testWidgets(
      'does NOT falsely trigger when bouncing past x = 0 from deep offset',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        var startTriggers = 0;

        await tester.pumpWidget(
          _buildHarness(
            controller: controller,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            swipeThreshold: 40.0,
            onStartEdge: () => startTriggers++,
          ),
        );

        controller.jumpTo(140);
        await tester.pump();

        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(320, 0),
        );
        await tester.pumpAndSettle();

        expect(startTriggers, 0);
      },
    );

    testWidgets('triggers onSwipeEndEdge on fresh end-edge bounce', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      var endTriggers = 0;

      await tester.pumpWidget(
        _buildHarness(
          controller: controller,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          swipeThreshold: 40.0,
          onEndEdge: () => endTriggers++,
        ),
      );

      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pump();

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(-180, 0),
      );
      await tester.pumpAndSettle();

      expect(endTriggers, 1);
    });
  });

  group('Vertical axis, PageController factory, indicator & disabled mode', () {
    testWidgets('supports Axis.vertical edge swipe', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      var topTriggers = 0;

      await tester.pumpWidget(
        _buildHarness(
          controller: controller,
          axis: Axis.vertical,
          onStartEdge: () => topTriggers++,
        ),
      );

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, 120),
      );
      await tester.pumpAndSettle();

      expect(topTriggers, 1);
    });

    testWidgets(
      'EdgeSwipeTabBridge.forPageController rewinds PageView cleanly',
      (tester) async {
        final pageController = PageController(initialPage: 1);
        final scrollController = ScrollController();
        addTearDown(pageController.dispose);
        addTearDown(scrollController.dispose);

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: SizedBox(
              width: 320,
              height: 240,
              child: PageView(
                controller: pageController,
                children: [
                  const Center(child: Text('Page 0')),
                  EdgeSwipeTabBridge.forPageController(
                    controller: pageController,
                    showEdgeIndicator: true,
                    child: SingleChildScrollView(
                      controller: scrollController,
                      scrollDirection: Axis.horizontal,
                      physics: const ClampingScrollPhysics(),
                      child: const SizedBox(
                        width: 900,
                        height: 240,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text('Page 1 Wide Content'),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Page 1 Wide Content'), findsOneWidget);

        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(140, 0),
        );
        await tester.pumpAndSettle();

        expect(pageController.page?.round(), 0);
        expect(find.text('Page 0'), findsOneWidget);
      },
    );

    testWidgets(
      'ignores drags when enabled is false and emits telemetry when enabled',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        var startTriggers = 0;
        EdgeSwipeTelemetry? lastTelemetry;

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

        await tester.pumpWidget(
          _buildHarness(
            controller: controller,
            showEdgeIndicator: true,
            onStartEdge: () => startTriggers++,
            onTelemetryChanged: (t) => lastTelemetry = t,
          ),
        );

        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(120, 0),
        );
        await tester.pumpAndSettle();

        expect(startTriggers, 1);
        expect(lastTelemetry, isNotNull);
        expect(lastTelemetry!.threshold, 48.0);
      },
    );

    testWidgets(
      'preserves tight parent constraints when showEdgeIndicator is true',
      (tester) async {
        const containerKey = Key('full_bleed_child');

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: SizedBox(
                width: 600,
                height: 400,
                child: EdgeSwipeTabBridge(
                  showEdgeIndicator: true,
                  child: Container(
                    key: containerKey,
                    child: const Text('Narrow content'),
                  ),
                ),
              ),
            ),
          ),
        );

        expect(tester.getSize(find.byKey(containerKey)), const Size(600, 400));
      },
    );
  });
}
