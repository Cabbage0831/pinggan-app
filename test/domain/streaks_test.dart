import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/domain/splits.dart';
import 'package:pinggan_app/domain/streaks.dart';

/// 'YYYY-MM-DD' in December 2026; the 21st is a Monday.
String dec(int day) => isoDay(DateTime(2026, 12, day));

DoneSession on(String date) => (date: date, dayId: 'x');

void main() {
  final monday = DateTime(2026, 12, 21);

  group('weigh-ins in a row', () {
    test('count back from the day before, and stop at a missed day', () {
      final days = {dec(15), dec(17), dec(18), dec(19), dec(20)};
      expect(weighInStreak(days, before: monday), 4);
      // As if nothing more is logged: Monday is missed by Tuesday.
      expect(weighInStreak(days, before: DateTime(2026, 12, 22)), 0);
      expect(weighInStreak({}, before: monday), 0);
    });

    test('days off and breaks neither break it nor add to it', () {
      final days = {dec(14), dec(16), dec(18), dec(19)};
      const mwf = {2, 4, 6, 7};
      expect(weighInStreak(days, before: monday, offDays: mwf), 3);
      expect(
        weighInStreak(
          {dec(14), dec(15), dec(17), dec(20)},
          before: monday,
          breaks: [(from: dec(16), to: dec(19))],
        ),
        3,
      );
    });

    test('reach a milestone once, on the day that does it', () {
      final week = {for (var d = 15; d <= 21; d++) dec(d)};
      expect(weighInMilestone(week, today: monday), 7);
      expect(weighInMilestone({...week, dec(14)}, today: monday), isNull);
      // Sunday reached it; Monday is a day off, so it isn't said again.
      final before = {for (var d = 13; d <= 21; d++) dec(d)};
      expect(weighInMilestone(before, today: monday, offDays: {1}), isNull);
    });
  });

  group('weeks of workouts', () {
    final split = SplitDraft(
      name: 'Two days',
      days: [
        DayDraft(id: 'a', name: 'A', weekday: 1),
        DayDraft(id: 'b', name: 'B', weekday: 4),
        DayDraft(name: 'Rest', weekday: 7, isRest: true),
        DayDraft(name: 'Spare'),
      ],
    );

    /// Two workouts in each of [n] full weeks before the 21st.
    List<DoneSession> weeks(int n) => [
      for (var i = 1; i <= n; i++) ...[
        on(isoDay(DateTime(2026, 12, 21 - 7 * i))),
        on(isoDay(DateTime(2026, 12, 24 - 7 * i))),
      ],
    ];

    test('count full weeks before this one', () {
      expect(workoutWeekStreak(split, weeks(3), day: monday), 3);
      expect(workoutWeekStreak(split, weeks(3).sublist(1), day: monday), 0);
      expect(workoutWeekStreak(split, const [], day: monday), 0);
      final unscheduled = SplitDraft(
        name: 'None',
        days: [DayDraft(name: 'Spare')],
      );
      expect(workoutWeekStreak(unscheduled, weeks(3), day: monday), 0);
    });

    test('a break in a week leaves it out', () {
      final sessions = weeks(3)..remove(on(dec(17)));
      final off = [(from: dec(16), to: dec(18))];
      expect(workoutWeekStreak(split, sessions, day: monday), 0);
      expect(workoutWeekStreak(split, sessions, day: monday, breaks: off), 2);
      // Still on, with nothing logged since: the walk back ends.
      expect(
        workoutWeekStreak(
          split,
          weeks(1),
          day: monday,
          breaks: [(from: '2026-01-01', to: null)],
        ),
        0,
      );
    });

    test('this week is on schedule until a training day is missed', () {
      final friday = DateTime(2026, 12, 25);
      expect(onScheduleBefore(monday, split, const []), isTrue);
      expect(onScheduleBefore(friday, split, [on(dec(21))]), isFalse);
      expect(
        onScheduleBefore(friday, split, [on(dec(21)), on(dec(24))]),
        isTrue,
      );
    });

    test('reach a milestone with the workout that completes the week', () {
      final thursday = DateTime(2026, 12, 24);
      final three = [...weeks(3), on(dec(21))];
      expect(workoutMilestone(split, three, date: monday), isNull);
      final four = [...three, on(dec(24))];
      expect(workoutMilestone(split, four, date: thursday), 4);
      // A third workout that week doesn't say it again.
      final extra = [...four, on(dec(26))];
      expect(
        workoutMilestone(split, extra, date: DateTime(2026, 12, 26)),
        isNull,
      );
    });
  });
}
