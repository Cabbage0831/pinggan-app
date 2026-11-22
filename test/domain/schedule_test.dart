import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/domain/splits.dart';

/// Push/Pull/Legs on Mon/Wed/Fri with Sunday as a named rest day. Monday
/// 16 Nov 2026 starts the week.
SplitDraft ppl({bool roll = false, String? start = '2026-11-16'}) => SplitDraft(
  name: 'PPL',
  rollMissedDays: roll,
  startDate: start,
  days: [
    DayDraft(id: 'push', name: 'Push', weekday: 1),
    DayDraft(id: 'pull', name: 'Pull', weekday: 3),
    DayDraft(id: 'legs', name: 'Legs', weekday: 5),
    DayDraft(id: 'rest', name: 'Rest', weekday: 7, isRest: true),
  ],
);

DateTime d(int day) => DateTime(2026, 11, day);

/// The week as "Push✓ – Pull✗ – Pull – – Rest" for easy reading.
String show(List<DayPlan?> week) => [
  for (final p in week)
    p == null
        ? '–'
        : '${p.day.name}${p.done
              ? '✓'
              : p.missed
              ? '✗'
              : ''}',
].join(' ');

void main() {
  group('rolling missed days (FR-SPLIT-6)', () {
    test('the SRS example: miss Wednesday\'s Pull, Friday shows Pull', () {
      final week = weekSchedule(
        ppl(roll: true),
        today: d(20), // Friday
        finished: [(date: '2026-11-16', dayId: 'push')],
      );
      expect(show(week), 'Push✓ – Pull✗ – Pull – Rest');
    });

    test('…and Legs moves to the next training day, Monday', () {
      final week = weekSchedule(
        ppl(roll: true),
        today: d(23), // next Monday
        finished: [
          (date: '2026-11-16', dayId: 'push'),
          (date: '2026-11-20', dayId: 'pull'),
        ],
      );
      expect(show(week), 'Legs – Push – Pull – Rest');
    });

    test('a day trained off its slot counts ("Train anyway")', () {
      final week = weekSchedule(
        ppl(roll: true),
        today: d(20),
        finished: [
          (date: '2026-11-16', dayId: 'push'),
          (date: '2026-11-19', dayId: 'pull'), // Thursday
        ],
      );
      expect(show(week), 'Push✓ – Pull✗ – Legs – Rest');
    });

    test('ahead of time, the coming days assume they\'ll be done', () {
      final week = weekSchedule(ppl(roll: true), today: d(16), finished: []);
      expect(show(week), 'Push – Pull – Legs – Rest');
    });

    test('a slot done today is ticked, not missed', () {
      final week = weekSchedule(
        ppl(roll: true),
        today: d(18),
        finished: [
          (date: '2026-11-16', dayId: 'push'),
          (date: '2026-11-18', dayId: 'pull'),
        ],
      );
      expect(show(week), 'Push✓ – Pull✓ – Legs – Rest');
    });

    test('a missed week carries over: the queue waits', () {
      final week = weekSchedule(
        ppl(roll: true),
        today: d(23),
        finished: const [],
      );
      expect(show(week), 'Push – Pull – Legs – Rest');
    });

    test('the queue counts from the start date, not before it', () {
      final week = weekSchedule(
        ppl(roll: true, start: '2026-11-23'),
        today: d(23),
        finished: [(date: '2026-11-18', dayId: 'legs')],
      );
      expect(show(week), 'Push – Pull – Legs – Rest');
    });
  });

  group('without rolling', () {
    test('days stay on their weekday; a missed one is just missed', () {
      final week = weekSchedule(
        ppl(),
        today: d(20),
        finished: [(date: '2026-11-16', dayId: 'push')],
      );
      expect(show(week), 'Push✓ – Pull✗ – Legs – Rest');
    });

    test('unscheduled days don\'t show', () {
      final s = ppl()..days.add(DayDraft(id: 'arms', name: 'Arms'));
      final week = weekSchedule(s, today: d(16), finished: const []);
      expect(week.whereType<DayPlan>().map((p) => p.day.name), [
        'Push',
        'Pull',
        'Legs',
        'Rest',
      ]);
    });
  });

  group('blocks (FR-SPLIT-7)', () {
    SplitDraft block({int? deload = 6}) => ppl()
      ..weeks = 6
      ..deloadWeek = deload;

    test('weeks count from the start date', () {
      expect(blockWeek(block(), d(16)), 1);
      expect(blockWeek(block(), d(22)), 1);
      expect(blockWeek(block(), d(23)), 2);
      expect(blockWeek(block(), DateTime(2026, 12, 21)), 6);
      expect(blockWeek(block(), d(15)), isNull); // before it starts
      expect(blockWeek(ppl(), d(16)), isNull); // no blocks
    });

    test('labels, the deload week and the end of the block', () {
      expect(blockLabel(block(), d(23)), 'week 2 of 6');
      final deload = DateTime(2026, 12, 21);
      expect(isDeload(block(), deload), isTrue);
      expect(blockLabel(block(), deload), 'deload · week 6 of 6');
      expect(isDeload(block(deload: null), deload), isFalse);
      expect(blockLabel(block(), DateTime(2026, 12, 28)), 'block done');
    });

    test('a deload halves the sets, rounding up', () {
      expect(deloadSets(4), 2);
      expect(deloadSets(3), 2);
      expect(deloadSets(1), 1);
    });

    test('a block is 4–8 weeks with the deload inside it', () {
      expect((block()..weeks = 3).problem, 'A block is 4 to 8 weeks.');
      expect(
        (block()..deloadWeek = 7).problem,
        'The deload week has to be inside the block.',
      );
      expect(
        (ppl()..deloadWeek = 2).problem,
        'The deload week has to be inside the block.',
      );
    });

    test('Monday of a week', () {
      expect(mondayOf(DateTime(2026, 11, 21, 15)), d(16));
      expect(mondayOf(d(16)), d(16));
    });
  });
}
