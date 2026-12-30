import 'package:edge_swipe_tab_example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Example playground toggles physics, RTL, and tabs cleanly', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const EdgeSwipeDemoApp());
    await tester.pumpAndSettle();

    expect(find.textContaining('edge_swipe_tab v'), findsOneWidget);
    expect(find.text('Bridge ON'), findsOneWidget);

    // Switch to iOS Bouncing physics and RTL
    await tester.tap(find.text('Bouncing (iOS)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RTL'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();
    expect(find.text('Tab 1 — Live Widget Preview'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
