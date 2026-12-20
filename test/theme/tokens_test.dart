import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/theme/app_theme.dart';

/// WCAG contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  for (final (name, c) in [
    ('light', PingganColors.light),
    ('dark', PingganColors.dark),
  ]) {
    group('$name tokens', () {
      // Text and food colours read at 4.5:1 on both page and card.
      for (final (token, colour) in [
        ('text', c.text),
        ('textMuted', c.textMuted),
        ('kcal', c.kcal),
        ('protein', c.protein),
        ('carbs', c.carbs),
        ('fat', c.fat),
        ('warning', c.warning),
        ('danger', c.danger),
        ('brand', c.brand),
      ]) {
        test('$token reads at 4.5:1', () {
          expect(contrast(colour, c.surface), greaterThanOrEqualTo(4.5));
          expect(contrast(colour, c.background), greaterThanOrEqualTo(4.5));
          // The receipt cards' paper too (TEST-011).
          expect(contrast(colour, c.receipt), greaterThanOrEqualTo(4.5));
        });
      }

      test('badges and the highlight card read at 4.5:1', () {
        expect(
          contrast(c.userPriceText, c.userPriceBg),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(c.brandSoftText, c.brandSoft),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(c.onHighlightMuted, c.highlight),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(c.accentOnHighlight, c.highlight),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(c.onAccentOnHighlight, c.accentOnHighlight),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(c.linkOnHighlight, c.highlight),
          greaterThanOrEqualTo(4.5),
        );
        expect(contrast(c.brandDeep, c.brandTrack), greaterThanOrEqualTo(4.5));
        expect(contrast(c.text, c.cautionBg), greaterThanOrEqualTo(4.5));
        expect(contrast(c.onHighlight, c.highlight), greaterThanOrEqualTo(4.5));
        expect(contrast(c.onDanger, c.danger), greaterThanOrEqualTo(4.5));
        expect(contrast(c.brand, c.brandSoft), greaterThanOrEqualTo(4.5));
      });

      test('macro fills stand out from the track at 3:1', () {
        for (final fill in [c.kcal, c.protein, c.carbs, c.fat]) {
          expect(contrast(fill, c.barTrack), greaterThanOrEqualTo(3));
        }
      });
    });
  }

  test('sets bars stand out from the target band at 3:1', () {
    for (final (c, workout) in [
      (PingganColors.light, TabAccent.workout.color),
      (PingganColors.dark, TabAccent.workout.darkColor),
    ]) {
      for (final fill in [workout, c.warning]) {
        expect(contrast(fill, c.bandTrack), greaterThanOrEqualTo(3));
      }
    }
  });

  test('both themes define every token', () {
    expect(
      PingganColors.dark.all.map((e) => e.$1),
      PingganColors.light.all.map((e) => e.$1),
    );
  });

  test('screens take colours from the tokens, not raw hex', () {
    // So dark mode only has to supply a second set of tokens.
    final offenders = <String>[];
    for (final f in Directory('lib/features').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final src = f.readAsStringSync();
      // Colors.white and Colors.black are right in one theme only (item 18,
      // PR 9): use a token, or the scheme's onPrimary / onPrimaryFixed.
      if (src.contains('AppColors.') ||
          src.contains('Color(0x') ||
          src.contains('Colors.white') ||
          src.contains('Colors.black')) {
        offenders.add(f.path);
      }
    }
    expect(offenders, isEmpty);
  });
}
