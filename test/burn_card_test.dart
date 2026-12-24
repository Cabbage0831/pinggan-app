import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/features/adaptive/burn_card.dart';
import 'package:pinggan_app/features/adaptive/check_in_history_screen.dart';
import 'package:pinggan_app/theme/app_theme.dart';

TargetAdjustment _checkIn(
  String date, {
  String goal = 'g',
  double burn = 2400,
  int proteinG = 150,
}) => TargetAdjustment(
  id: '$goal$date',
  goalId: goal,
  date: date,
  outcome: CheckInOutcome.accepted,
  windowStart: '2026-11-01',
  windowEnd: '2026-11-28',
  weighIns: 10,
  completeDays: 20,
  burnKcal: burn,
  formulaBurnKcal: 2650,
  oldKcal: 2100,
  oldProteinG: 150,
  oldCarbG: 200,
  oldFatG: 68,
  kcalTarget: 2100,
  proteinG: proteinG,
  carbG: 200,
  fatG: 68,
  updatedAt: DateTime(2026, 12),
  deleted: false,
);

void main() {
  Future<void> pump(WidgetTester tester, List<TargetAdjustment> history) =>
      tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(body: BurnCard(history: history)),
        ),
      );

  testWidgets('two check-ins draw the burn over time', (tester) async {
    await pump(tester, [
      _checkIn('2026-12-07', burn: 2500),
      _checkIn('2026-12-14'),
    ]);
    expect(tester.takeException(), isNull);
    expect(find.byType(LineChart), findsOneWidget);
    expect(find.text('2,400 kcal a day'), findsOneWidget);
  });

  testWidgets('two on one day, for different goals, draw no chart', (
    tester,
  ) async {
    await pump(tester, [
      _checkIn('2026-12-14', goal: 'old', burn: 2500),
      _checkIn('2026-12-14'),
    ]);
    expect(tester.takeException(), isNull);
    expect(find.byType(LineChart), findsNothing);
    expect(find.text('2,400 kcal a day'), findsOneWidget);
    expect(find.textContaining('dashed line'), findsNothing);
  });

  test('a protein-only change says so', () {
    expect(
      checkInResult(_checkIn('2026-12-14', proteinG: 145)),
      'Protein 150 → 145 g',
    );
    expect(checkInResult(_checkIn('2026-12-14')), 'Stayed at 2,100 kcal');
  });
}
