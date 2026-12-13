import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/features/common/widgets.dart';
import 'package:pinggan_app/theme/app_theme.dart';

/// WCAG contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('tab colours', () {
    for (final a in TabAccent.values) {
      test('${a.name} reads at 4.5:1 or better', () {
        // White text on filled buttons and the bold card.
        expect(contrast(Colors.white, a.color), greaterThanOrEqualTo(4.5));
        // Accent text on white cards (links, outlined buttons).
        expect(
          contrast(a.color, PingganColors.light.surface),
          greaterThanOrEqualTo(4.5),
        );
        // Body text on the tinted header band.
        expect(
          contrast(PingganColors.light.text, a.soft),
          greaterThanOrEqualTo(4.5),
        );
        // The bold card darkens towards its end, so white stays readable.
        final end = accentCardGradient(buildAppTheme(accent: a).colorScheme)
            .colors
            .last;
        expect(contrast(Colors.white, end), greaterThanOrEqualTo(4.5));
      });

      test('${a.name} drives the theme', () {
        final theme = buildAppTheme(accent: a);
        expect(theme.colorScheme.primary, a.color);
        expect(theme.colorScheme.primaryContainer, a.soft);
        final selected = theme.navigationBarTheme.iconTheme!.resolve({
          WidgetState.selected,
        });
        expect(selected!.color, a.color);
      });
    }
  });

  test('food data colours stay the same on every tab', () {
    const c = PingganColors.light;
    expect(c.protein, TabAccent.today.color);
    expect(c.kcal, c.protein);
    for (final a in TabAccent.values) {
      final theme = buildAppTheme(accent: a);
      // Macro colours come from the tokens, never the scheme, so Material
      // widgets (segmented buttons) can't pick up carbs blue.
      expect(theme.extension<PingganColors>(), c);
      expect(theme.colorScheme.secondary, a.color);
      expect(theme.colorScheme.secondaryContainer, a.soft);
      expect(theme.colorScheme.secondary, isNot(c.carbs));
    }
  });
}
