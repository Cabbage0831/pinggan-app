import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/domain/getting_started.dart';

void main() {
  const all = GettingStartedStep.values;

  test('a new user has every step to do', () {
    final g = GettingStarted.of(done: {}, trains: true, canSnap: true);
    expect(g.steps, all);
    expect(g.done, isEmpty);
  });

  test('steps that don\'t apply are left out, and not waited for', () {
    final g = GettingStarted.of(
      done: {GettingStartedStep.logFood},
      trains: false,
      canSnap: false,
    );
    expect(g.steps, [
      GettingStartedStep.logFood,
      GettingStartedStep.weighInAgain,
    ]);
    expect(
      GettingStarted.of(
        done: {GettingStartedStep.logFood, GettingStartedStep.weighInAgain},
        trains: false,
        canSnap: false,
      ).finished,
      isTrue,
    );
  });

  test('a step done but left out isn\'t counted', () {
    final g = GettingStarted.of(
      done: {GettingStartedStep.finishWorkout},
      trains: false,
      canSnap: true,
    );
    expect(g.done, isEmpty);
  });

  test('finished once every step is done', () {
    GettingStarted withDone(Iterable<GettingStartedStep> done) =>
        GettingStarted.of(done: done.toSet(), trains: true, canSnap: true);
    expect(withDone(all.skip(1)).finished, isFalse);
    expect(withDone(all).finished, isTrue);
  });
}
