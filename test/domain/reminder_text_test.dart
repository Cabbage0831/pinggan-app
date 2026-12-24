import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/enums.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/domain/progress.dart';
import 'package:pinggan_app/domain/reminder_text.dart';
import 'package:pinggan_app/domain/splits.dart';
import 'package:pinggan_app/domain/training.dart';

void main() {
  final monday = DateTime(2026, 12, 21);

  /// A weigh-in [ago] days before Monday the 21st.
  WeightPoint weigh(int ago, [double kg = 80]) =>
      (date: isoDay(DateTime(2026, 12, 21 - ago)), kg: kg);

  group('weigh-in', () {
    const cut = (type: GoalType.cut, rateKgPerWeek: 0.5);
    String body(ReminderFacts f, {Set<int> offDays = const {}}) =>
        weighInText(monday, f, offDays: offDays).body;

    test('plain with nothing to go on', () {
      expect(weighInText(monday, const ReminderFacts()), (
        title: 'Time to weigh in',
        body: 'Best before breakfast.',
      ));
    });

    test('counts a short streak, and warns about a longer one', () {
      expect(
        body(ReminderFacts(weighIns: [weigh(2), weigh(1)])),
        'Day 3 of weighing in. Keep it going.',
      );
      final three = ReminderFacts(weighIns: [weigh(3), weigh(2), weigh(1)]);
      expect(
        body(three),
        'Your 3-day streak is on the line. 10 seconds on the scale saves it.',
      );
      // Only while it's true: by Tuesday, Monday was missed.
      expect(
        weighInText(DateTime(2026, 12, 22), three).body,
        'Best before breakfast.',
      );
      expect(
        body(three, offDays: {3}),
        startsWith('Your 3 weigh-ins in a row are on the line.'),
      );
    });

    test('gives the trend, as Progress works it out', () {
      final points = [
        for (var ago = 24; ago >= 3; ago -= 3) weigh(ago, 80 + ago * 0.6 / 7),
      ];
      expect(
        body(ReminderFacts(weighIns: points, goal: cut)),
        'Down about 0.6 kg a week. On track for your goal.',
      );
      expect(kgPerWeek(points), closeTo(-0.6, 1e-6));
      expect(
        body(
          ReminderFacts(
            weighIns: points,
            goal: (type: GoalType.maintain, rateKgPerWeek: 0),
          ),
        ),
        'Down about 0.6 kg a week. Your goal is to hold steady.',
      );
      expect(
        body(
          ReminderFacts(
            weighIns: points,
            goal: (type: GoalType.bulk, rateKgPerWeek: 0.25),
          ),
        ),
        'Down about 0.6 kg a week. Your goal is 0.25 kg.',
      );
    });

    test('check-in day comes first, and never says one is ready', () {
      ReminderFacts facts(int weighIns, {String? lastCheckIn}) => ReminderFacts(
        weighIns: [for (var i = weighIns; i > 0; i--) weigh(i)],
        goal: cut,
        checkIn: (
          weekday: 1,
          goalStart: '2026-11-01',
          lastCheckIn: lastCheckIn,
          resumed: null,
        ),
      );
      // Enough weigh-ins says nothing about full days of food.
      expect(weighInText(monday, facts(6)), (
        title: 'It\'s check-in day',
        body: 'Weigh in, then open Today.',
      ));
      expect(body(facts(4)), 'Your check-in needs 2 more weigh-ins.');
      expect(body(facts(5)), 'Your check-in needs 1 more weigh-in.');
      expect(
        weighInText(DateTime(2026, 12, 22), facts(6)).title,
        'Time to weigh in',
      );
      expect(
        body(facts(6, lastCheckIn: '2026-12-21')),
        contains('on the line'),
      );
    });
  });

  group('workout', () {
    final push = DayDraft(
      id: 'push',
      name: 'Push',
      weekday: 1,
      exercises: [
        ExerciseTarget.forRange('bench', sets: 3, repMin: 6, repMax: 8),
        ExerciseTarget.forRange('raise', sets: 3, repMin: 12, repMax: 15),
      ],
    );
    SplitDraft split({int? deloadWeek}) => SplitDraft(
      name: 'Mine',
      days: [push],
      weeks: deloadWeek == null ? null : 4,
      deloadWeek: deloadWeek,
      startDate: '2026-12-21',
    );

    ReminderFacts bench(
      List<int> reps, {
      double kg = 60,
      Equipment equipment = Equipment.barbell,
    }) => ReminderFacts(
      lifts: {
        'bench': (
          name: 'Bench Press',
          equipment: equipment,
          last: <LoggedSet>[
            for (final (i, r) in reps.indexed)
              (setNo: i + 1, reps: r, loadKg: kg, rpe: null),
          ],
        ),
      },
    );

    String body(
      ReminderFacts f, {
      DayDraft? day,
      int? deloadWeek,
      List<DoneSession> sessions = const [],
    }) => workoutText(
      monday,
      day ?? push,
      split(deloadWeek: deloadWeek),
      sessions,
      f,
    ).body;

    test('previews the first exercise', () {
      expect(
        body(bench([8, 8, 8])),
        'Bench Press 3 × 6–8. Last time you hit every rep, so try 62.5 kg.',
      );
      expect(body(bench([8, 7, 6])), 'Bench Press 3 × 6–8 at 60 kg.');
      expect(
        body(bench([8, 8, 8], kg: 0, equipment: Equipment.bodyweight)),
        'Bench Press 3 × 6–8.',
      );
    });

    test('a deload week is half the sets and no increase', () {
      expect(
        body(bench([8, 8, 8]), deloadWeek: 1),
        'Lighter week: Bench Press 2 × 6–8 at 60 kg.',
      );
    });

    test('a new day gives its length', () {
      expect(body(const ReminderFacts()), '2 exercises, about 25 minutes.');
      expect(
        body(const ReminderFacts(), day: DayDraft(name: 'Empty')),
        'Tap to start it.',
      );
    });

    test('adds two full weeks or more in a row', () {
      final two = [
        for (final d in ['2026-12-14', '2026-12-07']) (date: d, dayId: 'push'),
      ];
      expect(
        body(bench([8, 7, 6]), sessions: two),
        'Bench Press 3 × 6–8 at 60 kg. 2 weeks without missing a session.',
      );
      expect(
        body(bench([8, 7, 6]), sessions: two.sublist(0, 1)),
        isNot(contains('weeks')),
      );
    });
  });
}
