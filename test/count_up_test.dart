import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/features/common/count_up.dart';
import 'package:pinggan_app/features/common/widgets.dart';
import 'package:pinggan_app/theme/app_theme.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    double value, {
    bool reduced = false,
  }) => tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: reduced),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: CountUp(value: value, format: rm),
      ),
    ),
  );

  /// The amount on screen now, from "RM 1,234.50".
  double shown(WidgetTester tester) => double.parse(
    tester
        .widget<Text>(find.byType(Text))
        .data!
        .replaceAll(RegExp('[^0-9.]'), ''),
  );

  testWidgets('counts up from zero, then from the old value', (tester) async {
    await show(tester, 10);
    expect(shown(tester), 0);
    await tester.pump(AppMotion.count ~/ 2);
    expect(shown(tester), allOf(greaterThan(0), lessThan(10)));
    await tester.pumpAndSettle();
    expect(find.text('RM 10.00'), findsOneWidget);

    await show(tester, 20);
    await tester.pump(AppMotion.count ~/ 2);
    expect(shown(tester), allOf(greaterThan(10), lessThan(20)));
    await tester.pumpAndSettle();
    expect(find.text('RM 20.00'), findsOneWidget);
  });

  testWidgets('screen readers hear only the final value', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester, 10);
    await tester.pump(AppMotion.count ~/ 2);
    expect(find.bySemanticsLabel('RM 10.00'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('shows the final value at once when motion is reduced', (
    tester,
  ) async {
    await show(tester, 10, reduced: true);
    await tester.pump();
    expect(find.text('RM 10.00'), findsOneWidget);
  });
}
