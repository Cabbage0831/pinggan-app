import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/reminders.dart';

/// The notification plugin, set up once for the whole app.
///
/// [FlutterLocalNotificationsPlugin] is a singleton whose `initialize`
/// replaces the tap callback each time it's called, so reminders and the
/// rest timer share this instead of each setting it up.
class Notifications {
  Notifications({required this.onTap});

  /// Called when a reminder is tapped while the app is running.
  final void Function(ReminderTap tap) onTap;

  final _plugin = FlutterLocalNotificationsPlugin();
  Future<bool?>? _init;

  /// The plugin, once it's ready to use.
  Future<FlutterLocalNotificationsPlugin> ready() async {
    await (_init ??= _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (r) {
        if (_tapOf(r) case final tap?) onTap(tap);
      },
    ));
    return _plugin;
  }

  Future<AndroidFlutterLocalNotificationsPlugin?> _android() async =>
      (await ready())
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

  /// Asks for permission to notify (Android 13+). True if allowed.
  Future<bool> ensurePermission() async =>
      await (await _android())?.requestNotificationsPermission() ?? true;

  /// Whether the phone lets Pinggan notify.
  Future<bool> enabled() async =>
      await (await _android())?.areNotificationsEnabled() ?? true;

  /// The reminder whose tap opened the app, if one did.
  Future<ReminderTap?> launchTap() async {
    final d = await (await ready()).getNotificationAppLaunchDetails();
    final r = d?.notificationResponse;
    return d == null || !d.didNotificationLaunchApp || r == null
        ? null
        : _tapOf(r);
  }

  /// Null for notifications that just open the app.
  static ReminderTap? _tapOf(NotificationResponse r) =>
      ReminderTap.values.asNameMap()[r.payload];
}

final notificationsProvider = Provider<Notifications>(
  (ref) => Notifications(
    onTap: (tap) => ref.read(notificationTapProvider.notifier).add(tap),
  ),
);

/// A tapped reminder that hasn't been opened yet. The home shell opens it.
class NotificationTap extends Notifier<ReminderTap?> {
  @override
  ReminderTap? build() => null;

  void add(ReminderTap tap) => state = tap;

  /// The waiting tap, which is then gone.
  ReminderTap? take() {
    final tap = state;
    if (tap != null) state = null;
    return tap;
  }
}

final notificationTapProvider = NotifierProvider<NotificationTap, ReminderTap?>(
  NotificationTap.new,
);

/// Passes on the tap that opened the app, once per launch: the phone would
/// report it again each time it's asked.
final launchTapProvider = FutureProvider<void>((ref) async {
  final tap = await ref.watch(notificationsProvider).launchTap();
  if (tap != null) ref.read(notificationTapProvider.notifier).add(tap);
}, retry: (_, _) => null);

/// Whether the phone lets Pinggan notify. Asked again when the app comes
/// back to the front, since it's changed in the phone's settings.
final notificationsEnabledProvider = FutureProvider<bool>(
  (ref) => ref.watch(notificationsProvider).enabled(),
  retry: (_, _) => null,
);
