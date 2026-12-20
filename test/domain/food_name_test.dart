import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/domain/food_name.dart';

void main() {
  group('shortFoodName', () {
    test('cuts at the first comma', () {
      expect(
        shortFoodName('Chicken breast, bone-in (as bought)'),
        'Chicken breast',
      );
      expect(shortFoodName('Greek yogurt, plain, non-fat'), 'Greek yogurt');
    });

    test('drops a bracket that lists things, whole (BUG-033)', () {
      expect(
        shortFoodName('Chicken breast fillet (boneless, skinless)'),
        'Chicken breast fillet',
      );
      expect(shortFoodName('Mutton meat (lamb, lean and fat)'), 'Mutton meat');
      expect(
        shortFoodName('Luncheon meat (pork, canned), sliced'),
        'Luncheon meat',
      );
    });

    test('keeps a bracket with one other name', () {
      expect(shortFoodName('Lentils (dhal)'), 'Lentils (dhal)');
      expect(shortFoodName('Tuna, canned in water (drained)'), 'Tuna');
    });

    test('leaves names without a comma alone', () {
      expect(shortFoodName('Seaweed (nori)'), 'Seaweed (nori)');
      expect(shortFoodName('  Tempeh '), 'Tempeh');
      expect(shortFoodName(''), '');
    });

    test('a stray closing bracket does not stop the cut', () {
      expect(shortFoodName('Odd) name, raw'), 'Odd) name');
    });
  });

  // Stops the bug coming back: every screen shortens names through
  // shortFoodName, never by splitting on the first comma.
  test('no code shortens a name with split(",").first', () {
    final offenders = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            f.readAsStringSync().contains(".split(',').first"))
          f.path,
    ];
    expect(offenders, isEmpty);
  });
}
