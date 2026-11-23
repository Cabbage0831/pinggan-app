import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/app/version.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/domain/reminders.dart';
import 'package:pinggan_app/domain/splits.dart';

void main() {
  test('reminders start off, at the default times', () {
    final s = reminderSettings(const []);
    expect(s.map((r) => (r.kind, r.slot, r.minuteOfDay, r.enabled)), [
      (ReminderKind.meal, MealSlot.breakfast, 480, false),
      (ReminderKind.meal, MealSlot.lunch, 780, false),
      (ReminderKind.meal, MealSlot.dinner, 1170, false),
      (ReminderKind.workout, null, 1080, false),
      (ReminderKind.budget, null, 0, false),
    ]);
  });

  test('stored rows win over the defaults', () {
    final s = reminderSettings([
      const Reminder(
        id: 1,
        kind: ReminderKind.meal,
        slot: MealSlot.lunch,
        minuteOfDay: 750,
        enabled: true,
      ),
    ]);
    expect(s[1].minuteOfDay, 750);
    expect(s[1].enabled, isTrue);
    expect(s[0].enabled, isFalse);
  });

  group('plans', () {
    final split = SplitDraft(
      name: 'Upper/Lower',
      days: [
        DayDraft(name: 'Upper', weekday: 1),
        DayDraft(name: 'Lower', weekday: 2),
        DayDraft(name: 'Rest', weekday: 3, isRest: true),
        DayDraft(name: 'Spare'),
      ],
    );
    ReminderSetting on(ReminderKind k, [MealSlot? slot, int m = 600]) =>
        (kind: k, slot: slot, minuteOfDay: m, enabled: true);

    test('one a day per meal reminder that is on', () {
      final plans = reminderPlans([
        on(ReminderKind.meal, MealSlot.breakfast, 480),
        (
          kind: ReminderKind.meal,
          slot: MealSlot.dinner,
          minuteOfDay: 1170,
          enabled: false,
        ),
      ], split);
      expect(plans, [
        const ReminderPlan(
          id: reminderIdFirst,
          title: 'Log your breakfast',
          body: 'Add what you ate so today\'s totals stay right.',
          minuteOfDay: 480,
        ),
      ]);
    });

    test('workout: training weekdays only', () {
      final plans = reminderPlans([
        on(ReminderKind.workout, null, 1080),
      ], split);
      expect(plans.map((p) => (p.weekday, p.title, p.minuteOfDay)), [
        (1, 'Workout today: Upper', 1080),
        (2, 'Workout today: Lower', 1080),
      ]);
      expect(plans.map((p) => p.id).toSet().length, 2);
      expect(plans.every((p) => p.id <= reminderIdLast), isTrue);
      expect(reminderPlans([on(ReminderKind.workout)], null), isEmpty);
    });

    test('budget alerts are not scheduled', () {
      expect(reminderPlans([on(ReminderKind.budget)], split), isEmpty);
    });
  });

  test('budget alert levels', () {
    expect(budgetAlertLevel(100, null), isNull);
    expect(budgetAlertLevel(119, 150), isNull);
    expect(budgetAlertLevel(120, 150), 80);
    expect(budgetAlertLevel(150, 150), 100);
  });

  test('next occurrence', () {
    final now = DateTime(2026, 11, 23, 12, 0); // a Monday
    expect(nextOccurrence(now, 13 * 60), DateTime(2026, 11, 23, 13, 0));
    expect(nextOccurrence(now, 12 * 60), DateTime(2026, 11, 24, 12, 0));
    expect(nextOccurrence(now, 8 * 60), DateTime(2026, 11, 24, 8, 0));
    expect(
      nextOccurrence(now, 18 * 60, weekday: DateTime.thursday),
      DateTime(2026, 11, 26, 18, 0),
    );
    expect(
      nextOccurrence(now, 8 * 60, weekday: DateTime.monday),
      DateTime(2026, 11, 30, 8, 0),
    );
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
