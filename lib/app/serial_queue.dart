import 'dart:async';

/// Runs async tasks one at a time, in the order [run] was called: each
/// starts only after the one before it has finished, failed or not.
///
/// For fire-and-forget calls whose effects must land in call order, such as
/// platform calls made from a synchronous notifier (BUG-029).
class SerialQueue {
  Future<void> _tail = Future.value();

  /// Queues [task] and completes with its result or error.
  Future<T> run<T>(Future<T> Function() task) {
    final result = _tail.then((_) => task());
    // The next task waits for this one either way; its error still reaches
    // whoever awaits [result].
    _tail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}
