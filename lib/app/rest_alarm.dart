import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import 'serial_queue.dart';

/// Tells the user their rest is over, even with the screen off or the app
/// in the background (FR-WLOG-3).
abstract interface class RestAlarm {
  /// Asks for permission to notify (Android 13+). True if allowed.
  Future<bool> ensurePermission();

  /// Replaces any alarm set before.
  Future<void> schedule(DateTime at, {required String body});

  Future<void> cancel();
}

/// [RestAlarm] as a local notification scheduled for an exact time.
class NotificationRestAlarm implements RestAlarm {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<bool?>? _init;

  /// [schedule] and [cancel] each make several platform calls, and
  /// [RestTimer] doesn't wait for them. Run one at a time, in call order, so
  /// a cancel can't land before an earlier schedule's alarm is set.
  final _queue = SerialQueue();

  static const _id = 1001;
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'rest_timer',
      'Rest timer',
      channelDescription: 'Tells you when rest between sets is over.',
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.alarm,
      timeoutAfter: 120000, // gone after 2 minutes; it's stale by then
    ),
  );

  Future<bool?> _ready() => _init ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
  );

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> ensurePermission() async {
    await _ready();
    return await _android?.requestNotificationsPermission() ?? true;
  }

  @override
  Future<void> schedule(DateTime at, {required String body}) =>
      _queue.run(() async {
        await _ready();
        // Also clears a "Rest over" still showing from the last rest.
        await _plugin.cancel(id: _id);
        try {
          await _plugin.zonedSchedule(
            id: _id,
            title: 'Rest over',
            body: body,
            // UTC needs no time zone database; the moment is the same.
            scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
            notificationDetails: _details,
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          );
        } on Exception catch (e) {
          // No exact-alarm permission: the timer still shows in the app.
          debugPrint('Rest alarm not scheduled: $e');
        }
      });

  @override
  Future<void> cancel() => _queue.run(() async {
    await _ready();
    await _plugin.cancel(id: _id);
  });
}

final restAlarmProvider = Provider<RestAlarm>((ref) => NotificationRestAlarm());

/// A rest in progress: when it ends and how long it was set for.
class Rest {
  const Rest({required this.endsAt, required this.total, required this.next});
  final DateTime endsAt;
  final Duration total;

  /// What comes after it, e.g. "Bench press, set 3".
  final String next;

  Duration left(DateTime now) {
    final d = endsAt.difference(now);
    return d.isNegative ? Duration.zero : d;
  }
}

/// The rest timer (FR-WLOG-3). Lives above the session screen, so it keeps
/// running when the user steps away from it.
class RestTimer extends Notifier<Rest?> {
  @override
  Rest? build() => null;

  RestAlarm get _alarm => ref.read(restAlarmProvider);

  void start(Duration length, {required String next}) {
    final rest = Rest(
      endsAt: clock.now().add(length),
      total: length,
      next: next,
    );
    state = rest;
    _alarm.schedule(rest.endsAt, body: 'Next: $next');
  }

  void add(Duration more) {
    final r = state;
    if (r == null) return;
    final now = clock.now();
    final base = r.endsAt.isAfter(now) ? r.endsAt : now;
    state = Rest(endsAt: base.add(more), total: r.total + more, next: r.next);
    _alarm.schedule(state!.endsAt, body: 'Next: ${r.next}');
  }

  /// Takes [less] off the rest. With that much or less left, the rest is
  /// over: same as [skip], so the alarm can't ring for a finished rest.
  void cut(Duration less) {
    final r = state;
    if (r == null) return;
    if (r.left(clock.now()) <= less) return skip();
    state = Rest(
      endsAt: r.endsAt.subtract(less),
      total: r.total - less,
      next: r.next,
    );
    _alarm.schedule(state!.endsAt, body: 'Next: ${r.next}');
  }

  void skip() {
    if (state == null) return;
    state = null;
    _alarm.cancel();
  }
}

final restTimerProvider = NotifierProvider<RestTimer, Rest?>(RestTimer.new);
