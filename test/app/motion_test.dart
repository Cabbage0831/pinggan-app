import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/motion.dart';

void main() {
  group('motionMediaQuery', () {
    test('Reduce Motion on turns animations off', () {
      final m = motionMediaQuery(const MediaQueryData(), reduce: true);
      expect(m.disableAnimations, isTrue);
    });

    test('off follows the phone', () {
      expect(
        motionMediaQuery(
          const MediaQueryData(),
          reduce: false,
        ).disableAnimations,
        isFalse,
      );
      expect(
        motionMediaQuery(
          const MediaQueryData(disableAnimations: true),
          reduce: false,
        ).disableAnimations,
        isTrue,
        reason: 'the switch never turns motion up past the phone',
      );
    });
  });

  group('withMotionTransitions', () {
    final theme = ThemeData();

    test('keeps Flutter\'s own transitions normally', () {
      expect(withMotionTransitions(theme, reduced: false), same(theme));
    });

    test('fades on every platform when reduced', () {
      final builders = withMotionTransitions(
        theme,
        reduced: true,
      ).pageTransitionsTheme.builders;
      for (final p in TargetPlatform.values) {
        expect(builders[p], isA<ReducedMotionPageTransitionsBuilder>());
      }
    });
  });
}
