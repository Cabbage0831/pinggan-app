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

  testWidgets('a band shades the target zone under the fill', (tester) async {
    Widget bar({({double start, double end})? band}) => MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 200,
          child: FillBar(value: 0.3, color: Colors.teal, band: band),
        ),
      ),
    );

    // No band: the plain track, as before.
    await tester.pumpWidget(bar());
    await tester.pumpAndSettle();
    final plain = find
        .descendant(
          of: find.byType(FillBar),
          matching: find.byType(CustomPaint),
        )
        .evaluate()
        .length;
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .backgroundColor,
      isNot(Colors.transparent),
    );

    // With a band, the track is painted underneath and the bar's own
    // track is clear, so the band shows through.
    await tester.pumpWidget(bar(band: (start: 0.4, end: 0.8)));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(FillBar),
        matching: find.byType(CustomPaint),
      ),
      findsNWidgets(plain + 1),
    );
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .backgroundColor,
      Colors.transparent,
    );
    expect(shown(tester), closeTo(0.3, 1e-9));
  });
}
