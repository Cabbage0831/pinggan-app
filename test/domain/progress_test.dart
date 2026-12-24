import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/domain/progress.dart';

final _t = DateTime(2026, 11, 1);
var _n = 0;

MealEntry entry(
  String date,
  String name, {
  double kcal = 0,
  double protein = 0,
  double? cost,
  String? paymentId,
}) => MealEntry(
  updatedAt: _t,
  deleted: false,
  id: 'e${_n++}',
  date: date,
  slot: MealSlot.lunch,
  foodId: 'f',
  name: name,
  grams: 100,
  isCooked: false,
  kcal: kcal,
  proteinG: protein,
  carbG: 0,
  fatG: 0,
  costRm: cost,
  costMethod: CostMethod.ingredients,
  mealPaymentId: paymentId,
  inputMethod: InputMethod.manual,
  createdAt: _t,
);

MealPayment payment(String id, String date, double rm) => MealPayment(
  updatedAt: _t,
  deleted: false,
  id: id,
  date: date,
  slot: MealSlot.lunch,
  priceRm: rm,
);

void main() {
  test('a jump of over 2 kg overnight is unusual', () {
    const monday = (date: '2026-12-14', kg: 75.0);
    expect(unusualWeighIn((date: '2026-12-15', kg: 77.3), monday), isTrue);
    expect(unusualWeighIn((date: '2026-12-15', kg: 72.8), monday), isTrue);
    expect(unusualWeighIn((date: '2026-12-15', kg: 76.9), monday), isFalse);
    // Two days apart it could be real, and the first has nothing before it.
    expect(unusualWeighIn((date: '2026-12-16', kg: 77.3), monday), isFalse);
    expect(unusualWeighIn(monday, null), isFalse);
  });

  group('kgPerWeek', () {
    test('needs two weigh-ins a week apart', () {
      expect(kgPerWeek([(date: '2026-11-01', kg: 80)]), isNull);
      expect(
        kgPerWeek([
          (date: '2026-11-01', kg: 80),
          (date: '2026-11-05', kg: 79.5),
        ]),
        isNull,
      );
    });

    test('is the least-squares slope per week', () {
      // Exactly 0.5 kg down a week, with one noisy day in the middle.
      final points = [
        (date: '2026-10-20', kg: 82.0),
        (date: '2026-10-27', kg: 81.5),
        (date: '2026-11-03', kg: 81.0),
        (date: '2026-11-10', kg: 80.5),
      ];
      expect(kgPerWeek(points), closeTo(-0.5, 1e-9));
      final noisy = [...points]..insert(2, (date: '2026-10-30', kg: 81.25));
      expect(kgPerWeek(noisy), closeTo(-0.5, 0.01));
    });
  });

  group('weight trend', () {
    final points = [
      (date: '2026-10-20', kg: 82.0),
      (date: '2026-10-27', kg: 81.5),
      (date: '2026-11-03', kg: 81.0),
      (date: '2026-11-10', kg: 80.5),
    ];

    test('is the same line kgPerWeek reads', () {
      final t = weightTrend(points)!;
      expect(t.from, '2026-10-20');
      expect(t.startKg, closeTo(82, 1e-9));
      expect(t.kgPerDay * 7, closeTo(kgPerWeek(points)!, 1e-12));
      expect(trendKgOn(t, '2026-11-10'), closeTo(80.5, 1e-9));
    });

    test('a noisy morning moves the line, not the ends of it', () {
      final noisy = [...points]..insert(2, (date: '2026-10-30', kg: 83.0));
      final t = weightTrend(noisy)!;
      // The joined-up line would jump 1.5 kg; the fit barely moves.
      expect(trendKgOn(t, '2026-10-30'), closeTo(81.6, 0.3));
    });

    test('needs a week of weigh-ins', () {
      expect(weightTrend(points.take(1).toList()), isNull);
      expect(
        weightTrend([
          (date: '2026-11-01', kg: 80),
          (date: '2026-11-05', kg: 79.5),
        ]),
        isNull,
      );
    });
  });

  group('plan line', () {
    final points = [
      (date: '2026-11-01', kg: 80.0),
      (date: '2026-11-15', kg: 80.0),
    ];

    test('cut and recomp go down, bulk up, maintain flat', () {
      expect(plannedKgPerWeek(GoalType.cut, 0.5), -0.5);
      expect(plannedKgPerWeek(GoalType.recomp, 0.25), -0.25);
      expect(plannedKgPerWeek(GoalType.bulk, 0.25), 0.25);
      expect(plannedKgPerWeek(GoalType.maintain, 0.5), 0);
      expect(plannedKgPerWeek(GoalType.cut, 0), 0);
    });

    test('starts where the trend starts, at the goal rate', () {
      final plan = planLine(points, GoalType.cut, 0.5)!;
      expect(plan.from, '2026-11-01');
      expect(plan.startKg, closeTo(80, 1e-9));
      expect(trendKgOn(plan, '2026-11-15'), closeTo(79, 1e-9));
    });

    test('no plan line until there is a trend to compare it with', () {
      // Six weigh-ins over five days: too short for a trend.
      final week = [
        for (var d = 1; d <= 6; d++) (date: '2026-11-0$d', kg: 72.3 - d * 0.5),
      ];
      expect(weightTrend(week), isNull);
      expect(planLine(week, GoalType.cut, 0.5), isNull);
      expect(planLine(const [], GoalType.cut, 0.5), isNull);
    });
  });

  group('weight axis', () {
    test('half-kilo steps for a small range', () {
      expect(weightAxis([79.6, 80.8]), (lo: 79.5, hi: 81.0, step: 0.5));
    });

    test('one-kilo steps for about 2 kg, not the old 4 kg scale', () {
      expect(weightAxis([76.3, 78.1]), (lo: 76.0, hi: 79.0, step: 1.0));
    });

    test('one value still gets a step of room', () {
      expect(weightAxis([80.0]), (lo: 80.0, hi: 80.5, step: 0.5));
    });

    test('bigger steps for a bigger range, never more than four', () {
      expect(weightAxis([74.2, 79.9]), (lo: 74.0, hi: 80.0, step: 2.0));
      final wide = weightAxis([60, 95]);
      expect((wide.hi - wide.lo) / wide.step, lessThanOrEqualTo(4));
      expect(wide.lo, lessThanOrEqualTo(60));
      expect(wide.hi, greaterThanOrEqualTo(95));
    });

    test('a wide spread across a ten never cuts off the top', () {
      // BUG-031: 59-91 kg on tens needs 5 steps; it used to give 50-90.
      for (final (lo, hi) in const [
        (59.0, 91.0),
        (49.0, 82.0),
        (40.0, 170.0),
      ]) {
        final axis = weightAxis([lo, hi]);
        expect(axis.lo, lessThanOrEqualTo(lo), reason: '$lo-$hi');
        expect(axis.hi, greaterThanOrEqualTo(hi), reason: '$lo-$hi');
        expect((axis.hi - axis.lo) / axis.step, lessThanOrEqualTo(4));
      }
      expect(weightAxis([59, 91]), (lo: 40.0, hi: 100.0, step: 20.0));
    });
  });

  group('pace', () {
    test('cut: within half to one and a half times the rate', () {
      expect(paceFor(GoalType.cut, 0.5, -0.47), Pace.onTrack);
      expect(paceFor(GoalType.cut, 0.5, -0.2), Pace.tooSlow);
      expect(paceFor(GoalType.cut, 0.5, 0.1), Pace.tooSlow);
      expect(paceFor(GoalType.cut, 0.5, -0.9), Pace.tooFast);
    });

    test('bulk goes the other way', () {
      expect(paceFor(GoalType.bulk, 0.25, 0.25), Pace.onTrack);
      expect(paceFor(GoalType.bulk, 0.25, -0.1), Pace.tooSlow);
      expect(paceFor(GoalType.bulk, 0.25, 0.5), Pace.tooFast);
    });

    test('maintain: within 0.2 kg a week', () {
      expect(paceFor(GoalType.maintain, 0, 0.15), Pace.onTrack);
      expect(paceFor(GoalType.maintain, 0, -0.3), Pace.tooFast);
    });

    test('sentence', () {
      expect(
        paceSentence(GoalType.cut, 0.5, -0.4712),
        'Down 0.47 kg a week. Your goal is 0.5 kg.',
      );
      expect(
        paceSentence(GoalType.maintain, 0, 0.001),
        'Steady. Your goal is to hold steady.',
      );
    });
  });

  group('calories this week', () {
    final monday = DateTime(2026, 11, 16);
    final week = weekIntake(monday, [
      entry('2026-11-16', 'Rice', kcal: 2400, protein: 150),
      entry('2026-11-17', 'Rice', kcal: 2000, protein: 120),
      entry('2026-11-17', 'Egg', kcal: 500, protein: 30),
      entry('2026-11-19', 'Rice', kcal: 1000, protein: 50),
      entry('2026-11-30', 'Not this week', kcal: 9999),
    ]);

    test('one day per weekday, Monday first', () {
      expect(week.map((d) => d.date), [
        '2026-11-16',
        '2026-11-17',
        '2026-11-18',
        '2026-11-19',
        '2026-11-20',
        '2026-11-21',
        '2026-11-22',
      ]);
      expect(week[1].kcal, 2500);
      expect(week[2].logged, isFalse);
    });

    test('average leaves out today and days with nothing logged', () {
      expect(weekAverage(week, '2026-11-19', Nutrient.kcal), 2450);
      expect(weekAverage(week, '2026-11-19', Nutrient.protein), 150);
    });

    test('on Monday, today is the average', () {
      expect(weekAverage(week, '2026-11-16', Nutrient.kcal), 2400);
      expect(
        weekAverage(weekIntake(monday, []), '2026-11-16', Nutrient.kcal),
        isNull,
      );
    });
  });

  test('spend pace counts today', () {
    // RM 84.80 by Thursday: on pace for RM 148.40.
    expect(
      spendPace(84.8, DateTime(2026, 11, 16), DateTime(2026, 11, 19, 20)),
      closeTo(148.4, 1e-9),
    );
  });

  group('protein per ringgit', () {
    test('ranks foods and meals eaten out by g protein per RM', () {
      final list = proteinPerRinggit(
        [
          entry(
            '2026-11-16',
            'Chicken breast, boneless',
            kcal: 165,
            protein: 31,
            cost: 2,
          ),
          entry(
            '2026-11-17',
            'Chicken breast, bone-in',
            kcal: 165,
            protein: 31,
            cost: 1.84,
          ),
          entry('2026-11-16', 'Eggs', kcal: 286, protein: 26, cost: 1.85),
          entry('2026-11-16', 'No price', kcal: 200, protein: 50),
          entry(
            '2026-11-18',
            'Chicken rice',
            kcal: 400,
            protein: 28,
            paymentId: 'p1',
          ),
          entry('2026-11-18', 'Ice lemon tea', kcal: 90, paymentId: 'p1'),
        ],
        [payment('p1', '2026-11-18', 9)],
      );
      expect(list.map((c) => c.name), [
        'Chicken breast',
        'Eggs',
        'Chicken rice + Ice lemon tea',
      ]);
      expect(list[0].gPerRm, closeTo(62 / 3.84, 1e-9));
      expect(list[0].eatenOut, isFalse);
      expect(list[2].eatenOut, isTrue);
      expect(list[2].gPerRm, closeTo(28 / 9, 1e-9));
    });

    test('leaves out cheap carbs: under 20% of kcal from protein', () {
      final list = proteinPerRinggit([
        // 13 g protein for RM 0.60 is 21.7 g per RM, better than chicken,
        // but only 7% of the calories: not a protein source.
        entry('2026-11-16', 'Rice, white', kcal: 780, protein: 13, cost: 0.6),
        entry('2026-11-16', 'Chicken breast', kcal: 165, protein: 31, cost: 2),
        // Too little protein over the window to rank.
        entry('2026-11-16', 'Tofu', kcal: 70, protein: 8, cost: 0.5),
      ], const []);
      expect(list.map((c) => c.name), ['Chicken breast']);
    });

    test('keeps the best three', () {
      final list = proteinPerRinggit([
        for (var i = 1; i <= 5; i++)
          entry('2026-11-16', 'Food $i', kcal: 100, protein: 20, cost: i * 1.0),
      ], const []);
      expect(list.map((c) => c.name), ['Food 1', 'Food 2', 'Food 3']);
    });
  });

  group('1RM', () {
    final history = oneRmHistory([
      (exerciseId: 'bench', date: '2026-11-03', loadKg: 80, reps: 8),
      (exerciseId: 'bench', date: '2026-11-03', loadKg: 85, reps: 5),
      (exerciseId: 'bench', date: '2026-11-24', loadKg: 90, reps: 5),
      (exerciseId: 'pullup', date: '2026-11-05', loadKg: 0, reps: 10),
      (exerciseId: 'squat', date: '2026-11-20', loadKg: 100, reps: 5),
    ]);

    test('best per day, bodyweight-only sets left out', () {
      expect(history.keys, unorderedEquals(['bench', 'squat']));
      expect(history['bench']!.map((p) => p.date), [
        '2026-11-03',
        '2026-11-24',
      ]);
      // 80 × 8 = 101.33 beats 85 × 5 = 99.17.
      expect(history['bench']!.first.kg, closeTo(80 * (1 + 8 / 30), 1e-9));
    });

    test('the main lift is the one trained most', () {
      expect(mainLift(history), 'bench');
      expect(mainLift({}), isNull);
    });

    test('change over the window', () {
      expect(oneRmChange(history['bench']!), 'Up 3.7 kg in 3 weeks');
      expect(oneRmChange(history['squat']!), isNull);
      expect(
        oneRmChange([
          (date: '2026-11-01', kg: 100),
          (date: '2026-11-05', kg: 100.01),
        ]),
        'Same as 1 week ago',
      );
    });
  });

  test('goal week', () {
    expect(goalWeek('2026-10-26', '2026-10-26'), 1);
    expect(goalWeek('2026-10-26', '2026-11-19'), 4);
  });
}
