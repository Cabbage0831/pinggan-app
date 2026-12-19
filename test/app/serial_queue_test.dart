import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/app/serial_queue.dart';

void main() {
  test('a task starts only after the one before it has finished', () async {
    final queue = SerialQueue();
    final log = <String>[];
    final firstDone = Completer<void>();

    // BUG-029: schedule() suspended on a platform call, then cancel().
    final first = queue.run(() async {
      log.add('schedule start');
      await firstDone.future;
      log.add('schedule set alarm');
    });
    final second = queue.run(() async => log.add('cancel'));

    await pumpEventQueue();
    expect(log, ['schedule start']);

    firstDone.complete();
    await Future.wait([first, second]);
    expect(log, ['schedule start', 'schedule set alarm', 'cancel']);
  });

  test(
    'a failing task reaches its caller and does not stop the queue',
    () async {
      final queue = SerialQueue();
      final failed = queue.run<void>(() async => throw StateError('no plugin'));
      final next = queue.run(() async => 42);

      await expectLater(failed, throwsStateError);
      expect(await next, 42);
    },
  );

  test('returns each task\'s own result', () async {
    final queue = SerialQueue();
    expect(await queue.run(() async => 'a'), 'a');
    expect(await queue.run(() async => 1), 1);
  });
}
