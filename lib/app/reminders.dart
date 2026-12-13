import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/database.dart';
import '../data/queries.dart';
import '../data/settings_queries.dart';
import '../domain/pricing.dart';
import '../domain/reminders.dart';
import '../domain/splits.dart' show mondayOf;
import 'providers.dart';

/// Puts reminders on the phone as local notifications (FR-NOTIF-1–4).
abstract interface class ReminderScheduler {
  /// Asks for permission to notify (Android 13+). True if allowed.
  Future<bool> ensurePermission();

  /// Replaces every repeating reminder with [plans].
  Future<void> apply(List<ReminderPlan> plans);

  /// Shows a notification now.
  Future<void> showNow(int id, {required String title, required String body});

  /// Removes every reminder and notification (for Delete all data).
  Future<void> cancelAll();
}

class NotificationReminderScheduler implements ReminderScheduler {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<bool?>? _init;

  static const _reminders = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Reminders',
      channelDescription: 'Meal and workout reminders you turned on.',
    ),
  );

  static const _budget = NotificationDetails(
    android: AndroidNotificationDetails(
      'budget',
      'Budget alerts',
      channelDescription: 'When food spend reaches 80% and 100% of the week.',
    ),
  );

  Future<bool?> _ready() => _init ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
  );

  @override
  Future<bool> ensurePermission() async {
    await _ready();
    return await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission() ??
        true;
  }

  @override
  Future<void> apply(List<ReminderPlan> plans) async {
    await _ready();
    for (final p in await _plugin.pendingNotificationRequests()) {
      if (p.id >= reminderIdFirst && p.id <= reminderIdLast) {
        await _plugin.cancel(id: p.id);
      }
    }
    final now = clock.now();
    for (final p in plans) {
      final at = nextOccurrence(now, p.minuteOfDay, weekday: p.weekday);
      try {
        await _plugin.zonedSchedule(
          id: p.id,
          title: p.title,
          body: p.body,
          // Scheduled in UTC, which needs no time zone database. Malaysia
          // has no daylight saving, so the local time stays the same.
          scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
          notificationDetails: _reminders,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: p.weekday == null
              ? DateTimeComponents.time
              : DateTimeComponents.dayOfWeekAndTime,
        );
      } on Exception catch (e) {
        debugPrint('Reminder ${p.id} not scheduled: $e');
      }
    }
  }

  @override
  Future<void> showNow(
    int id, {
    required String title,
    required String body,
  }) async {
    await _ready();
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _budget,
    );
  }

  @override
  Future<void> cancelAll() async {
    await _ready();
    await _plugin.cancelAll();
  }
}

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => NotificationReminderScheduler(),
);

/// Every reminder as Settings shows it.
final remindersProvider = StreamProvider<List<ReminderSetting>>(
  (ref) => ref.watch(databaseProvider).watchReminders().map(reminderSettings),
);

/// Keeps the phone's reminders in step with Settings and the split's
/// training days. Watched by the home shell.
final reminderSyncProvider = FutureProvider<void>((ref) async {
  final settings = await ref.watch(remindersProvider.future);
  final split = await ref.watch(activeSplitProvider.future);
  await ref
      .read(reminderSchedulerProvider)
      .apply(reminderPlans(settings, split));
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
