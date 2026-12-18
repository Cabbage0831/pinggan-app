import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/app/rest_alarm.dart';

class _Alarm implements RestAlarm {
  final scheduled = <DateTime>[];
  int cancels = 0;

  @override
  Future<bool> ensurePermission() async => true;

  @override
  Future<void> schedule(DateTime at, {required String body}) async =>
      scheduled.add(at);

  @override
  Future<void> cancel() async => cancels++;
}

void main() {
  final start = DateTime(2026, 12, 18, 9);
  late _Alarm alarm;
  late ProviderContainer box;

  setUp(() {
    alarm = _Alarm();
    box = ProviderContainer(
      overrides: [restAlarmProvider.overrideWithValue(alarm)],
    );
    addTearDown(box.dispose);
  });

  RestTimer timer() => box.read(restTimerProvider.notifier);

  test('−30 s ends the rest earlier and moves the one alarm', () {
    withClock(Clock.fixed(start), () {
      timer().start(const Duration(seconds: 90), next: 'Row, set 2');
      timer().cut(const Duration(seconds: 30));
      final rest = box.read(restTimerProvider)!;
      expect(rest.left(clock.now()), const Duration(seconds: 60));
      expect(rest.total, const Duration(seconds: 60));
      expect(alarm.scheduled.last, start.add(const Duration(seconds: 60)));
      expect(alarm.cancels, 0);
    });
  });

  test('−30 s with 30 s or less left ends the rest, alarm and all', () {
    withClock(Clock.fixed(start), () {
      timer().start(const Duration(seconds: 90), next: 'Row, set 2');
    });
    withClock(Clock.fixed(start.add(const Duration(seconds: 65))), () {
      timer().cut(const Duration(seconds: 30));
      expect(box.read(restTimerProvider), isNull);
      expect(alarm.cancels, 1);
    });
  });

  test('−30 s with no rest running does nothing', () {
    timer().cut(const Duration(seconds: 30));
    expect(box.read(restTimerProvider), isNull);
    expect(alarm.scheduled, isEmpty);
    expect(alarm.cancels, 0);
  });
}
