import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

export 'tokens.dart';

/// Each tab's own colour (the header band, buttons, chips, nav bar), in a
/// light and a dark set.
///
/// Light: every [color] reads at 4.5:1 or better as white text on it and as
/// text on white. [soft] fills the header band and icon chips; [light]
/// edges outlined buttons.
///
/// Dark: [darkColor] is a lighter shade for text, icons and filled buttons
/// (with [AccentShades.onFilled] dark ink on them); [darkSoft] and
/// [darkLight] play the same parts as [soft] and [light]. The big accent
/// cards keep the deep [color] in both themes (see [accentCardGradient]),
/// so they don't glare at night.
enum TabAccent {
  today(
    Color(0xFF0E7466),
    Color(0xFFE3F1EE),
    Color(0xFF9FD3C9),
    Color(0xFF3FBFA9),
    Color(0xFF1D3632),
    Color(0xFF2F7E70),
  ),
  logFood(
    Color(0xFF3B7A1E),
    Color(0xFFE8F3DF),
    Color(0xFFB9DCA2),
    Color(0xFF7CC35A),
    Color(0xFF273725),
    Color(0xFF548041),
  ),
  workout(
    Color(0xFFC2410C),
    Color(0xFFFDEBE1),
    Color(0xFFF6B99A),
    Color(0xFFFB8A50),
    Color(0xFF3B2E23),
    Color(0xFFA05E3B),
  ),
  progress(
    Color(0xFF6D28D9),
    Color(0xFFEFE7FD),
    Color(0xFFC9B3F5),
    Color(0xFFA98BF5),
    Color(0xFF2E2E3E),
    Color(0xFF6F5F9E),
  ),
  settings(
    Color(0xFF475569),
    Color(0xFFE9EDF2),
    Color(0xFFB8C2CF),
    Color(0xFFA0AEC0),
    Color(0xFF2D3335),
    Color(0xFF69747E),
  );

  const TabAccent(
    this.color,
    this.soft,
    this.light,
    this.darkColor,
    this.darkSoft,
    this.darkLight,
  );
  final Color color;
  final Color soft;
  final Color light;
  final Color darkColor;
  final Color darkSoft;
  final Color darkLight;

  /// This tab's colours for [brightness].
  AccentShades shades(Brightness brightness) => switch (brightness) {
    Brightness.light => (
      color: color,
      onFilled: Colors.white,
      soft: soft,
      light: light,
    ),
    Brightness.dark => (
      color: darkColor,
      onFilled: _darkInk,
      soft: darkSoft,
      light: darkLight,
    ),
  };
}

/// One theme's tab colours: [color] for text, icons and filled buttons,
/// [onFilled] for text on a filled button, [soft] for tinted fills, [light]
/// for outlined-button edges.
typedef AccentShades = ({Color color, Color onFilled, Color soft, Color light});

/// Text on the light accents of the dark theme (6.3:1 or better on each).
const _darkInk = Color(0xFF0B1F1C);

/// The fill of a bold card in the tab's deep colour (in both themes), for
/// [ColorScheme.onPrimaryFixed] text. It darkens rather than lightens, so
/// the text stays at 4.5:1 or better.
LinearGradient accentCardGradient(ColorScheme scheme) => LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    scheme.primaryFixed,
    Color.lerp(scheme.primaryFixed, _cardShade, 0.22)!,
  ],
);

/// What the accent card's gradient darkens towards.
const _cardShade = Color(0xFF000000);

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

/// The app theme in [accent]'s colours (the selected tab's), light or dark.
/// Its tokens are [PingganColors.light] or [PingganColors.dark]
/// (`context.colors`).
ThemeData buildAppTheme({
  TabAccent accent = TabAccent.today,
  Brightness brightness = Brightness.light,
}) {
  final c = switch (brightness) {
    Brightness.light => PingganColors.light,
    Brightness.dark => PingganColors.dark,
  };
  final a = accent.shades(brightness);
  final scheme = ColorScheme(
    brightness: brightness,
    primary: a.color,
    onPrimary: a.onFilled,
    primaryContainer: a.soft,
    onPrimaryContainer: a.color,
    // The outlined-button edge, for widgets that draw their own.
    primaryFixedDim: a.light,
    // The deep accent of the big accent cards, in both themes.
    primaryFixed: accent.color,
    onPrimaryFixed: c.onAccentCard,
    // Material widgets (segmented buttons, chips) fill with the secondary
    // colour, so it is the tab's accent too. The macro colours come from
    // [PingganColors], never from the scheme, so they can't leak.
    secondary: a.color,
    onSecondary: a.onFilled,
    secondaryContainer: a.soft,
    onSecondaryContainer: a.color,
    tertiary: a.color,
    onTertiary: a.onFilled,
    error: c.danger,
    onError: c.onDanger,
    surface: c.surface,
    onSurface: c.text,
    onSurfaceVariant: c.textMuted,
    surfaceContainerHighest: c.segmentTrack,
    outline: c.inputBorder,
    outlineVariant: c.border,
    inverseSurface: c.highlight,
    onInverseSurface: c.onHighlight,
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
        backgroundColor: a.color,
        foregroundColor: a.onFilled,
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
            states.contains(WidgetState.selected) ? a.onFilled : c.textMuted,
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
        foregroundColor: a.color,
        minimumSize: const Size(44, 36),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        side: BorderSide(color: a.light),
        textStyle: body(15, weight: FontWeight.w600),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: a.color,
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
        borderSide: BorderSide(color: a.color, width: 2),
      ),
      // Without these, a field with an error lost its box and fell back
      // to Material's underline.
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.input),
        borderSide: BorderSide(color: c.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.input),
        borderSide: BorderSide(color: c.danger, width: 2),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.surface,
      selectedColor: a.soft,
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
          color: states.contains(WidgetState.selected) ? a.color : c.textMuted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? body(12, weight: FontWeight.w600, color: a.color)
            : body(12, color: c.textMuted),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: a.color,
      linearTrackColor: c.barTrack,
    ),
  );
}

/// Digits all the same width, so numbers don't shift as they change
/// (kcal left, RM spent).
const _tabular = [FontFeature.tabularFigures()];
