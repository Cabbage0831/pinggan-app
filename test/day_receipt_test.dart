import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/domain/nutrition.dart';
import 'package:pinggan_app/domain/pricing.dart';
import 'package:pinggan_app/domain/targets.dart';
import 'package:pinggan_app/features/common/receipt.dart';
import 'package:pinggan_app/features/common/widgets.dart';
import 'package:pinggan_app/features/today/day_receipt.dart';
import 'package:pinggan_app/theme/app_theme.dart';

void main() {
  test('the ring counts kcal left, then "+" once over', () {
    expect(kcalLeftLabel(1250.4), '1,250');
    expect(kcalLeftLabel(0.4), '0');
    expect(kcalLeftLabel(-0.4), '0', reason: 'not "+0" mid count');
    expect(kcalLeftLabel(-0.6), '+1');
    expect(kcalLeftLabel(-1250), '+1,250');
  });

  const targets = DayTargets(kcal: 2000, proteinG: 150, carbG: 200, fatG: 60);
  const eaten = Macros(kcal: 1500, proteinG: 90, carbG: 150, fatG: 40);

  Widget host(Widget child, {double scale = 1}) => MaterialApp(
    theme: buildAppTheme(accent: TabAccent.today),
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(360, 1600),
        textScaler: TextScaler.linear(scale),
      ),
      child: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    ),
  );

  DayReceipt receipt({
    Spend today = const Spend(rm: 8, pricedProteinG: 100, unpriced: 0),
    double weekRm = 40,
    bool isToday = true,
    String? weekOf,
    VoidCallback? onAddPrices,
  }) => DayReceipt(
    eaten: eaten,
    targets: targets,
    today: today,
    week: Spend(rm: weekRm, pricedProteinG: 300, unpriced: 0),
    budgetRm: 150,
    isToday: isToday,
    weekOf: weekOf,
    onAddPrices: onAddPrices,
  );

  testWidgets('today: spend, protein per ringgit, grams left', (tester) async {
    await tester.pumpWidget(host(receipt()));
    await tester.pumpAndSettle();
    expect(find.text('Today\'s Receipt'), findsOneWidget);
    expect(find.text('RM 8.00'), findsOneWidget);
    expect(find.text('12.5 g'), findsOneWidget); // 100 g for RM 8
    expect(
      find.text('Protein  60\u00A0g\u00A0left', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('RM 40.00 of RM 150.00'), findsOneWidget);
    expect(find.byType(DashedRule), findsNWidgets(2));
    expect(find.textContaining('no price'), findsNothing);
  });

  testWidgets('over the weekly budget: orange with stripes, never red', (
    tester,
  ) async {
    FillBar bar() => tester.widget<FillBar>(find.byType(FillBar).last);
    const colors = PingganColors.light;

    await tester.pumpWidget(host(receipt()));
    await tester.pumpAndSettle();
    expect(bar().striped, isFalse);
    expect(find.text('Over Budget'), findsNothing);

    // 80% warns, still without stripes.
    await tester.pumpWidget(host(receipt(weekRm: 125)));
    await tester.pumpAndSettle();
    expect((bar().color, bar().striped), (colors.warning, false));

    await tester.pumpWidget(host(receipt(weekRm: 162.40)));
    await tester.pumpAndSettle();
    expect((bar().color, bar().striped), (colors.warning, true));
    expect(bar().color, isNot(colors.danger));
    expect(find.text('Over Budget'), findsOneWidget);
    expect(find.text('RM 12.40'), findsOneWidget);
  });

  testWidgets('an earlier day doesn\'t say what\'s left', (tester) async {
    await tester.pumpWidget(host(receipt(isToday: false)));
    await tester.pumpAndSettle();
    expect(find.text('Day Receipt'), findsOneWidget);
    expect(find.text('Protein', findRichText: true), findsOneWidget);
    expect(find.textContaining('left', findRichText: true), findsOneWidget);
  });

  testWidgets('a day in an earlier week names that week', (tester) async {
    await tester.pumpWidget(
      host(receipt(isToday: false, weekOf: '2026-12-07')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Week of 7 Dec'), findsOneWidget);
    expect(find.text('This Week'), findsNothing);
  });

  testWidgets('a tap inside the receipt ripples above the paper', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        ReceiptCard(
          children: [InkWell(onTap: () {}, child: const Text('Tap me'))],
        ),
      ),
    );
    final paper = find.descendant(
      of: find.byType(ReceiptCard),
      matching: find.byType(DecoratedBox),
    );
    // The nearest Material above the InkWell is inside the paper.
    final ink = find.ancestor(
      of: find.byType(InkWell),
      matching: find.byType(Material),
    );
    expect(find.descendant(of: paper.first, matching: ink.first), findsOne);
  });

  test('receipt borders compare by value and scale to nothing safely', () {
    const a = ReceiptBorder(side: BorderSide(width: 2));
    expect(a, const ReceiptBorder(side: BorderSide(width: 2)));
    expect(
      a.hashCode,
      const ReceiptBorder(side: BorderSide(width: 2)).hashCode,
    );
    expect(a, isNot(const ReceiptBorder()));
    final none = a.scale(0);
    expect(
      () => none.getOuterPath(const Rect.fromLTWH(0, 0, 100, 40)),
      returnsNormally,
    );
  });

  testWidgets('unpriced foods: Add Prices opens them', (tester) async {
    var tapped = 0;
    await tester.pumpWidget(
      host(
        receipt(
          today: const Spend(rm: 0, pricedProteinG: 0, unpriced: 2),
          onAddPrices: () => tapped++,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('–'), findsOneWidget); // no protein per ringgit yet
    expect(
      find.text('2 items have no price, so they aren\'t counted.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Add Prices'));
    expect(tapped, 1);
    expect(
      tester
          .getSize(
            find.ancestor(
              of: find.text('Add Prices'),
              matching: find.byType(InkWell),
            ),
          )
          .height,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets('double-size text on a small phone does not overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        receipt(
          today: const Spend(rm: 1234.5, pricedProteinG: 80, unpriced: 3),
          onAddPrices: () {},
        ),
        scale: 2,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
