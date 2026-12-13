import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/enums.dart';
import 'package:pinggan_app/domain/targets.dart';

BodyInput body({
  Sex sex = Sex.male,
  int age = 24,
  double heightCm = 178,
  double weightKg = 80,
  ActivityLevel activity = ActivityLevel.mostlySitting,
  int trainingDays = 0,
}) => BodyInput(
  sex: sex,
  age: age,
  heightCm: heightCm,
  weightKg: weightKg,
  activity: activity,
  trainingDays: trainingDays,
);

void main() {
  group('BMR (Mifflin-St Jeor)', () {
    test('man: 10 × 80 + 6.25 × 178 − 5 × 24 + 5', () {
      expect(bmrMifflinStJeor(body()), 1797.5);
    });
    test('woman: same body, −161 instead of +5', () {
      expect(bmrMifflinStJeor(body(sex: Sex.female)), 1631.5);
    });
  });

  group('activity factor', () {
    test('exercise days set the base', () {
      expect(activityFactor(ActivityLevel.mostlySitting, 0), 1.2);
      expect(activityFactor(ActivityLevel.mostlySitting, 2), 1.375);
      expect(activityFactor(ActivityLevel.mostlySitting, 3), 1.55);
      expect(activityFactor(ActivityLevel.mostlySitting, 5), 1.55);
      expect(activityFactor(ActivityLevel.mostlySitting, 6), 1.725);
      expect(activityFactor(ActivityLevel.mostlySitting, 7), 1.725);
    });
    test('time on your feet adds 0.1 a step', () {
      expect(activityFactor(ActivityLevel.onFeetSome, 6), closeTo(1.825, 1e-9));
      expect(activityFactor(ActivityLevel.onFeetMost, 6), closeTo(1.925, 1e-9));
    });
  });

  group('calorie target', () {
    test('maintain = TDEE, rounded to 10', () {
      final t = computeTargets(
        body(),
        const GoalInput(type: GoalType.maintain, rateKgPerWeek: 0.5),
      );
      expect(t.tdee, closeTo(2157, 1)); // 1797.5 × 1.2
      expect(t.kcal, 2160);
      expect(t.rateKgPerWeek, 0);
      expect(t.warnings, isEmpty);
    });

    test('cutting 0.5 kg a week eats 550 kcal under TDEE', () {
      final b = body(activity: ActivityLevel.onFeetSome, trainingDays: 6);
      final t = computeTargets(
        b,
        const GoalInput(type: GoalType.cut, rateKgPerWeek: 0.5),
      );
      // TDEE 1797.5 × 1.825 = 3280.4; minus 0.5 × 7700 / 7 = 550.
      expect(t.kcal, 2730);
      expect(t.warnings, isEmpty);
    });

    test('bulking 0.25 kg a week eats 275 kcal over TDEE', () {
      final t = computeTargets(
        body(),
        const GoalInput(type: GoalType.bulk, rateKgPerWeek: 0.25),
      );
      expect(t.kcal, 2430); // 2157 + 275 = 2432
    });
  });

  group('safety limits (FR-ACC-11, 12)', () {
    test('loss faster than 1% of body weight is capped unless confirmed', () {
      final b = body(activity: ActivityLevel.onFeetMost, trainingDays: 6);
      final capped = computeTargets(
        b,
        const GoalInput(type: GoalType.cut, rateKgPerWeek: 1.2),
      );
      expect(capped.warnings, contains(TargetWarning.lossRateTooFast));
      expect(capped.rateKgPerWeek, 0.8); // 1% of 80 kg

      final confirmed = computeTargets(
        b,
        const GoalInput(
          type: GoalType.cut,
          rateKgPerWeek: 1.2,
          overrideAck: true,
        ),
      );
      expect(confirmed.warnings, contains(TargetWarning.lossRateTooFast));
      expect(confirmed.rateKgPerWeek, 1.2);
      expect(confirmed.kcal, lessThan(capped.kcal));
    });

    test('exactly 1% is allowed without a warning', () {
      final t = computeTargets(
        body(),
        const GoalInput(type: GoalType.cut, rateKgPerWeek: 0.8),
      );
      expect(t.warnings, isNot(contains(TargetWarning.lossRateTooFast)));
    });

    test('recomp uses the same loss limits as cut', () {
      final t = computeTargets(
        body(),
        const GoalInput(type: GoalType.recomp, rateKgPerWeek: 1.0),
      );
      expect(t.warnings, contains(TargetWarning.lossRateTooFast));
    });

    test('a man\'s target is held at 1,500 kcal unless confirmed', () {
      // Small, sedentary: TDEE 1.2 × (600 + 1062.5 − 200 + 5) = 1761.
      final b = body(age: 40, heightCm: 170, weightKg: 60);
      final held = computeTargets(
        b,
        const GoalInput(type: GoalType.cut, rateKgPerWeek: 0.6),
      );
      expect(held.warnings, contains(TargetWarning.belowCalorieFloor));
      expect(held.kcal, 1500);

      final confirmed = computeTargets(
        b,
        const GoalInput(
          type: GoalType.cut,
          rateKgPerWeek: 0.6,
          overrideAck: true,
        ),
      );
      expect(confirmed.kcal, lessThan(1500));
    });

    test('a woman\'s floor is 1,200 kcal', () {
      final b = body(sex: Sex.female, age: 45, heightCm: 150, weightKg: 48);
      final t = computeTargets(
        b,
        const GoalInput(type: GoalType.cut, rateKgPerWeek: 0.48),
      );
      expect(t.warnings, contains(TargetWarning.belowCalorieFloor));
      expect(t.kcal, 1200);
    });

    test('bulking faster than 0.5% of body weight warns but is not capped', () {
      final t = computeTargets(
        body(),
        const GoalInput(type: GoalType.bulk, rateKgPerWeek: 0.5),
      );
      expect(t.warnings, contains(TargetWarning.gainRateTooFast));
      expect(t.rateKgPerWeek, 0.5);
    });
  });

  group('macros (FR-ACC-6)', () {
    test('protein 2.0 g/kg when cutting, 1.8 g/kg otherwise; fat 0.9 g/kg', () {
      final cut = computeTargets(
        body(),
        const GoalInput(type: GoalType.cut, rateKgPerWeek: 0.5),
      );
      expect(cut.proteinG, 160);
      expect(cut.fatG, 72);
      final bulk = computeTargets(
        body(),
        const GoalInput(type: GoalType.bulk, rateKgPerWeek: 0.25),
      );
      expect(bulk.proteinG, 144);
    });

    test('carbs fill the rest, so macros add up to the target', () {
      for (final goal in GoalType.values) {
        final t = computeTargets(
          body(activity: ActivityLevel.onFeetSome, trainingDays: 4),
          GoalInput(type: goal, rateKgPerWeek: 0.4),
        );
        final fromMacros = t.proteinG * 4 + t.carbG * 4 + t.fatG * 9;
        expect(fromMacros, closeTo(t.kcal, 4), reason: goal.name);
      }
    });

    test('very low targets trim fat, never below 0.6 g/kg, before carbs go negative', () {
      final b = body(sex: Sex.female, age: 60, heightCm: 150, weightKg: 100);
      final t = computeTargets(
        b,
        const GoalInput(
          type: GoalType.cut,
          rateKgPerWeek: 1.0,
          overrideAck: true,
        ),
      );
      expect(t.fatG, greaterThanOrEqualTo(60));
      expect(t.carbG, greaterThanOrEqualTo(0));
    });
  });

  group('targets by day (item 14)', () {
    DayTargets day(
      int weekday, {
      bool on = true,
      Set<int> train = const {1, 3, 5},
    }) => targetsForDay(
      kcal: 2400,
      proteinG: 140,
      carbG: 290,
      fatG: 72,
      weekday: weekday,
      trainingWeekdays: train,
      moreOnTrainingDays: on,
    );

    test('off: every day is the goal\'s', () {
      final d = day(1, on: false);
      expect((d.kcal, d.carbG, d.kind), (2400, 290, DayKind.flat));
    });

    test('training days get 10% more from carbs; the week still adds up', () {
      final train = day(1);
      expect(train.kind, DayKind.training);
      expect(train.kcal, 2640);
      expect(train.carbG, 350);
      expect(train.proteinG, 140);
      expect(train.fatG, 72);
      final rest = day(2);
      expect(rest.kind, DayKind.rest);
      // 3 days × 240 kcal more = 720 kcal off 4 days = 180 kcal each.
      expect(rest.kcal, 2220);
      expect(rest.carbG, 245);
      final week = [for (var w = 1; w <= 7; w++) day(w).kcal];
      expect(week.fold(0, (a, b) => a + b), 7 * 2400);
    });

    test('no split, or training every day: flat', () {
      expect(day(1, train: const {}).kind, DayKind.flat);
      expect(day(1, train: const {1, 2, 3, 4, 5, 6, 7}).kcal, 2400);
    });
  });
}
