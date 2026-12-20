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

  group('dark tab colours', () {
    const c = PingganColors.dark;
    for (final a in TabAccent.values) {
      final theme = buildAppTheme(accent: a, brightness: Brightness.dark);
      final scheme = theme.colorScheme;

      test('${a.name} reads at 4.5:1 or better', () {
        // Accent text and icons on the page and on cards.
        expect(contrast(a.darkColor, c.surface), greaterThanOrEqualTo(4.5));
        expect(contrast(a.darkColor, c.background), greaterThanOrEqualTo(4.5));
        // Chips and the header band: accent text on the soft fill, and body
        // text too.
        expect(contrast(a.darkColor, a.darkSoft), greaterThanOrEqualTo(4.5));
        expect(contrast(c.text, a.darkSoft), greaterThanOrEqualTo(4.5));
        // Dark ink on filled buttons.
        expect(
          contrast(scheme.onPrimary, scheme.primary),
          greaterThanOrEqualTo(4.5),
        );
        // Outlined-button edges are visible (3:1, non-text).
        expect(contrast(a.darkLight, c.surface), greaterThanOrEqualTo(3));
      });

      test('${a.name} keeps the deep accent card', () {
        // The big cards stay the deep colour with white text, both ends of
        // the gradient.
        expect(scheme.primaryFixed, a.color);
        for (final end in accentCardGradient(scheme).colors) {
          expect(
            contrast(scheme.onPrimaryFixed, end),
            greaterThanOrEqualTo(4.5),
          );
        }
      });

      test('${a.name} drives the dark theme', () {
        expect(theme.brightness, Brightness.dark);
        expect(theme.extension<PingganColors>(), c);
        expect(scheme.primary, a.darkColor);
        expect(scheme.primaryContainer, a.darkSoft);
        expect(scheme.surface, c.surface);
        expect(theme.scaffoldBackgroundColor, c.background);
      });
    }
  });

  test('the light theme is unchanged by the dark one', () {
    for (final a in TabAccent.values) {
      final scheme = buildAppTheme(accent: a).colorScheme;
      expect(scheme.brightness, Brightness.light);
      expect(scheme.onPrimary, Colors.white);
      expect(scheme.primaryFixed, a.color);
    }
  });
}
