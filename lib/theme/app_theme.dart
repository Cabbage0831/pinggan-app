import 'package:material_ui/material_ui.dart';

/// Colours from the Pinggan design canvas ("Pinggan — app screens").
abstract final class AppColors {
  // Surfaces
  static const background = Color(0xFFF6F6F3);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFE4E4DF);
  static const divider = Color(0xFFECECE7);
  static const inputBorder = Color(0xFFDADAD4);
  static const segmentTrack = Color(0xFFF0F0EC);

  // Text
  static const text = Color(0xFF17191C);
  static const textMuted = Color(0xFF5B5F66);

  // Brand green. Also Today's accent; see [TabAccent].
  static const primary = Color(0xFF0E7466);
  static const primaryPressed = Color(0xFF0A5A4F);
  static const primarySoft = Color(0xFFE3F1EE);
  static const primarySoftText = Color(0xFF2E5E57);

  /// Today's bar on the calorie chart: still filling up.
  static const primaryLight = Color(0xFF9FD3C9);

  // Food data: the same on every tab, whatever the accent.
  static const protein = primary;
  static const carbs = Color(0xFF2F64C4);
  static const fat = Color(0xFFB4530A);
  static const barTrack = Color(0xFFECECE7);

  // Dark cards (today's workout, daily target)
  static const dark = Color(0xFF17191C);
  static const darkRaised = Color(0xFF25282D);
  static const onDarkMuted = Color(0xFFC9CCD1);
  static const accentOnDark = Color(0xFF3FBFA9);
  static const onAccentOnDark = Color(0xFF0B1F1C);
  static const linkOnDark = Color(0xFF7FD6C6);

  // Price source badges: PriceCatcher uses primarySoft / primarySoftText
  static const userPriceBg = Color(0xFFFBEBDD);
  static const userPriceText = Color(0xFF7A3A06);

  static const danger = Color(0xFFB42318);
}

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

/// The app theme in [accent]'s colours (the selected tab's).
ThemeData buildAppTheme({TabAccent accent = TabAccent.today}) {
  final scheme = ColorScheme(
    brightness: Brightness.light,
    primary: accent.color,
    onPrimary: Colors.white,
    primaryContainer: accent.soft,
    onPrimaryContainer: accent.color,
    // The outlined-button edge, for widgets that draw their own.
    primaryFixedDim: accent.light,
    secondary: AppColors.carbs,
    onSecondary: Colors.white,
    tertiary: AppColors.fat,
    onTertiary: Colors.white,
    error: AppColors.danger,
    onError: Colors.white,
    surface: AppColors.surface,
    onSurface: AppColors.text,
    onSurfaceVariant: AppColors.textMuted,
    surfaceContainerHighest: AppColors.segmentTrack,
    outline: AppColors.inputBorder,
    outlineVariant: AppColors.border,
    inverseSurface: AppColors.dark,
    onInverseSurface: Colors.white,
  );

  TextStyle display(double size, {double letterSpacing = 0}) => TextStyle(
    fontFamily: AppFonts.display,
    fontSize: size,
    fontWeight: FontWeight.w600,
    letterSpacing: letterSpacing,
    color: AppColors.text,
  );

  TextStyle body(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.text,
  }) => TextStyle(
    fontFamily: AppFonts.body,
    fontSize: size,
    fontWeight: weight,
    color: color,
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
    bodySmall: body(13, color: AppColors.textMuted),
    labelLarge: body(16, weight: FontWeight.w600),
    labelMedium: body(13, weight: FontWeight.w600),
    // Source notes, nav labels
    labelSmall: body(11, color: AppColors.textMuted),
  );

  final buttonText = body(16, weight: FontWeight.w600);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: AppFonts.body,
    textTheme: textTheme,
    scaffoldBackgroundColor: AppColors.background,
    dividerTheme: const DividerThemeData(
      color: AppColors.divider,
      thickness: 1,
      space: 1,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: textTheme.titleLarge,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: const BorderSide(color: AppColors.border),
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
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      labelStyle: body(13, weight: FontWeight.w600),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.input),
        borderSide: const BorderSide(color: AppColors.inputBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.input),
        borderSide: BorderSide(color: accent.color, width: 2),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface,
      selectedColor: accent.soft,
      side: const BorderSide(color: AppColors.border),
      labelStyle: body(13),
      shape: const StadiumBorder(),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      height: 72,
      // The design marks the current tab by colour only, no pill.
      indicatorColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 22,
          color: states.contains(WidgetState.selected)
              ? accent.color
              : AppColors.textMuted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? body(11, weight: FontWeight.w600, color: accent.color)
            : body(11, color: AppColors.textMuted),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: accent.color,
      linearTrackColor: AppColors.barTrack,
    ),
  );
}
