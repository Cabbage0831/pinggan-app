import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/enums.dart';
import 'package:pinggan_app/domain/splits.dart';

void main() {
  final library = {
    for (final e
        in (jsonDecode(File('assets/data/exercises.json').readAsStringSync())
                as Map<String, dynamic>)['exercises']
            as List)
      (e as Map<String, dynamic>)['id'] as String: e,
  };
  ({Muscle primary, List<Muscle> secondary})? musclesOf(String id) {
    final e = library[id];
    if (e == null) return null;
    return (
      primary: Muscle.values.byName(e['primary'] as String),
      secondary: [
        for (final m in (e['secondary'] as List).cast<String>())
          Muscle.values.byName(m),
      ],
    );
  }

  group('templates (FR-SPLIT-1)', () {
    test('the five splits, with PPL as 3 or 6 days', () {
      expect(
        {for (final t in splitTemplates) t.key: t.trainingDays},
        {
          'full_body': 3,
          'upper_lower': 4,
          'ppl_3': 3,
          'ppl_6': 6,
          'bro': 5,
          'arnold': 6,
        },
      );
    });

    test('every exercise they use is in the bundled library', () {
      expect(templateExerciseIds().difference(library.keys.toSet()), isEmpty);
    });

    test('every template can be saved as it comes', () {
      for (final t in splitTemplates) {
        expect(t.build().problem, isNull, reason: t.name);
      }
    });

    test('each build is a fresh copy, so edits don\'t leak', () {
      final t = splitTemplates.first;
      t.build().days.first.exercises.clear();
      expect(t.build().days.first.exercises, isNotEmpty);
    });

    test('the PPL push day matches the design\'s targets', () {
      final push = splitTemplates
          .firstWhere((t) => t.key == 'ppl_6')
          .build()
          .days
          .first;
      expect(push.name, 'Push A');
      expect(targetLabel(push.exercises.first), '4 × 6–8 · RPE 8 · rest 3:00');
      expect(push.totalSets, 20);
    });

    test('the library\'s IDs are unique and muscles valid', () {
      final raw =
          (jsonDecode(File('assets/data/exercises.json').readAsStringSync())
                  as Map<String, dynamic>)['exercises']
              as List;
      expect(raw.length, library.length);
      for (final id in library.keys) {
        expect(musclesOf(id), isNotNull);
      }
    });
  });

  test('a template fits the training days a week (FR-SPLIT-8)', () {
    expect(recommendedTemplate(0), isNull);
    expect(recommendedTemplate(3)!.key, 'full_body');
    expect(recommendedTemplate(4)!.key, 'upper_lower');
    expect(recommendedTemplate(5)!.key, 'bro');
    expect(recommendedTemplate(6)!.key, 'ppl_6');
    expect(recommendedTemplate(7)!.key, 'ppl_6');
  });

  group('sets per muscle (FR-SPLIT-5)', () {
    test('primary counts 1, secondary ½; rest days count nothing', () {
      final sets = setsPerMuscle([
        DayDraft(
          name: 'Push',
          exercises: [
            ExerciseTarget.forRange(
              'ex:bench_press',
              sets: 4,
              repMin: 6,
              repMax: 8,
            ),
          ],
        ),
        DayDraft(
          name: 'Rest',
          isRest: true,
          exercises: [
            ExerciseTarget.forRange(
              'ex:bench_press',
              sets: 4,
              repMin: 6,
              repMax: 8,
            ),
          ],
        ),
      ], musclesOf);
      expect(sets, {
        Muscle.chest: 4.0,
        Muscle.triceps: 2.0,
        Muscle.shoulders: 2.0,
      });
    });

    test('flags main muscles under 10 or over 20, rounding first', () {
      expect(
        muscleFlags({
          Muscle.chest: 16,
          Muscle.hamstrings: 8,
          Muscle.back: 21,
          Muscle.biceps: 9.5, // rounds to 10: fine
          Muscle.triceps: 12,
          Muscle.quads: 20.4, // rounds to 20: fine
          Muscle.calves: 3, // calves, abs, glutes, forearms: never flagged
          Muscle.glutes: 25,
        }),
        [
          (Muscle.back, 21.0),
          (Muscle.shoulders, 0.0), // trains nothing for them: flagged as 0
          (Muscle.hamstrings, 8.0),
        ],
      );
    });

    test('nothing is flagged before any exercise is added', () {
      expect(muscleFlags({}), isEmpty);
    });

    for (final t in splitTemplates) {
      test('${t.name} keeps every main muscle at 10–20 sets', () {
        final sets = setsPerMuscle(t.build().days, musclesOf);
        expect(muscleFlags(sets), isEmpty, reason: '$sets');
      });
    }
  });

  test('rest and RPE defaults follow the rep range', () {
    expect(defaultRestS(5), 180);
    expect(defaultRestS(8), 180);
    expect(defaultRestS(10), 150);
    expect(defaultRestS(12), 120);
    expect(defaultRestS(15), 90);
    final iso = ExerciseTarget.forRange('x', sets: 3, repMin: 12, repMax: 15);
    expect(iso.rpe, 9);
    expect(ExerciseTarget.forRange('x', sets: 3, repMin: 8, repMax: 12).rpe, 8);
  });

  test('a day\'s length: 45 s a set plus rest, 5 min warm-up, to 5 min', () {
    final day = DayDraft(
      name: 'Push',
      exercises: [
        ExerciseTarget.forRange('x', sets: 4, repMin: 6, repMax: 8), // 900 s
        ExerciseTarget.forRange('x', sets: 4, repMin: 12, repMax: 15), // 540
      ],
    );
    // 1440 s = 24 min, + 5 = 29 -> 30.
    expect(estimateMinutes(day), 30);
  });

  test('week plan puts each day on its weekday, Monday first', () {
    final plan = weekPlan([
      DayDraft(name: 'Push', weekday: 1),
      DayDraft(name: 'Pull', weekday: 3),
      DayDraft(name: 'Spare'),
      DayDraft(name: 'Rest', weekday: 7, isRest: true),
    ]);
    expect(
      [for (final d in plan) d?.name],
      ['Push', null, 'Pull', null, null, null, 'Rest'],
    );
  });

  group('a split can\'t be saved when', () {
    SplitDraft ok() => SplitDraft(
      name: 'Mine',
      days: [
        DayDraft(
          name: 'A',
          weekday: 1,
          exercises: [
            ExerciseTarget.forRange('x', sets: 3, repMin: 8, repMax: 12),
          ],
        ),
      ],
    );

    test('it is fine as built', () => expect(ok().problem, isNull));

    test('it has no name', () {
      expect((ok()..name = '  ').problem, 'Give the split a name.');
    });

    test('it has only rest days', () {
      final s = ok()..days.first.isRest = true;
      expect(s.problem, 'Add at least one training day.');
    });

    test('a training day has no exercises', () {
      final s = ok()..days.add(DayDraft(name: 'B'));
      expect(s.problem, 'B has no exercises yet.');
    });

    test('two days share a weekday', () {
      final s = ok()..days.add(DayDraft(name: 'R', weekday: 1, isRest: true));
      expect(s.problem, 'Two days are on Monday.');
    });

    test('it has more than 7 training days', () {
      final s = ok();
      for (var i = 0; i < 7; i++) {
        s.days.add(s.days.first.copy()..weekday = null);
      }
      expect(s.problem, 'A split has at most 7 training days.');
    });
  });

  test('sets a week show halves as ½', () {
    expect(setsLabel(10), '10');
    expect(setsLabel(17.5), '17½');
    expect(setsLabel(0.5), '½');
    expect(setsLabel(0), '0');
    expect(setsLabel(9.25), '9.3');
  });
}
