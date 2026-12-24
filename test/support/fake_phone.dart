import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

/// A stand-in for Android's side of flutter_local_notifications: what's
/// booked and what's on screen, following the plugin's Java code (cancel
/// clears both, booking an ID again replaces it, a daily one stays booked
/// after it comes).
class FakePhone {
  FakePhone() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    _messenger.setMockMethodCallHandler(_channel, _answer);
  }

  static const _channel = MethodChannel(
    'dexterous.com/flutter/local_notifications',
  );
  static TestDefaultBinaryMessenger get _messenger =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  /// What was asked for each booked ID.
  final booked = <int, Map<Object?, Object?>>{};
  final showing = <int>{};
  final deletedChannels = <String>{};

  /// Every call made, in order.
  final calls = <String>[];

  var allowed = true;
  var exactAllowed = true;

  /// The payload of the notification that opened the app.
  String? openedWith;

  /// Stops standing in. Call before the test body ends.
  void remove() {
    _messenger.setMockMethodCallHandler(_channel, null);
    debugDefaultTargetPlatformOverride = null;
  }

  /// Time comes for [id]: it shows, and stays booked only if it's daily.
  void deliver(int id) {
    final plan = booked[id]!;
    showing.add(id);
    if (plan['matchDateTimeComponents'] == null) booked.remove(id);
  }

  String? modeOf(int id) =>
      (booked[id]!['platformSpecifics']! as Map)['scheduleMode'] as String?;

  /// How [id] was booked to alert: its channel, importance and so on.
  Map<Object?, Object?> alertOf(int id) =>
      booked[id]!['platformSpecifics']! as Map<Object?, Object?>;

  /// The user taps a notification while the app is running.
  Future<void> tap(String? payload) => _messenger.handlePlatformMessage(
    _channel.name,
    _channel.codec.encodeMethodCall(
      MethodCall('didReceiveNotificationResponse', _response(payload)),
    ),
    (_) {},
  );

  static Map<String, Object?> _response(String? payload) => {
    'notificationId': 1,
    'actionId': null,
    'input': null,
    'payload': payload,
    'notificationResponseType': 0,
  };

  Future<Object?> _answer(MethodCall call) async {
    calls.add(call.method);
    switch (call.method) {
      case 'initialize':
        return true;
      case 'requestNotificationsPermission' || 'areNotificationsEnabled':
        return allowed;
      case 'getNotificationAppLaunchDetails':
        return {
          'notificationLaunchedApp': openedWith != null,
          if (openedWith != null) 'notificationResponse': _response(openedWith),
        };
      case 'pendingNotificationRequests':
        return [
          for (final id in booked.keys)
            {'id': id, 'title': '', 'body': '', 'payload': ''},
        ];
      case 'getActiveNotifications':
        return [
          for (final id in showing) {'id': id},
        ];
      case 'cancel':
        final id = (call.arguments as Map)['id'] as int;
        booked.remove(id);
        showing.remove(id);
      case 'deleteNotificationChannel':
        deletedChannels.add(call.arguments as String);
      case 'cancelAll':
        booked.clear();
        showing.clear();
      case 'zonedSchedule':
        final a = call.arguments as Map<Object?, Object?>;
        final mode = (a['platformSpecifics']! as Map)['scheduleMode'] as String;
        if (!exactAllowed && mode.startsWith('exact')) {
          throw PlatformException(code: 'exact_alarms_not_permitted');
        }
        booked[a['id']! as int] = a;
    }
    return null;
  }
}
