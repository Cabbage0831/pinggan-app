import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/adaptive_queries.dart';
import '../data/database.dart';
import '../data/queries.dart';
import '../data/settings_queries.dart';
import '../domain/adaptive.dart';
import '../domain/pricing.dart';
import '../domain/reminders.dart';
import '../domain/splits.dart' show mondayOf;
import 'notifications.dart';
import 'providers.dart';
import 'serial_queue.dart';

/// Puts reminders on the phone as local notifications (FR-NOTIF-1–4).
abstract interface class ReminderScheduler {
  /// Asks for permission to notify (Android 13+). True if allowed.
  Future<bool> ensurePermission();

  /// Makes the phone's bookings match [bookings], and clears reminders on
  /// screen that no longer apply.
  Future<void> apply(ReminderBookings bookings);

  /// Shows a notification now.
  Future<void> showNow(int id, {required String title, required String body});

  /// Removes every reminder and notification (for Delete all data).
  Future<void> cancelAll();
}

class NotificationReminderScheduler implements ReminderScheduler {
  NotificationReminderScheduler(this._notifications);
  final Notifications _notifications;

  /// [apply] is dozens of platform calls. One at a time, so two close
  /// together can't undo each other's bookings.
  final _queue = SerialQueue();

  static const _reminders = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Reminders',
      channelDescription: 'Meal, weigh-in and workout reminders you turned on.',
    ),
  );

  static const _budget = NotificationDetails(
    android: AndroidNotificationDetails(
      'budget',
      'Budget alerts',
      channelDescription: 'When food spend reaches 80% and 100% of the week.',
    ),
  );

  @override
  Future<bool> ensurePermission() => _notifications.ensurePermission();

  @override
  Future<void> apply(ReminderBookings bookings) => _queue.run(() async {
    final plugin = await _notifications.ready();
    final wanted = {for (final p in bookings.plans) p.id};
    for (final p in await plugin.pendingNotificationRequests()) {
      if (p.id >= reminderIdFirst &&
          p.id <= reminderIdLast &&
          !wanted.contains(p.id)) {
        await plugin.cancel(id: p.id);
      }
    }
    // Before booking: cancel also drops the ID's booking, and a reminder
    // from two weeks ago shares its ID with a new one.
    for (final n in await plugin.getActiveNotifications()) {
      if (n.id case final id?
          when isDatedReminder(id) && !bookings.keepShowing.contains(id)) {
        await plugin.cancel(id: id);
      }
    }
    // Booking an ID again replaces it. Cancelling it first would also clear
    // a meal reminder on screen, which stays booked for tomorrow.
    for (final p in bookings.plans) {
      await _book(plugin, p);
    }
  });

  Future<void> _book(
    FlutterLocalNotificationsPlugin plugin,
    ReminderPlan p,
  ) async {
    Future<void> book(AndroidScheduleMode mode) => plugin.zonedSchedule(
      id: p.id,
      title: p.title,
      body: p.body,
      // Scheduled in UTC, which needs no time zone database. Malaysia
      // has no daylight saving, so the local time stays the same.
      scheduledDate: tz.TZDateTime.from(p.at.toUtc(), tz.UTC),
      notificationDetails: _reminders,
      androidScheduleMode: mode,
      matchDateTimeComponents: p.daily ? DateTimeComponents.time : null,
      payload: p.tap?.name,
    );

    try {
      if (p.daily) return await book(AndroidScheduleMode.inexactAllowWhileIdle);
      try {
        // Android may deliver an inexact one up to an hour late, when the
        // workout is starting.
        await book(AndroidScheduleMode.exactAllowWhileIdle);
      } on PlatformException catch (e) {
        if (e.code != 'exact_alarms_not_permitted') rethrow;
        await book(AndroidScheduleMode.inexactAllowWhileIdle);
      }
    } on Exception catch (e) {
      debugPrint('Reminder ${p.id} not scheduled: $e');
    }
  }

  @override
  Future<void> showNow(
    int id, {
    required String title,
    required String body,
  }) async => (await _notifications.ready()).show(
    id: id,
    title: title,
    body: body,
    notificationDetails: _budget,
  );

  @override
  Future<void> cancelAll() =>
      _queue.run(() async => (await _notifications.ready()).cancelAll());
}

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => NotificationReminderScheduler(ref.watch(notificationsProvider)),
);

/// Every reminder as Settings shows it.
final remindersProvider = StreamProvider<List<ReminderSetting>>(
  (ref) => ref.watch(databaseProvider).watchReminders().map(reminderSettings),
);

/// Whether weigh-in and workout reminders are held back: adaptive targets
/// are paused for a break. With adaptive targets off, a pause left from
/// before doesn't count, since Settings no longer shows it.
final remindersQuietProvider = FutureProvider<bool>((ref) async {
  final mode = await ref.watch(adaptiveModeProvider.future);
  final pauses = await ref.watch(pausesProvider.future);
  return mode != AdaptiveMode.off && currentPause(pauses) != null;
});

/// Keeps the phone's reminders in step with Settings, the split and what's
/// logged. Watched by the home shell, which also runs it again when the app
/// is opened on a new day. Never watches meals: logging food changes no
/// reminder.
final reminderSyncProvider = FutureProvider<void>((ref) async {
  final settings = await ref.watch(remindersProvider.future);
  final split = await ref.watch(activeSplitProvider.future);
  final sessions = await ref.watch(allSessionsProvider.future);
  final weights = await ref.watch(allWeightsProvider.future);
  final quiet = await ref.watch(remindersQuietProvider.future);
  await ref
      .read(reminderSchedulerProvider)
      .apply(
        reminderBookings(
          settings: settings,
          split: split,
          sessions: sessions,
          weighIns: {for (final w in weights) w.date},
          quiet: quiet,
          now: clock.now(),
        ),
      );
});

/// Sends the budget alert when this week's spend reaches 80% or 100%
/// (FR-NOTIF-3), once per level per week. Watched by the home shell.
final budgetAlertProvider = FutureProvider<void>((ref) async {
  final settings = await ref.watch(remindersProvider.future);
  final on = settings.any((s) => s.kind == ReminderKind.budget && s.enabled);
  if (!on) return;
  final budget = ref.watch(profileProvider).value?.weeklyBudgetRm;
  final monday = mondayOf(clock.now());
  final week = (
    isoDay(monday),
    isoDay(DateTime(monday.year, monday.month, monday.day + 6)),
  );
  final entries = await ref.watch(entriesBetweenProvider(week).future);
  final payments = await ref.watch(paymentsBetweenProvider(week).future);
  final spent = spendOf(entries, payments).rm;
  final level = budgetAlertLevel(spent, budget);
  if (level == null || budget == null) return;

  final db = ref.read(databaseProvider);
  final sent = await db.readMeta(budgetAlertKey);
  final sentLevel = sent != null && sent.startsWith('${week.$1}:')
      ? int.tryParse(sent.split(':').last) ?? 0
      : 0;
  if (level <= sentLevel) return;
  await db.writeMeta(budgetAlertKey, '${week.$1}:$level');
  await ref
      .read(reminderSchedulerProvider)
      .showNow(
        budgetAlertId,
        title: level == 100
            ? 'Food budget used up'
            : '80% of this week\'s food budget',
        body:
            'You\'ve spent RM ${spent.toStringAsFixed(2)} of '
            'RM ${budget.toStringAsFixed(2)} this week.',
      );
});
