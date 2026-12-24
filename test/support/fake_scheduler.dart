import 'package:pinggan_app/app/reminders.dart';
import 'package:pinggan_app/domain/reminders.dart';

/// Records what the app asked the scheduler to do.
class FakeScheduler implements ReminderScheduler {
  ReminderBookings applied = (plans: const [], keepShowing: const {});
  final shown = <String>[];
  var cancelledAll = false;

  /// Times permission to notify was asked for, and the answer.
  var asked = 0;
  var allowed = true;

  @override
  Future<bool> ensurePermission() async {
    asked++;
    return allowed;
  }

  @override
  Future<void> apply(ReminderBookings bookings) async => applied = bookings;

  @override
  Future<void> showNow(
    int id, {
    required String title,
    required String body,
  }) async => shown.add(title);

  @override
  Future<void> cancelAll() async => cancelledAll = true;
}
