import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/features/common/widgets.dart';
import 'package:pinggan_app/theme/app_theme.dart';

void main() {
  Widget host(Widget child, {double scale = 1, double width = 360}) =>
      MaterialApp(
        theme: buildAppTheme(accent: TabAccent.today),
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 800),
            textScaler: TextScaler.linear(scale),
          ),
          child: Scaffold(
            body: Center(
              child: SizedBox(width: width - 32, child: child),
            ),
          ),
        ),
      );

  group('MacroBar.overBy', () {
    test('is zero at or under target', () {
      expect(MacroBar.overBy(90, 150), 0);
      expect(MacroBar.overBy(150, 150), 0);
    });
    test('is the excess past target', () {
      expect(MacroBar.overBy(180, 150), 30);
    });
    test('is zero when there is no target', () {
      expect(MacroBar.overBy(40, 0), 0);
    });
  });

  testWidgets('under target: plain amount, no stripes, spoken label', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        const MacroBar(
          label: 'Protein',
          eaten: 90,
          target: 150,
          color: Colors.red,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('90 / 150 g'), findsOneWidget);
    expect(tester.widget<FillBar>(find.byType(FillBar)).striped, isFalse);
    expect(find.bySemanticsLabel('Protein, 90 of 150 grams'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('over target: said in words and drawn striped', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        const MacroBar(
          label: 'Fat',
          eaten: 80,
          target: 60,
          color: Colors.orange,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Fat  +20 g Over', findRichText: true), findsOneWidget);
    expect(find.text('80 / 60 g'), findsOneWidget);
    expect(tester.widget<FillBar>(find.byType(FillBar)).striped, isTrue);
    expect(
      find.bySemanticsLabel('Fat, 80 of 60 grams, 20 over'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('double-size text on a small phone does not overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const MacroBar(
          label: 'Carbohydrates',
          eaten: 2450,
          target: 2100,
          color: Colors.blue,
          unit: 'kcal',
        ),
        scale: 2,
        width: 320,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
