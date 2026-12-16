import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/enums.dart';
import 'package:pinggan_app/domain/training.dart';

LoggedSet set(int n, double kg, int reps, {double? rpe}) =>
    (setNo: n, reps: reps, loadKg: kg, rpe: rpe);

void main() {
  group('Epley 1RM (FR-WLOG-4)', () {
    test('load × (1 + reps / 30)', () {
      expect(epley1Rm(80, 8), closeTo(101.333, 0.001));
      expect(epley1Rm(100, 5), closeTo(116.667, 0.001));
    });

    test('a single is the load itself', () => expect(epley1Rm(120, 1), 120));

    test('no load or no reps: no estimate', () {
      expect(epley1Rm(0, 10), isNull); // bodyweight, nothing added
      expect(epley1Rm(80, 0), isNull);
    });

    test('best of a session', () {
      expect(
        best1Rm([set(1, 80, 8), set(2, 85, 5), set(3, 0, 12)]),
        closeTo(101.333, 0.001),
      );
      expect(best1Rm([set(1, 0, 12)]), isNull);
    });

    test('a PR beats the best before; the first time is not a PR', () {
      expect(isPr(set(1, 82.5, 8), 101.3), isTrue); // 104.5
      expect(isPr(set(1, 80, 8), 101.3333333333), isFalse); // equal
      expect(isPr(set(1, 80, 8), null), isFalse);
    });
  });

  group('load increase (FR-WLOG-5)', () {
    final full = [set(1, 80, 8), set(2, 80, 8), set(3, 80, 8), set(4, 80, 8)];

    test('top of the range on every set: up one step', () {
      final up = suggestIncrease(
        previous: full,
        targetSets: 4,
        repMax: 8,
        equipment: Equipment.barbell,
      );
      expect(up?.loadKg, 82.5);
      expect(
        up?.reason,
        'Up 2.5 kg: you hit 8 reps on every set last session.',
      );
    });

    test('one set short of the top: stay', () {
      expect(
        suggestIncrease(
          previous: [...full.take(3), set(4, 80, 7)],
          targetSets: 4,
          repMax: 8,
          equipment: Equipment.barbell,
        ),
        isNull,
      );
    });

    test('fewer sets than planned: stay', () {
      expect(
        suggestIncrease(
          previous: full.take(3).toList(),
          targetSets: 4,
          repMax: 8,
          equipment: Equipment.barbell,
        ),
        isNull,
      );
    });

    test('mixed loads go up from the lightest', () {
      expect(
        suggestIncrease(
          previous: [set(1, 24, 12), set(2, 22, 12), set(3, 22, 12)],
          targetSets: 3,
          repMax: 12,
          equipment: Equipment.dumbbell,
        )?.loadKg,
        24,
      );
    });

    test('bodyweight and bands: no load to add', () {
      expect(
        suggestIncrease(
          previous: [set(1, 0, 10), set(2, 0, 10), set(3, 0, 10)],
          targetSets: 3,
          repMax: 10,
          equipment: Equipment.bodyweight,
        ),
        isNull,
      );
      expect(loadStep(Equipment.band), isNull);
      expect(loadStep(Equipment.dumbbell), 2);
      expect(loadStep(Equipment.cable), 2.5);
    });

    test('nothing before: nothing to suggest', () {
      expect(
        suggestIncrease(
          previous: const [],
          targetSets: 3,
          repMax: 10,
          equipment: Equipment.barbell,
        ),
        isNull,
      );
    });
  });

  group('what to fill in', () {
    final previous = [set(1, 80, 8), set(2, 80, 7), set(3, 77.5, 6)];

    test('the increase wins', () {
      expect(
        suggestedLoad(
          setNo: 2,
          previous: previous,
          increase: (loadKg: 82.5, reason: ''),
          targetKg: 60,
        ),
        82.5,
      );
    });

    test('else the same set last time, else the last set, else the target', () {
      expect(suggestedLoad(setNo: 3, previous: previous, targetKg: 60), 77.5);
      expect(suggestedLoad(setNo: 5, previous: previous, targetKg: 60), 77.5);
      expect(suggestedLoad(setNo: 1, previous: const [], targetKg: 60), 60);
      expect(suggestedLoad(setNo: 1, previous: const []), isNull);
    });

    test('reps: last time on that set, else the top of the range', () {
      expect(suggestedReps(setNo: 2, previous: previous, repMax: 8), 7);
      expect(suggestedReps(setNo: 4, previous: previous, repMax: 8), 8);
    });
  });

  test('volume is Σ load × reps', () {
    expect(volumeKg([set(1, 80, 8), set(2, 60, 10)]), 1240);
  });

  test('labels', () {
    expect(kgLabel(80), '80');
    expect(kgLabel(82.5), '82.5');
    expect(kgLabel(1.25), '1.25');
    expect(clockLabel(const Duration(seconds: 84)), '1:24');
    expect(clockLabel(const Duration(minutes: 32, seconds: 10)), '32:10');
    expect(
      clockLabel(const Duration(hours: 1, minutes: 2, seconds: 3)),
      '1:02:03',
    );
  });

  group('which loads can be logged', () {
    test('loaded exercises need more than 0 kg', () {
      for (final e in [
        Equipment.barbell,
        Equipment.dumbbell,
        Equipment.cable,
        Equipment.machine,
        Equipment.kettlebell,
        Equipment.other,
      ]) {
        expect(loadAllowed(0, e), isFalse, reason: '$e');
        expect(loadAllowed(2.5, e), isTrue, reason: '$e');
      }
    });

    test('bodyweight and band work can log 0 kg, nothing added', () {
      expect(loadAllowed(0, Equipment.bodyweight), isTrue);
      expect(loadAllowed(0, Equipment.band), isTrue);
      expect(loadAllowed(10, Equipment.bodyweight), isTrue);
    });

    test('never below 0', () {
      expect(loadAllowed(-5, Equipment.bodyweight), isFalse);
      expect(loadAllowed(-5, null), isFalse);
    });
  });
}
