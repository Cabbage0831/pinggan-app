import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/app/version.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/domain/reminder_text.dart';
import 'package:pinggan_app/domain/reminders.dart';
import 'package:pinggan_app/domain/splits.dart';

Reminder _row(
  ReminderKind kind, {
  MealSlot? slot,
  int? weekday,
  int minute = 0,
  bool enabled = true,
}) => Reminder(
  id: 1,
  kind: kind,
  slot: slot,
  weekday: weekday,
  minuteOfDay: minute,
  enabled: enabled,
);

void main() {
  group('settings', () {
    test('start off, at the default times', () {
      final s = reminderSettings(const []);
      expect(s.map((r) => (r.kind, r.slot, r.minuteOfDay, r.enabled)), [
        (ReminderKind.meal, MealSlot.breakfast, 480, false),
        (ReminderKind.meal, MealSlot.lunch, 780, false),
        (ReminderKind.meal, MealSlot.dinner, 1170, false),
        (ReminderKind.weighIn, null, 450, false),
        (ReminderKind.workout, null, 1080, false),
        (ReminderKind.workoutFollowUp, null, 0, false),
        (ReminderKind.budget, null, 0, false),
      ]);
    });

    ReminderSetting of(ReminderKind kind, List<Reminder> rows) =>
        reminderSettings(rows).firstWhere((r) => r.kind == kind);

    test('stored rows win over the defaults', () {
      final s = reminderSettings([
        _row(ReminderKind.meal, slot: MealSlot.lunch, minute: 750),
      ]);
      expect((s[1].minuteOfDay, s[1].enabled), (750, true));
      expect(s[0].enabled, isFalse);
    });

    test('a row for one weekday is never taken for the reminder', () {
      final w = of(ReminderKind.workout, [
        _row(ReminderKind.workout, weekday: 3, minute: 600),
        _row(ReminderKind.workout, minute: 1080, enabled: false),
      ]);
      expect((w.minuteOfDay, w.enabled), (1080, false));
      expect((w.minuteOn(3), w.minuteOn(4)), (600, 1080));

      final weigh = of(ReminderKind.weighIn, [
        _row(ReminderKind.weighIn, minute: 450),
        _row(ReminderKind.weighIn, weekday: 7, minute: 450, enabled: false),
      ]);
      expect(weigh.enabled, isTrue);
      expect(weigh.offDays, {7});
    });

    test('the follow-up is on with the workout reminder until turned off', () {
      final workout = _row(ReminderKind.workout, minute: 1080);
      final off = _row(ReminderKind.workoutFollowUp, enabled: false);
      final on = _row(ReminderKind.workoutFollowUp);
      const kind = ReminderKind.workoutFollowUp;
      expect(of(kind, [workout]).enabled, isTrue);
      expect(of(kind, [workout, off]).enabled, isFalse);
      expect(of(kind, [on]).enabled, isFalse);
    });

    test('workout times are an hour after the reminder', () {
      expect(workoutMinute(1080), 19 * 60);
      // Could be set before schema 8; never "24:30".
      expect(minuteLabel(workoutMinute(23 * 60 + 30)), '23:59');
      expect(workoutReminderMinute(19 * 60), 1080);
      expect(workoutReminderMinute(60), 0);
      expect(workoutReminderMinute(59), isNull);
    });
  });

  group('bookings', () {
    // A Monday, at noon.
    final monday = DateTime(2026, 12, 21, 12);

    SplitDraft split({bool rolling = false}) => SplitDraft(
      name: 'Push/Pull/Legs',
      startDate: '2026-12-21',
      rollMissedDays: rolling,
      days: [
        DayDraft(id: 'push', name: 'Push', weekday: 1),
        DayDraft(id: 'pull', name: 'Pull', weekday: 3),
        DayDraft(id: 'legs', name: 'Legs', weekday: 5),
        DayDraft(name: 'Rest', weekday: 7, isRest: true),
        DayDraft(name: 'Spare'),
      ],
    );

    ReminderBookings book(
      List<Reminder> rows, {
      SplitDraft? on,
      List<DoneSession> sessions = const [],
      Set<String> weighIns = const {},
      bool quiet = false,
      DateTime? now,
    }) => reminderBookings(
      settings: reminderSettings(rows),
      split: on,
      sessions: sessions,
      facts: ReminderFacts(
        weighIns: [for (final d in weighIns) (date: d, kg: 60)],
      ),
      quiet: quiet,
      now: now ?? monday,
    );

    List<ReminderPlan> block(ReminderBookings b, int first) => [
      for (final p in b.plans)
        if (p.id >= first && p.id < first + bookedDays) p,
    ];

    final weighIn = _row(ReminderKind.weighIn, minute: 450);
    final workout = _row(ReminderKind.workout, minute: 1080);

    test('meals repeat daily, on or not by their switch', () {
      final b = book([
        _row(ReminderKind.meal, slot: MealSlot.breakfast, minute: 480),
        _row(
          ReminderKind.meal,
          slot: MealSlot.dinner,
          minute: 1170,
          enabled: false,
        ),
      ], on: split());
      final p = b.plans.single;
      expect((p.id, p.title, p.daily), (2000, 'Log your breakfast', true));
      expect(p.at, DateTime(2026, 12, 22, 8));
    });

    test('nothing on books nothing, nor do budget alerts', () {
      final b = book([_row(ReminderKind.budget)], on: split());
      expect(b.plans, isEmpty);
      expect(b.keepShowing, isEmpty);
    });

    test('weigh-ins: each day not logged, over the month end', () {
      final b = book([weighIn], now: DateTime(2026, 12, 21, 6));
      final days = block(b, weighInReminderIds);
      expect(days, hasLength(14));
      expect(days.first.at, DateTime(2026, 12, 21, 7, 30));
      expect(days.last.at, DateTime(2027, 1, 3, 7, 30));
      expect(days.map((p) => p.id).toSet(), hasLength(14));
      expect(days.every((p) => p.tap == ReminderTap.weighIn), isTrue);
    });

    test('weighing in takes today out, and off the screen', () {
      final id = reminderIdOn(weighInReminderIds, monday);
      // 7:30 has passed. It may be showing, and isn't booked again.
      final before = book([weighIn]);
      expect(before.keepShowing, contains(id));
      expect(before.plans.map((p) => p.id), isNot(contains(id)));
      final after = book([weighIn], weighIns: {'2026-12-21'});
      expect(after.keepShowing, isEmpty);
      expect(block(after, weighInReminderIds), hasLength(13));
    });

    test('weigh-in days turned off are left out', () {
      final b = book([
        weighIn,
        for (final w in [2, 4, 6, 7])
          _row(ReminderKind.weighIn, weekday: w, enabled: false),
      ], now: DateTime(2026, 12, 21, 6));
      expect(block(b, weighInReminderIds).map((p) => p.at.weekday), [
        1, 3, 5, 1, 3, 5, //
      ]);
    });

    test('workouts: training days, with the follow-up 3 h later', () {
      final b = book([workout], on: split());
      expect(block(b, workoutReminderIds).map((p) => (p.at, p.title)).take(3), [
        (DateTime(2026, 12, 21, 18), 'Workout today: Push'),
        (DateTime(2026, 12, 23, 18), 'Workout today: Pull'),
        (DateTime(2026, 12, 25, 18), 'Workout today: Legs'),
      ]);
      final late = block(b, followUpReminderIds);
      expect(late, hasLength(6));
      expect(late.first.at, DateTime(2026, 12, 21, 21));
      expect(late.first.title, 'Still time for Push today');
      expect(late.first.body, isNot(contains('moves')));
      expect(
        b.plans.every((p) => p.id >= 2000 && p.id < budgetAlertId),
        isTrue,
      );
      expect(b.plans.map((p) => p.id).toSet(), hasLength(b.plans.length));
    });

    test('no split, or none of it on the calendar: nothing', () {
      expect(book([workout]).plans, isEmpty);
      final loose = SplitDraft(
        name: 'x',
        days: [DayDraft(name: 'Push')],
      );
      expect(book([workout], on: loose).plans, isEmpty);
    });

    test('a day can have its own time', () {
      final b = book([
        workout,
        _row(ReminderKind.workout, weekday: 3, minute: 540),
      ], on: split());
      expect(block(b, workoutReminderIds).map((p) => p.at.hour).take(3), [
        18,
        9,
        18,
      ]);
      expect(block(b, followUpReminderIds)[1].at.hour, 12);
    });

    test('follow-ups come by 23:00 or not at all', () {
      ReminderBookings at(int minute) =>
          book([_row(ReminderKind.workout, minute: minute)], on: split());
      expect(block(at(20 * 60), followUpReminderIds), hasLength(6));
      expect(block(at(20 * 60 + 1), followUpReminderIds), isEmpty);
      expect(block(at(23 * 60 + 30), workoutReminderIds), hasLength(6));
    });

    test('the follow-up can be turned off alone', () {
      final b = book([
        workout,
        _row(ReminderKind.workoutFollowUp, enabled: false),
      ], on: split());
      expect(block(b, workoutReminderIds), hasLength(6));
      expect(block(b, followUpReminderIds), isEmpty);
    });

    test('a started workout is done for today', () {
      final b = book(
        [workout],
        on: split(),
        sessions: [(date: '2026-12-21', dayId: 'push')],
      );
      expect(block(b, workoutReminderIds).first.title, 'Workout today: Pull');
      expect(block(b, followUpReminderIds).first.at.day, 23);
      expect(b.keepShowing, isEmpty);
    });

    test('rolling: the same workout waits until it is started', () {
      List<String> titles(List<DoneSession> sessions) => [
        for (final p in block(
          book([workout], on: split(rolling: true), sessions: sessions),
          workoutReminderIds,
        ).take(2))
          p.title,
      ];
      expect(titles([]), ['Workout today: Push', 'Workout today: Push']);
      expect(titles([(date: '2026-12-21', dayId: 'push')]), [
        'Workout today: Pull',
        'Workout today: Pull',
      ]);
      final late = block(
        book([workout], on: split(rolling: true)),
        followUpReminderIds,
      );
      expect(late.first.body, contains('moves to your next training day'));
    });

    test('a break holds back weigh-ins and workouts, not meals', () {
      final b = book(
        [
          weighIn,
          workout,
          _row(ReminderKind.meal, slot: MealSlot.lunch, minute: 780),
        ],
        on: split(),
        quiet: true,
      );
      expect(b.plans.single.title, 'Log your lunch');
      expect(b.keepShowing, isEmpty);
    });

    test('the last notice comes the day after the last booking', () {
      final last = book([weighIn]).plans.last;
      expect((last.id, last.at), (pausedNoticeId, DateTime(2027, 1, 4, 7, 30)));
    });

    test('a date keeps its ID whichever day it is booked on', () {
      final date = DateTime(2026, 12, 25);
      int idOn(DateTime now) => block(
        book([weighIn], now: now),
        weighInReminderIds,
      ).firstWhere((p) => p.at.day == date.day && p.at.month == 12).id;
      expect(idOn(monday), idOn(DateTime(2026, 12, 24, 12)));
    });
  });

  test('budget alert levels', () {
    expect(budgetAlertLevel(100, null), isNull);
    expect(budgetAlertLevel(119, 150), isNull);
    expect(budgetAlertLevel(120, 150), 80);
    expect(budgetAlertLevel(150, 150), 100);
  });

  test('next occurrence', () {
    final now = DateTime(2026, 11, 30, 12, 0);
    expect(nextOccurrence(now, 13 * 60), DateTime(2026, 11, 30, 13, 0));
    expect(nextOccurrence(now, 12 * 60), DateTime(2026, 12, 1, 12, 0));
  });

  test('minute labels', () {
    expect(minuteLabel(480), '8:00');
    expect(minuteLabel(1170), '19:30');
  });

  test('the version in Settings matches pubspec.yaml', () {
    final line = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((l) => l.startsWith('version:'));
    expect(line.split(':').last.trim().split('+').first, appVersion);
  });
}
