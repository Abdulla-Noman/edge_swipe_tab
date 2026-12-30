import 'package:flutter_test/flutter_test.dart';
import 'package:edge_swipe_tab_example/main.dart';

void main() {
  testWidgets('Example playground renders and switches tabs cleanly', (
    tester,
  ) async {
    await tester.pumpWidget(const EdgeSwipeDemoApp());
    await tester.pumpAndSettle();

    expect(find.text('edge_swipe_tab'), findsOneWidget);
    expect(find.text('EdgeSwipeTabBridge ON'), findsOneWidget);

    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();
    expect(find.text('Tab 1 — Live Widget Preview'), findsOneWidget);
  });
}
