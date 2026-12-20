import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/features/common/receipt.dart';
import 'package:pinggan_app/theme/app_theme.dart';

void main() {
  late int stamps;
  setUp(() => stamps = 0);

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
            stamp: 'SAVED',
            onStamp: () => stamps++,
            child: const SizedBox(height: 200, child: Text('Week Receipt')),
          ),
        ),
      ),
    ),
  );

  double stampOpacity(WidgetTester tester) => tester
      .widget<FadeTransition>(
        find
            .ancestor(
              of: find.text('SAVED'),
              matching: find.byType(FadeTransition),
            )
            .first,
      )
      .opacity
      .value;

  testWidgets('no stamp until printed', (tester) async {
    await show(tester, printed: false, play: false);
    expect(find.text('SAVED'), findsNothing);
    expect(find.text('Week Receipt'), findsOneWidget);
  });

  testWidgets('prints, then stamps once', (tester) async {
    await show(tester, printed: false, play: false);
    await show(tester, printed: true, play: true);
    await tester.pump();
    expect(stampOpacity(tester), 0);
    expect(stamps, 0);
    await tester.pumpAndSettle();
    expect(stampOpacity(tester), 1);
    expect(stamps, 1);
    // Rebuilt with the print done: no second stamp.
    await show(tester, printed: true, play: false);
    await tester.pumpAndSettle();
    expect(stamps, 1);
  });

  testWidgets('a receipt rebuilt mid-print plays it again from the top', (
    tester,
  ) async {
    await show(tester, printed: true, play: true);
    await tester.pump(AppMotion.fast);
    expect(stamps, 0);
    await tester.pumpWidget(const SizedBox());
    await show(tester, printed: true, play: true);
    await tester.pumpAndSettle();
    expect(stamps, 1);
  });

  testWidgets('reduced motion: the stamp is simply there', (tester) async {
    await show(tester, printed: false, play: false, reduced: true);
    await show(tester, printed: true, play: true, reduced: true);
    expect(stampOpacity(tester), 1);
    expect(stamps, 1);
  });
}
