import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/domain/adaptive.dart';
import 'package:pinggan_app/domain/progress.dart';
import 'package:pinggan_app/domain/targets.dart';

const _today = '2026-12-14'; // a Monday
final _from = addDays(_today, -28);

const _man = BodyInput(
  sex: Sex.male,
  age: 24,
  heightCm: 173,
  weightKg: 75,
  activity: ActivityLevel.mostlySitting,
  trainingDays: 4,
);
const _cut = GoalInput(type: GoalType.cut, rateKgPerWeek: 0.5);

/// A weigh-in every other day on a straight line.
List<WeightPoint> _line(double startKg, double kgPerWeek) => [
  for (var i = 0; i <= 28; i += 2)
    (date: addDays(_from, i), kg: startKg + kgPerWeek / 7 * i),
];

List<IntakeDay> _eats(double kcal, {int days = 28, bool complete = true}) => [
  for (var i = 0; i < days; i++)
    (date: addDays(_from, i), kcal: kcal, complete: complete),
];

DayTargets _target(int kcal, {int protein = 150}) =>
    splitMacros(kcal: kcal, weightKg: 75, proteinG: protein);

CheckIn _check({
  List<WeightPoint>? weighIns,
  List<IntakeDay>? days,
  GoalInput goal = _cut,
  DayTargets? current,
  double? previous,
  BodyInput body = _man,
}) => workOutCheckIn(
  CheckInInput(
    today: _today,
    from: _from,
    weighIns: weighIns ?? _line(75, -0.2),
    days: days ?? _eats(2100),
    body: body,
    goal: goal,
    current: current ?? _target(2100),
    previousBurn: previous,
  ),
);

MealEntry _meal(
  String date,
  MealSlot slot, {
  double kcal = 600,
  double? costRm,
  String? paymentId,
}) => MealEntry(
  id: '$date${slot.name}$kcal',
  date: date,
  slot: slot,
  foodId: 'f',
  name: 'Food',
  grams: 100,
  isCooked: false,
  kcal: kcal,
  proteinG: 20,
  carbG: 50,
  fatG: 10,
  costRm: costRm,
  costMethod: CostMethod.ingredients,
  mealPaymentId: paymentId,
  inputMethod: InputMethod.manual,
  createdAt: DateTime(2026, 12),
  updatedAt: DateTime(2026, 12),
  deleted: false,
);

DayMark _mark(
  String date, {
  bool breakfast = false,
  bool lunch = false,
  bool dinner = false,
  bool partly = false,
}) => DayMark(
  date: date,
  skippedBreakfast: breakfast,
  skippedLunch: lunch,
  skippedDinner: dinner,
  partlyLogged: partly,
  updatedAt: DateTime(2026, 12),
  deleted: false,
);

Goal _goal(String id, String start, int kcal) => Goal(
  id: id,
  type: GoalType.cut,
  rateKgPerWeek: 0.5,
  kcalTarget: kcal,
  proteinG: 150,
  carbG: 200,
  fatG: 68,
  startDate: start,
  limitOverrideAck: false,
  updatedAt: DateTime(2026, 12),
  deleted: false,
);

TargetAdjustment _adjustment(
  String date,
  int kcal, {
  String goal = 'g',
  CheckInOutcome outcome = CheckInOutcome.accepted,
  double? burn = 2400,
  CheckInReason? reason,
}) => TargetAdjustment(
  id: date,
  goalId: goal,
  date: date,
  outcome: outcome,
  reason: reason,
  windowStart: '2026-11-01',
  windowEnd: '2026-11-28',
  weighIns: 10,
  completeDays: 20,
  burnKcal: burn,
  oldKcal: 2100,
  oldProteinG: 150,
  oldCarbG: 200,
  oldFatG: 68,
  kcalTarget: kcal,
  proteinG: 150,
  carbG: 200,
  fatG: 68,
  updatedAt: DateTime(2026, 12),
  deleted: false,
);

void main() {
  group('the estimate', () {
    test('is exact on clean data', () {
      final e = _check().estimate!;
      // 2,100 eaten, 0.2 kg a week lost: 220 kcal a day from the body.
      expect(e.avgIntakeKcal, closeTo(2100, 0.01));
      expect(e.trendKgPerWeek, closeTo(-0.2, 1e-6));
      expect(e.trendWeightKg, closeTo(74.2, 1e-6));
      expect(e.measuredBurnKcal, closeTo(2320, 0.01));
    });

    test('moves half way from the last one on good data', () {
      final e = _check(previous: 2400).estimate!;
      expect(e.previousBurnKcal, 2400);
      expect(e.burnKcal, closeTo(2360, 0.01));
    });

    test('starts from the formula at the trend weight', () {
      final e = _check().estimate!;
      expect(e.previousBurnKcal, e.formulaBurnKcal);
      expect(
        e.formulaBurnKcal,
        closeTo(formulaBurn(_man.withWeight(74.2)), 1e-6),
      );
    });

    test('moves less on thin data', () {
      final thin = _check(
        previous: 2400,
        weighIns: [
          for (final (i, w) in _line(75, -0.2).indexed)
            if (i.isEven && i < 12) w,
        ],
        days: _eats(2100, days: 10),
      );
      expect(thin.goodData, isFalse);
      // 6 of 12 weigh-ins and 10 of 20 days: a quarter of the way.
      expect(thin.estimate!.burnKcal, closeTo(2380, 0.01));
    });

    test('one salty dinner barely moves it', () {
      final odd = _line(75, -0.2);
      odd.last = (date: odd.last.date, kg: odd.last.kg + 4);
      final clean = _check().estimate!.trendKgPerWeek;
      const plain = (4 * 14 / 1120) * 7; // what least squares would add
      final got = _check(weighIns: odd).estimate!.trendKgPerWeek - clean;
      expect(got, lessThan(plain / 4));
    });

    test('leaves out days that aren\'t complete, and today', () {
      final e = _check(
        days: [
          ..._eats(2100, days: 20),
          for (var i = 20; i < 28; i++)
            (date: addDays(_from, i), kcal: 300, complete: false),
          (date: _today, kcal: 500, complete: true),
        ],
      );
      expect(e.completeDays, 20);
      expect(e.estimate!.avgIntakeKcal, closeTo(2100, 0.01));
    });
  });

  group('too little data changes nothing and says what is missing', () {
    test('weigh-ins', () {
      final c = _check(weighIns: _line(75, -0.2).take(4).toList());
      expect(c.estimate, isNull);
      expect(c.reason, CheckInReason.notEnoughData);
      expect(c.changes, isFalse);
      expect(c.weighInsShort, 2);
      expect(c.spanShort, isTrue);
      expect(c.daysShort, 0);
    });

    test('complete days', () {
      final c = _check(days: _eats(2100, days: 7));
      expect(c.estimate, isNull);
      expect(c.daysShort, 3);
    });

    test('nothing at all', () {
      final c = _check(weighIns: [], days: []);
      expect(c.estimate, isNull);
      expect((c.weighInsShort, c.daysShort), (6, 10));
    });
  });

  group('new targets', () {
    test('keep the planned rate', () {
      // Burn 2,320, minus 550 for half a kilo a week.
      final c = _check(previous: 2320, current: _target(1900));
      expect(c.next.kcal, 1770);
      expect(c.reason, isNull);
      expect(
        c.next.proteinG * 4 + c.next.carbG * 4 + c.next.fatG * 9,
        closeTo(1770, 6),
      );
    });

    test('change by at most 200 kcal a week, either way', () {
      final down = _check(previous: 2320, current: _target(2100));
      expect(down.next.kcal, 1900);
      expect(down.reason, CheckInReason.stepLimit);
      final up = _check(previous: 2320, current: _target(1500));
      expect(up.next.kcal, 1700);
      expect(up.reason, CheckInReason.stepLimit);
    });

    test('stop at the calorie floor', () {
      final c = _check(
        previous: 1900,
        days: _eats(1700),
        current: _target(1600),
      );
      expect(c.next.kcal, 1500);
      expect(c.reason, CheckInReason.calorieFloor);
    });

    test('never go lower than a target already under the floor (A9)', () {
      final c = _check(
        previous: 1900,
        days: _eats(1700),
        goal: const GoalInput(
          type: GoalType.cut,
          rateKgPerWeek: 0.5,
          overrideAck: true,
        ),
        current: _target(1400),
      );
      expect(c.next.kcal, 1400);
      expect(c.reason, CheckInReason.calorieFloor);
      expect(c.changes, isFalse);
    });

    test('losing too fast raises the target', () {
      final c = _check(
        weighIns: _line(75, -1),
        days: _eats(1700),
        current: _target(1700),
        previous: 2750,
      );
      expect(c.next.kcal, 1900);
    });

    test('maintain aims at the burn itself', () {
      final c = _check(
        goal: const GoalInput(type: GoalType.maintain, rateKgPerWeek: 0),
        previous: 2320,
        current: _target(2250),
      );
      expect(c.next.kcal, 2320);
    });

    test('protein follows the trend weight, in steps of 5 g', () {
      // 74.2 kg × 2.0 = 148 g.
      expect(_check(current: _target(2100)).next.proteinG, 150);
      expect(_check(current: _target(2100, protein: 153)).next.proteinG, 148);
    });

    test('a burn far from the formula is marked odd', () {
      final c = _check(days: _eats(1300));
      expect(c.reason, CheckInReason.oddEstimate);
    });

    test('an estimate equal to the formula changes nothing', () {
      final plain = computeTargets(_man, _cut);
      final same = computeTargets(_man, _cut, tdeeOverride: formulaBurn(_man));
      expect(
        (same.kcal, same.proteinG, same.carbG, same.fatG),
        (plain.kcal, plain.proteinG, plain.carbG, plain.fatG),
      );
    });

    test('training days share out the new target, week total unchanged', () {
      final t = _check(previous: 2320, current: _target(1900)).next;
      final week = [
        for (var d = 1; d <= 7; d++)
          targetsForDay(
            kcal: t.kcal,
            proteinG: t.proteinG,
            carbG: t.carbG,
            fatG: t.fatG,
            weekday: d,
            trainingWeekdays: {1, 2, 4, 5},
            moreOnTrainingDays: true,
          ).kcal,
      ].reduce((a, b) => a + b);
      expect(week, closeTo(t.kcal * 7, 35));
    });
  });

  group('a complete day', () {
    const d = '2026-12-01';
    List<IntakeDay> days(List<MealEntry> e, [List<DayMark> m = const []]) =>
        intakeDays(e, m, from: '2026-11-20', to: '2026-12-10');
    final two = [_meal(d, MealSlot.lunch), _meal(d, MealSlot.dinner)];

    test('has breakfast, lunch and dinner', () {
      expect(days(two).single.complete, isFalse);
      final all = days([...two, _meal(d, MealSlot.breakfast)]).single;
      expect(all.complete, isTrue);
      expect(all.kcal, 1800);
    });

    test('or a missing one marked skipped', () {
      expect(days(two, [_mark(d, breakfast: true)]).single.complete, isTrue);
      expect(days(two, [_mark(d, lunch: true)]).single.complete, isFalse);
    });

    test('unless the user says it wasn\'t all logged', () {
      final marks = [_mark(d, breakfast: true, partly: true)];
      expect(days(two, marks).single.complete, isFalse);
    });

    test('a day with nothing logged is left out, even all skipped', () {
      final marks = [_mark(d, breakfast: true, lunch: true, dinner: true)];
      expect(days([], marks), isEmpty);
    });
  });

  group('when it is due', () {
    bool due(
      String today, {
      String goal = '2026-11-01',
      String? last,
      String? resumed,
      bool paused = false,
      int weekday = 1,
    }) => checkInDue(
      today: today,
      weekday: weekday,
      goalStart: goal,
      lastCheckIn: last,
      resumed: resumed,
      paused: paused,
    );

    test('on its day, and after until it is answered', () {
      expect(due('2026-12-14', last: '2026-12-07'), isTrue);
      expect(due('2026-12-16', last: '2026-12-07'), isTrue);
      expect(due('2026-12-16', last: '2026-12-14'), isFalse);
      expect(due('2026-12-20', last: '2026-12-14'), isFalse);
      expect(due('2026-12-21', last: '2026-12-14'), isTrue);
    });

    test('not the day after answering last week\'s late', () {
      expect(due('2026-12-14', last: '2026-12-13'), isFalse);
      expect(due('2026-12-21', last: '2026-12-13'), isTrue);
    });

    test('not in a goal\'s first 14 days', () {
      expect(due('2026-12-14', goal: '2026-12-01'), isFalse);
      expect(due('2026-12-14', goal: '2026-11-30'), isTrue);
      expect(due('2026-12-16', goal: '2026-12-01'), isFalse);
    });

    test('not while paused, nor until 10 days after', () {
      expect(due('2026-12-14', paused: true), isFalse);
      expect(due('2026-12-14', resumed: '2026-12-08'), isFalse);
      expect(due('2026-12-21', resumed: '2026-12-08'), isTrue);
    });

    test('on the weekday picked', () {
      expect(due('2026-12-16', weekday: 3, last: '2026-12-09'), isTrue);
      expect(due('2026-12-15', weekday: 3, last: '2026-12-09'), isFalse);
    });
  });

  test('the window starts at the goal or the end of a break', () {
    String from({String goal = '2026-01-01', String? resumed}) =>
        windowStart(today: _today, goalStart: goal, resumed: resumed);
    expect(from(), '2026-11-16');
    expect(from(goal: '2026-11-25'), '2026-11-25');
    expect(from(goal: '2026-11-25', resumed: '2026-12-01'), '2026-12-01');
    expect(from(resumed: '2026-10-01'), '2026-11-16');
  });

  test('four empty days in a row suggest a pause', () {
    expect(emptySince('2026-12-10', _today), isNull);
    expect(emptySince('2026-12-09', _today), '2026-12-10');
    expect(emptySince(null, _today), isNull);
  });

  test('a break that was paused is not suggested again', () {
    String? since(String today) =>
        emptySince('2026-12-08', today, resumed: '2026-12-14');
    expect(since('2026-12-14'), isNull);
    expect(since('2026-12-17'), isNull);
    // Four more empty days are a new break, from the day they resumed.
    expect(since('2026-12-18'), '2026-12-14');
    // An old pause changes nothing.
    expect(
      emptySince('2026-12-08', '2026-12-14', resumed: '2026-12-01'),
      '2026-12-09',
    );
  });

  group('the targets on a day', () {
    final goals = [
      _goal('old', '2026-10-01', 2600),
      _goal('g', '2026-11-01', 2100),
    ];
    final rows = [
      _adjustment('2026-11-16', 2000),
      _adjustment('2026-11-23', 1950, outcome: CheckInOutcome.kept),
      _adjustment('2026-11-30', 1900, outcome: CheckInOutcome.auto),
      _adjustment('2026-12-07', 1800, outcome: CheckInOutcome.undone),
    ];
    int on(String? day) => targetsOn(day, goals, rows)!.targets.kcal;

    test('are the ones that applied then', () {
      expect(on('2026-10-10'), 2600);
      expect(on('2026-11-15'), 2100);
      expect(on('2026-11-16'), 2000);
      expect(on('2026-11-29'), 2000);
      expect(on('2026-11-30'), 1900);
      expect(on('2026-12-10'), 1900);
      expect(on(null), 1900);
    });

    test('a new goal starts from its own', () {
      final t = targetsOn('2026-12-10', [
        ...goals,
        _goal('new', '2026-12-09', 2300),
      ], rows)!;
      expect(t.targets.kcal, 2300);
      expect(t.adjustment, isNull);
    });

    test('days before the first goal use it, and no goal is null', () {
      expect(on('2026-01-01'), 2600);
      expect(targetsOn(null, [], rows), isNull);
    });
  });

  group('the burn carried over', () {
    test('is the latest estimate, whatever was done with it', () {
      final rows = [
        _adjustment('2026-12-07', 1900, burn: 2300, goal: 'other'),
        _adjustment('2026-11-30', 1900, burn: 2500),
      ];
      expect(learnedBurn(rows, _today), 2300);
      expect(
        learnedBurn([
          ...rows,
          _adjustment(
            '2026-12-13',
            1900,
            burn: 1500,
            outcome: CheckInOutcome.skipped,
          ),
          _adjustment('2026-12-12', 1900, burn: null),
        ], _today),
        2300,
      );
    });

    test('leaves out one that looked wrong, unless it was used', () {
      double? after(CheckInOutcome outcome, CheckInReason reason) =>
          learnedBurn([
            _adjustment('2026-12-07', 1900, burn: 2300),
            _adjustment(
              '2026-12-13',
              1900,
              burn: 1500,
              outcome: outcome,
              reason: reason,
            ),
          ], _today);
      expect(after(CheckInOutcome.kept, CheckInReason.oddEstimate), 2300);
      expect(after(CheckInOutcome.undone, CheckInReason.oddEstimate), 2300);
      expect(after(CheckInOutcome.accepted, CheckInReason.oddEstimate), 1500);
      expect(after(CheckInOutcome.kept, CheckInReason.stepLimit), 1500);
    });

    test('unless it is old', () {
      expect(learnedBurn([_adjustment('2026-08-01', 1900)], _today), isNull);
    });
  });

  test('what 1,000 kcal costs counts priced food only', () {
    final payment = MealPayment(
      id: 'p',
      date: '2026-12-01',
      slot: MealSlot.lunch,
      priceRm: 9,
      updatedAt: DateTime(2026, 12),
      deleted: false,
    );
    final entries = [
      _meal('2026-12-01', MealSlot.breakfast, kcal: 500, costRm: 3),
      _meal('2026-12-01', MealSlot.lunch, kcal: 1000, paymentId: 'p'),
      _meal('2026-12-01', MealSlot.dinner, kcal: 700),
    ];
    expect(rmPer1000Kcal(entries, [payment]), closeTo(8, 1e-9));
    expect(rmPer1000Kcal([entries.last], []), isNull);
  });
}
