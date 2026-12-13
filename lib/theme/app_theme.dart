import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

export 'tokens.dart';

/// Each tab's own colour (the header band, buttons, chips, nav bar). Every
/// [color] reads at 4.5:1 or better as white text on it and as text on
/// white. [soft] fills the header band and icon chips; [light] edges
/// outlined buttons.
enum TabAccent {
  today(Color(0xFF0E7466), Color(0xFFE3F1EE), Color(0xFF9FD3C9)),
  logFood(Color(0xFF3B7A1E), Color(0xFFE8F3DF), Color(0xFFB9DCA2)),
  workout(Color(0xFFC2410C), Color(0xFFFDEBE1), Color(0xFFF6B99A)),
  progress(Color(0xFF6D28D9), Color(0xFFEFE7FD), Color(0xFFC9B3F5)),
  settings(Color(0xFF475569), Color(0xFFE9EDF2), Color(0xFFB8C2CF));

  const TabAccent(this.color, this.soft, this.light);
  final Color color;
  final Color soft;
  final Color light;
}

/// Font family names, as declared in pubspec.yaml.
abstract final class AppFonts {
  static const body = 'Inter';
  static const display = 'SpaceGrotesk';
}

/// Corner radii used across the screens.
abstract final class AppRadii {
  static const card = 16.0;
  static const primaryButton = 14.0;
  static const button = 12.0;
  static const input = 10.0;
}

/// The app theme in [accent]'s colours (the selected tab's), with [c] as
/// its tokens (`context.colors`).
ThemeData buildAppTheme({
  TabAccent accent = TabAccent.today,
  PingganColors c = PingganColors.light,
}) {
  final scheme = ColorScheme(
    brightness: Brightness.light,
    primary: accent.color,
    onPrimary: Colors.white,
    primaryContainer: accent.soft,
    onPrimaryContainer: accent.color,
    // The outlined-button edge, for widgets that draw their own.
    primaryFixedDim: accent.light,
    // Material widgets (segmented buttons, chips) fill with the secondary
    // colour, so it is the tab's accent too. The macro colours come from
    // [PingganColors], never from the scheme, so they can't leak.
    secondary: accent.color,
    onSecondary: Colors.white,
    secondaryContainer: accent.soft,
    onSecondaryContainer: accent.color,
    tertiary: accent.color,
    onTertiary: Colors.white,
    error: c.danger,
    onError: Colors.white,
    surface: c.surface,
    onSurface: c.text,
    onSurfaceVariant: c.textMuted,
    surfaceContainerHighest: c.segmentTrack,
    outline: c.inputBorder,
    outlineVariant: c.border,
    inverseSurface: c.highlight,
    onInverseSurface: Colors.white,
  );

  TextStyle display(double size, {double letterSpacing = 0}) => TextStyle(
    fontFamily: AppFonts.display,
    fontSize: size,
    fontWeight: FontWeight.w600,
    letterSpacing: letterSpacing,
    color: c.text,
    fontFeatures: _tabular,
  );

  TextStyle body(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color? color,
  }) => TextStyle(
    fontFamily: AppFonts.body,
    fontSize: size,
    fontWeight: weight,
    color: color ?? c.text,
    fontFeatures: _tabular,
  );

  final textTheme = TextTheme(
    // Big numbers: daily target, kcal left
    displaySmall: display(32),
    // "Today", "Progress"
    headlineLarge: display(30, letterSpacing: -0.5),
    // Onboarding titles, "About you"
    headlineMedium: display(28, letterSpacing: -0.5),
    // Stat values: RM 13.10, grams
    headlineSmall: display(26),
    // Screen headers with a back button: "Add to dinner"
    titleLarge: display(22),
    // Section headings: "Meals"
    titleMedium: body(16, weight: FontWeight.w600),
    // List item titles: "Breakfast"
    titleSmall: body(15, weight: FontWeight.w600),
    bodyLarge: body(15),
    bodyMedium: body(14),
    // Secondary lines: "3 eggs, oats, milk"
    bodySmall: body(13, color: c.textMuted),
    labelLarge: body(16, weight: FontWeight.w600),
    labelMedium: body(13, weight: FontWeight.w600),
    // Source notes, nav labels
    labelSmall: body(12, color: c.textMuted),
  );

  final buttonText = body(16, weight: FontWeight.w600);

  return ThemeData(
    useMaterial3: true,
    extensions: [c],
    colorScheme: scheme,
    fontFamily: AppFonts.body,
    textTheme: textTheme,
    scaffoldBackgroundColor: c.background,
    dividerTheme: DividerThemeData(color: c.divider, thickness: 1, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: c.background,
      foregroundColor: c.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: textTheme.titleLarge,
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(color: c.border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: accent.color,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        textStyle: buttonText,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.primaryButton),
        ),
      ),
    ),
    // Switches keep the big thumb when off as well as on. Material 3 only
    // draws the small "off" thumb when there's no thumb icon, so give every
    // switch an empty one (nothing is drawn).
    switchTheme: SwitchThemeData(
      thumbIcon: WidgetStateProperty.all(const Icon(null)),
      // Off: a muted thumb and edge that read at 3:1 on white (the default
      // outline colour was 1.4:1, so an off switch nearly disappeared).
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? Colors.white : c.textMuted,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? Colors.transparent
            : c.textMuted,
      ),
    ),
    // Every secondary bordered button: compact, light-teal border. The tap
    // area is still padded out to 48 dp (materialTapTargetSize).
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: accent.color,
        minimumSize: const Size(44, 36),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        side: BorderSide(color: accent.light),
        textStyle: body(15, weight: FontWeight.w600),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: accent.color,
        minimumSize: const Size(44, 44),
        textStyle: body(14, weight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      labelStyle: body(13, weight: FontWeight.w600),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.input),
        borderSide: BorderSide(color: c.inputBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.input),
        borderSide: BorderSide(color: accent.color, width: 2),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.surface,
      selectedColor: accent.soft,
      side: BorderSide(color: c.border),
      labelStyle: body(13),
      shape: const StadiumBorder(),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      height: 72,
      // The design marks the current tab by colour only, no pill.
      indicatorColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: AppIconSizes.nav,
          color: states.contains(WidgetState.selected)
              ? accent.color
              : c.textMuted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? body(12, weight: FontWeight.w600, color: accent.color)
            : body(12, color: c.textMuted),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: accent.color,
      linearTrackColor: c.barTrack,
    ),
  );
}

/// Digits all the same width, so numbers don't shift as they change
/// (kcal left, RM spent).
const _tabular = [FontFeature.tabularFigures()];
