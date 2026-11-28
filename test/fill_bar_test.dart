import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/features/common/widgets.dart';

void main() {
  double shown(WidgetTester tester) => tester
      .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
      .value!;

  testWidgets('a bar fills up from empty, then glides to new values', (
    tester,
  ) async {
    Widget bar(double v) => MaterialApp(
      home: Scaffold(
        body: FillBar(value: v, color: Colors.teal),
      ),
    );

    await tester.pumpWidget(bar(0.6));
    expect(shown(tester), 0);
    await tester.pump(fillDuration ~/ 2);
    expect(shown(tester), inExclusiveRange(0, 0.6));
    await tester.pumpAndSettle();
    expect(shown(tester), closeTo(0.6, 1e-9));

    // A new value animates from where the bar is, not from empty.
    await tester.pumpWidget(bar(0.9));
    await tester.pump(fillDuration ~/ 2);
    expect(shown(tester), inExclusiveRange(0.6, 0.9));
    await tester.pumpAndSettle();
    expect(shown(tester), closeTo(0.9, 1e-9));
  });

  testWidgets('values past full stop at full', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: FillBar(value: 1.4, color: Colors.teal)),
      ),
    );
    await tester.pumpAndSettle();
    expect(shown(tester), 1);
  });
}
