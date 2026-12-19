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

  group('the next training day, for a rest day', () {
    test('later this week: the day planned for it', () {
      final next = nextTrainingDay(ppl(), today: d(17), finished: []);
      expect((next!.day.name, next.date), ('Pull', d(18)));
    });

    test('on Sunday, rolling: next week carries the queue on', () {
      // Push and Pull done, Legs missed on Friday: it rolls to Monday,
      // which this week's plan (Push) would have got wrong.
      final next = nextTrainingDay(
        ppl(roll: true),
        today: d(22),
        finished: [
          (date: '2026-11-16', dayId: 'push'),
          (date: '2026-11-18', dayId: 'pull'),
        ],
      );
      expect((next!.day.name, next.date), ('Legs', d(23)));
    });

    test(
      'on Sunday, rolling with no start date: the queue still carries on',
      () {
        final next = nextTrainingDay(
          ppl(roll: true, start: null),
          today: d(22),
          finished: [
            (date: '2026-11-16', dayId: 'push'),
            (date: '2026-11-18', dayId: 'pull'),
          ],
        );
        expect((next!.day.name, next.date), ('Legs', d(23)));
      },
    );

    test('on Sunday, not rolling: next Monday\'s own day', () {
      final next = nextTrainingDay(ppl(), today: d(22), finished: []);
      expect((next!.day.name, next.date), ('Push', d(23)));
    });

    test('no training days on the calendar: none', () {
      final split = SplitDraft(
        name: 'None',
        days: [DayDraft(name: 'Push')],
      );
      expect(nextTrainingDay(split, today: d(17), finished: []), isNull);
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

  group('new weekdays restart the rolling calendar', () {
    /// Law's Bro Split after the edit: Legs Mon, Chest Wed, Back Thu,
    /// Shoulder Arms Fri, in week 4 of a block that began 23 Nov.
    SplitDraft bro({String? queueStart}) => SplitDraft(
      name: 'Bro Split',
      weeks: 4,
      deloadWeek: 4,
      startDate: '2026-11-23',
      rollMissedDays: true,
      queueStart: queueStart,
      days: [
        DayDraft(id: 'chest', name: 'Chest', weekday: 3),
        DayDraft(id: 'back', name: 'Back', weekday: 4),
        DayDraft(id: 'arms', name: 'Arms', weekday: 5),
        DayDraft(id: 'legs', name: 'Legs', weekday: 1),
        DayDraft(id: 'jog', name: 'Jog', weekday: 2, isRest: true),
      ],
    );
    // Legs was the last workout, on Friday under the old weekdays.
    const lastWeek = [(date: '2026-12-11', dayId: 'legs')];
    final monday = DateTime(2026, 12, 14);

    test('without a restart, the queue carries on after Legs', () {
      final week = weekSchedule(bro(), today: monday, finished: lastWeek);
      expect(show(week), 'Chest Jog Back Arms Legs – –');
    });

    test('restarted today, the week follows the weekdays as set', () {
      final week = weekSchedule(
        bro(queueStart: '2026-12-14'),
        today: monday,
        finished: lastWeek,
      );
      expect(show(week), 'Legs Jog Chest Back Arms – –');
    });

    test('restarted midweek, today gets its own day', () {
      final week = weekSchedule(
        bro(queueStart: '2026-12-17'),
        today: DateTime(2026, 12, 17), // Thursday
        finished: [(date: '2026-12-14', dayId: 'chest')],
      );
      // Monday keeps its weekday's day, done; nothing earlier is missed.
      expect(show(week), 'Legs✓ Jog Chest Back Arms – –');
    });

    test('a missed day still rolls forward after the restart', () {
      final week = weekSchedule(
        bro(queueStart: '2026-12-14'),
        today: DateTime(2026, 12, 16), // Wednesday, Monday missed
        finished: lastWeek,
      );
      expect(show(week), 'Legs✗ Jog Legs Chest Back – –');
    });

    test('the later of block start and restart is the anchor', () {
      expect(queueAnchor(bro()), '2026-11-23');
      expect(queueAnchor(bro(queueStart: '2026-12-14')), '2026-12-14');
      expect(queueAnchor(bro(queueStart: '2026-11-01')), '2026-11-23');
    });

    test('which saves move training days', () {
      final before = bro();
      expect(trainingWeekdaysChanged(before, before.copy()), isFalse);
      expect(
        trainingWeekdaysChanged(before, before.copy()..days[0].weekday = 6),
        isTrue,
      );
      expect(
        trainingWeekdaysChanged(
          before,
          before.copy()..days.add(DayDraft(name: 'Abs', weekday: 6)),
        ),
        isTrue,
      );
      // A rest day moving doesn't change the queue.
      expect(
        trainingWeekdaysChanged(before, before.copy()..days[4].weekday = 6),
        isFalse,
      );
    });
  });
}
