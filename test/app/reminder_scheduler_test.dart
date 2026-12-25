import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/app/notifications.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/app/reminders.dart';
import 'package:pinggan_app/app/rest_alarm.dart';
import 'package:pinggan_app/data/adaptive_queries.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/data/progress_queries.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/settings_queries.dart';
import 'package:pinggan_app/domain/nutrition.dart';
import 'package:pinggan_app/domain/reminders.dart';

import '../support/fake_phone.dart';
import '../support/seed_profile.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late FakePhone phone;
  setUp(() => phone = FakePhone());
  tearDown(() => phone.remove());

  final at = DateTime.now().add(const Duration(days: 1));
  ReminderPlan plan(int id, {bool daily = false, ReminderTap? tap}) =>
      ReminderPlan(
        id: id,
        title: 't',
        body: 'b',
        at: at,
        daily: daily,
        tap: tap,
      );

  group('scheduler', () {
    late NotificationReminderScheduler scheduler;
    setUp(
      () => scheduler = NotificationReminderScheduler(
        Notifications(onTap: (_) {}),
      ),
    );

    test('a meal reminder on screen survives a sync, and is booked', () async {
      final lunch = plan(2001, daily: true);
      await scheduler.apply((plans: [lunch], keepShowing: {}));
      phone.deliver(2001);
      expect(phone.booked.keys, [2001]);

      phone.calls.clear();
      await scheduler.apply((plans: [lunch], keepShowing: {}));
      expect(phone.showing, {2001});
      // Booked again: a force stop drops alarms the plugin still lists.
      expect(phone.calls, contains('zonedSchedule'));

      await scheduler.apply((plans: [], keepShowing: {}));
      expect(phone.booked, isEmpty);
    });

    test('reminders pop up and buzz, on a channel of their own', () async {
      await scheduler.apply((
        plans: [plan(2001, daily: true), plan(2141)],
        keepShowing: {},
      ));
      for (final id in [2001, 2141]) {
        final alert = phone.alertOf(id);
        expect(alert['importance'], Importance.high.value);
        expect(alert['enableVibration'], isTrue);
        expect(alert['vibrationPattern'], [0, 275, 200, 275]);
        // Android keeps the importance and vibration a channel was made
        // with, so an old one can't be reused.
        expect(alert['channelId'], isNot(isIn(phone.deletedChannels)));
      }
      expect(phone.deletedChannels, {'reminders', 'reminders_popup'});
      expect(phone.calls.last, 'deleteNotificationChannel');
    });

    test('today\'s reminder stays until it no longer applies', () async {
      await scheduler.apply((plans: [plan(2141)], keepShowing: {2141}));
      phone.deliver(2141);
      await scheduler.apply((plans: [plan(2142)], keepShowing: {2141}));
      expect(phone.showing, {2141});
      await scheduler.apply((plans: [plan(2142)], keepShowing: {}));
      expect(phone.showing, isEmpty);
      expect(phone.booked.keys, [2142]);
    });

    test('clears stale dates and the paused notice, books their IDs', () async {
      phone.showing.addAll([2140, 2153, 2160, budgetAlertId, 1001]);
      await scheduler.apply((
        plans: [plan(2153), plan(2160)],
        keepShowing: {2140},
      ));
      expect(phone.showing, {2140, budgetAlertId, 1001});
      expect(phone.booked.keys, [2153, 2160]);
    });

    test('the old weekly workout reminders go', () async {
      phone.booked[2103] = {'matchDateTimeComponents': 1};
      await scheduler.apply((plans: [plan(2110)], keepShowing: {}));
      expect(phone.booked.keys, [2110]);
    });

    test('dated ones are exact, or inexact if the phone refuses', () async {
      final plans = [plan(2000, daily: true), plan(2141)];
      await scheduler.apply((plans: plans, keepShowing: {}));
      expect(phone.modeOf(2000), 'inexactAllowWhileIdle');
      expect(phone.modeOf(2141), 'exactAllowWhileIdle');

      phone.exactAllowed = false;
      await scheduler.apply((plans: plans, keepShowing: {}));
      expect(phone.modeOf(2141), 'inexactAllowWhileIdle');
    });

    test('two syncs at once: the last one wins', () async {
      await Future.wait([
        scheduler.apply((plans: [plan(2141), plan(2142)], keepShowing: {})),
        scheduler.apply((plans: [plan(2142)], keepShowing: {})),
      ]);
      expect(phone.booked.keys, [2142]);
    });
  });

  group('taps', () {
    late ProviderContainer box;
    setUp(() {
      box = ProviderContainer();
      addTearDown(box.dispose);
    });

    ReminderTap? waiting() => box.read(notificationTapProvider);

    test('still arrive after a rest timer ran', () async {
      await box.read(reminderSchedulerProvider).apply((
        plans: [],
        keepShowing: {},
      ));
      await box.read(restAlarmProvider).schedule(at, body: 'Next: Row');
      expect(phone.calls.where((c) => c == 'initialize'), hasLength(1));

      await phone.tap('workout');
      expect(waiting(), ReminderTap.workout);
      expect(
        box.read(notificationTapProvider.notifier).take(),
        ReminderTap.workout,
      );
      expect(waiting(), isNull);
    });

    test('on other notifications only open the app', () async {
      await box.read(notificationsProvider).ready();
      await phone.tap(null);
      await phone.tap('');
      expect(waiting(), isNull);
    });

    test('the one that opened the app counts once', () async {
      phone.openedWith = 'weighIn';
      box.listen(launchTapProvider, (_, _) {});
      await box.read(launchTapProvider.future);
      expect(
        box.read(notificationTapProvider.notifier).take(),
        ReminderTap.weighIn,
      );
      await box.read(launchTapProvider.future);
      expect(waiting(), isNull);
    });
  });

  group('sync', () {
    late AppDatabase db;
    late ProviderContainer box;
    var runs = 0;
    final today = isoDay(DateTime.now());

    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 200));
    int weighInsBooked() =>
        phone.booked.keys.where((id) => id >= 2140 && id < 2154).length;

    setUp(() async {
      db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      await seedProfile(db, day: '2026-12-01');
      await db.saveReminder(
        ReminderKind.weighIn,
        null,
        minuteOfDay: 23 * 60 + 59,
        enabled: true,
      );
      box = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      runs = 0;
      box.listen(reminderSyncProvider, (_, next) {
        if (next is AsyncData && !next.isLoading) runs++;
      });
      await settle();
    });
    tearDown(() async {
      box.dispose();
      await db.close();
    });

    test('weighing in books today out; food changes nothing', () async {
      expect(weighInsBooked(), 14);
      final before = runs;
      final rice = await db.addLabelFood(
        name: 'Rice',
        values: const Per100g(kcal: 130, proteinG: 3, carbG: 28, fatG: 0),
      );
      await db.logFood(
        food: rice,
        day: today,
        slot: MealSlot.lunch,
        grams: 100,
      );
      await settle();
      expect(runs, before);

      await db.saveWeight(date: today, kg: 60);
      await settle();
      expect(weighInsBooked(), 13);
    });

    test('texts follow the logs, read newest first', () async {
      String nextWeighIn() {
        final all = [
          for (final MapEntry(:key, :value) in phone.booked.entries)
            if (key >= weighInReminderIds && key < pausedNoticeId) value,
        ];
        // Tomorrow's: today's may have come already.
        final id = reminderIdOn(
          weighInReminderIds,
          DateTime.now().add(const Duration(days: 1)),
        );
        return all.firstWhere((p) => p['id'] == id)['body']! as String;
      }

      await db.saveAdaptiveMode(AdaptiveMode.off);
      // Every third day up to 3 days ago: a trend, and no streak.
      final now = DateTime.now();
      await db.delete(db.bodyMetrics).go();
      for (var ago = 24; ago >= 3; ago -= 3) {
        await db.saveWeight(
          date: isoDay(DateTime(now.year, now.month, now.day - ago)),
          kg: 80 + ago * 0.7 / 7,
        );
      }
      await settle();
      expect(
        nextWeighIn(),
        'Down about 0.7 kg a week. Your goal is to hold steady.',
      );
      await db.saveWeight(date: today, kg: 80);
      await settle();
      expect(nextWeighIn(), 'Day 2 of weighing in. Keep it going.');
    });

    test('a break is quiet, unless adaptive targets are off', () async {
      await db.pauseAdaptive(today, PauseReason.sick);
      await settle();
      expect(phone.booked, isEmpty);
      // Settings hides the pause then, so it can't keep reminders quiet.
      await db.saveAdaptiveMode(AdaptiveMode.off);
      await settle();
      expect(weighInsBooked(), 14);
    });
  });

  test('blocked notifications are noticed', () async {
    phone.allowed = false;
    final box = ProviderContainer();
    addTearDown(box.dispose);
    box.listen(notificationsEnabledProvider, (_, _) {});
    expect(await box.read(notificationsEnabledProvider.future), isFalse);
    phone.allowed = true;
    box.invalidate(notificationsEnabledProvider);
    expect(await box.read(notificationsEnabledProvider.future), isTrue);
  });
}
