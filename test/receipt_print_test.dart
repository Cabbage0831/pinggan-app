import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/features/common/receipt.dart';
import 'package:pinggan_app/theme/app_theme.dart';

void main() {
  late int landed;
  setUp(() => landed = 0);

  Future<void> show(
    WidgetTester tester, {
    required bool printed,
    required bool play,
    bool reduced = false,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(accent: TabAccent.today),
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: Scaffold(
          body: ReceiptPrint(
            printed: printed,
            play: play,
            onPrinted: () => landed++,
            child: const SizedBox(height: 200, child: Text('Week Receipt')),
          ),
        ),
      ),
    ),
  );

  // Only the print's own slide: the route transition has some too.
  final printSlide = find.descendant(
    of: find.byType(ReceiptPrint),
    matching: find.byType(FractionalTranslation),
  );

  double slide(WidgetTester tester) =>
      tester.widget<FractionalTranslation>(printSlide).translation.dy;

  testWidgets('not printed: just the receipt, no print', (tester) async {
    await show(tester, printed: false, play: false);
    expect(find.text('Week Receipt'), findsOneWidget);
    expect(printSlide, findsNothing);
  });

  testWidgets('prints, then reports once when it lands', (tester) async {
    await show(tester, printed: false, play: false);
    await show(tester, printed: true, play: true);
    await tester.pump();
    expect(slide(tester), -1);
    expect(landed, 0);
    await tester.pumpAndSettle();
    expect(slide(tester), 0);
    expect(landed, 1);
    // Rebuilt with the print done: no second report.
    await show(tester, printed: true, play: false);
    await tester.pumpAndSettle();
    expect(landed, 1);
  });

  testWidgets('a receipt rebuilt mid-print plays it again from the top', (
    tester,
  ) async {
    await show(tester, printed: true, play: true);
    await tester.pump(AppMotion.fast);
    expect(landed, 0);
    await tester.pumpWidget(const SizedBox());
    await show(tester, printed: true, play: true);
    await tester.pumpAndSettle();
    expect(landed, 1);
  });

  testWidgets('reduced motion: the receipt is simply there', (tester) async {
    await show(tester, printed: false, play: false, reduced: true);
    await show(tester, printed: true, play: true, reduced: true);
    expect(slide(tester), 0);
    expect(landed, 1);
  });
}
