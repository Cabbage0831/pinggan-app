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

  group('cheapest protein', () {
    test('ranks foods and meals eaten out by RM per 10 g', () {
      final list = cheapestProtein(
        [
          entry('2026-11-16', 'Chicken breast, boneless', protein: 31, cost: 2),
          entry(
            '2026-11-17',
            'Chicken breast, bone-in',
            protein: 31,
            cost: 1.84,
          ),
          entry('2026-11-16', 'Eggs', protein: 26, cost: 1.85),
          entry('2026-11-16', 'Rice, white', protein: 4, cost: 0.3),
          entry('2026-11-16', 'No price', protein: 50),
          entry('2026-11-18', 'Chicken rice', protein: 28, paymentId: 'p1'),
          entry('2026-11-18', 'Ice lemon tea', paymentId: 'p1'),
        ],
        [payment('p1', '2026-11-18', 9)],
      );
      expect(list.map((c) => c.name), [
        'Chicken breast',
        'Eggs',
        'Chicken rice + Ice lemon tea',
      ]);
      expect(list[0].per10gRm, closeTo(3.84 / 62 * 10, 1e-9));
      expect(list[2].eatenOut, isTrue);
      expect(list[2].per10gRm, closeTo(9 / 28 * 10, 1e-9));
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
