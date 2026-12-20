import 'package:material_ui/material_ui.dart';

/// Pinggan's design tokens (REDESIGN_PLAN.md section 2). Screens read
/// colours from here through `context.colors`, never as raw hex, so each
/// theme (light now, dark later) supplies its own values.
@immutable
class PingganColors extends ThemeExtension<PingganColors> {
  const PingganColors({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.border,
    required this.divider,
    required this.inputBorder,
    required this.segmentTrack,
    required this.text,
    required this.textMuted,
    required this.receipt,
    required this.brand,
    required this.brandSoft,
    required this.brandSoftText,
    required this.brandLight,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.barTrack,
    required this.bandTrack,
    required this.warning,
    required this.danger,
    required this.highlight,
    required this.highlightRaised,
    required this.onHighlightMuted,
    required this.accentOnHighlight,
    required this.onAccentOnHighlight,
    required this.linkOnHighlight,
    required this.userPriceBg,
    required this.userPriceText,
    required this.brandTrack,
    required this.brandDeep,
    required this.cautionBg,
    required this.onAccentCard,
    required this.onDanger,
    required this.onHighlight,
    required this.highlightBorder,
  });

  /// The page behind the cards.
  final Color background;

  /// Cards, sheets, the nav bar.
  final Color surface;

  /// A card inside a card.
  final Color surfaceRaised;

  /// Card edges (decorative).
  final Color border;

  /// Lines between rows.
  final Color divider;

  /// Text field edges.
  final Color inputBorder;

  /// Behind segmented controls and inset panels.
  final Color segmentTrack;

  /// Body and titles.
  final Color text;

  /// Secondary lines. 5.9:1 on [background] in light, 7.3:1 on [surface] in dark.
  final Color textMuted;

  /// The warm paper of the receipt cards.
  final Color receipt;

  /// Pinggan teal, whatever the tab.
  final Color brand;

  /// Badges in the brand colour.
  final Color brandSoft;

  /// Text on [brandSoft].
  final Color brandSoftText;

  /// A bar that is still filling up (today on a chart).
  final Color brandLight;

  /// Calories, on every screen.
  final Color kcal;

  /// Protein, on every screen.
  final Color protein;

  /// Carbs, on every screen.
  final Color carbs;

  /// Fat, on every screen.
  final Color fat;

  /// The empty part of a bar or ring.
  final Color barTrack;

  /// A target zone shaded on a bar's track (sets per muscle).
  final Color bandTrack;

  /// Something to look at, not an error.
  final Color warning;

  /// Errors and delete buttons.
  final Color danger;

  /// The dark highlight card (today's workout, daily target).
  final Color highlight;

  /// A panel inside [highlight].
  final Color highlightRaised;

  /// Secondary text on [highlight].
  final Color onHighlightMuted;

  /// The brand colour on [highlight].
  final Color accentOnHighlight;

  /// Text on [accentOnHighlight].
  final Color onAccentOnHighlight;

  /// Links on [highlight].
  final Color linkOnHighlight;

  /// Badge for a price you entered.
  final Color userPriceBg;

  /// Text on [userPriceBg].
  final Color userPriceText;

  /// The rest timer's track.
  final Color brandTrack;

  /// Big numbers on [brandTrack] (the rest timer).
  final Color brandDeep;

  /// Behind a note to double-check (an unsure scan).
  final Color cautionBg;

  /// Text on the deep accent cards (Workout today, a saved label).
  final Color onAccentCard;

  /// Text on a [danger] fill.
  final Color onDanger;

  /// Main text on [highlight] (chart tooltips).
  final Color onHighlight;

  /// The edge of the [highlight] card; it only shows in dark, where the
  /// card is otherwise the same as the page around it.
  final Color highlightBorder;

  /// The light theme: the colours from the Pinggan design canvas.
  static const light = PingganColors(
    background: Color(0xFFF6F6F3),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    border: Color(0xFFE4E4DF),
    divider: Color(0xFFECECE7),
    inputBorder: Color(0xFFDADAD4),
    segmentTrack: Color(0xFFF0F0EC),
    text: Color(0xFF17191C),
    textMuted: Color(0xFF5B5F66),
    receipt: Color(0xFFFFFDF7),
    brand: Color(0xFF0E7466),
    brandSoft: Color(0xFFE3F1EE),
    brandSoftText: Color(0xFF2E5E57),
    brandLight: Color(0xFF9FD3C9),
    kcal: Color(0xFF0E7466),
    protein: Color(0xFF0E7466),
    carbs: Color(0xFF2F64C4),
    fat: Color(0xFFB4530A),
    barTrack: Color(0xFFECECE7),
    bandTrack: Color(0xFFD9D9D1),
    warning: Color(0xFFB4530A),
    danger: Color(0xFFB42318),
    highlight: Color(0xFF17191C),
    highlightRaised: Color(0xFF25282D),
    onHighlightMuted: Color(0xFFC9CCD1),
    accentOnHighlight: Color(0xFF3FBFA9),
    onAccentOnHighlight: Color(0xFF0B1F1C),
    linkOnHighlight: Color(0xFF7FD6C6),
    userPriceBg: Color(0xFFFBEBDD),
    userPriceText: Color(0xFF7A3A06),
    brandTrack: Color(0xFFC8E3DD),
    brandDeep: Color(0xFF0A3F38),
    cautionBg: Color(0xFFFFF4D6),
    onAccentCard: Color(0xFFFFFFFF),
    onDanger: Color(0xFFFFFFFF),
    onHighlight: Color(0xFFFFFFFF),
    highlightBorder: Color(0xFF17191C),
  );

  /// The dark theme. Every text colour reads at 4.5:1 or better on
  /// [surface] and [background] (see test/theme/tokens_test.dart).
  static const dark = PingganColors(
    background: Color(0xFF0E1211),
    surface: Color(0xFF171C1B),
    surfaceRaised: Color(0xFF20262A),
    border: Color(0xFF2C3331),
    divider: Color(0xFF252B29),
    inputBorder: Color(0xFF3A4240),
    segmentTrack: Color(0xFF20262A),
    text: Color(0xFFECEFEE),
    textMuted: Color(0xFFA3ABA8),
    receipt: Color(0xFF1D211F),
    brand: Color(0xFF3FBFA9),
    brandSoft: Color(0xFF16302B),
    brandSoftText: Color(0xFF9FD3C9),
    brandLight: Color(0xFF2E5E57),
    kcal: Color(0xFF3FBFA9),
    protein: Color(0xFF3FBFA9),
    carbs: Color(0xFF6B9BF0),
    fat: Color(0xFFE8893A),
    barTrack: Color(0xFF2C3331),
    bandTrack: Color(0xFF3F4846),
    warning: Color(0xFFF2B33D),
    danger: Color(0xFFF97066),
    highlight: Color(0xFF20262A),
    highlightRaised: Color(0xFF2C3331),
    onHighlightMuted: Color(0xFFC9CCD1),
    accentOnHighlight: Color(0xFF3FBFA9),
    onAccentOnHighlight: Color(0xFF0B1F1C),
    linkOnHighlight: Color(0xFF7FD6C6),
    userPriceBg: Color(0xFF3A2614),
    userPriceText: Color(0xFFF6C79A),
    brandTrack: Color(0xFF1F3B36),
    brandDeep: Color(0xFFCDEDE7),
    cautionBg: Color(0xFF3A3115),
    onAccentCard: Color(0xFFFFFFFF),
    onDanger: Color(0xFF2A0A07),
    onHighlight: Color(0xFFECEFEE),
    highlightBorder: Color(0xFF3A4240),
  );

  /// Every token by name, for tests.
  List<(String, Color)> get all => [
    ('background', background),
    ('surface', surface),
    ('surfaceRaised', surfaceRaised),
    ('border', border),
    ('divider', divider),
    ('inputBorder', inputBorder),
    ('segmentTrack', segmentTrack),
    ('text', text),
    ('textMuted', textMuted),
    ('receipt', receipt),
    ('brand', brand),
    ('brandSoft', brandSoft),
    ('brandSoftText', brandSoftText),
    ('brandLight', brandLight),
    ('kcal', kcal),
    ('protein', protein),
    ('carbs', carbs),
    ('fat', fat),
    ('barTrack', barTrack),
    ('bandTrack', bandTrack),
    ('warning', warning),
    ('danger', danger),
    ('highlight', highlight),
    ('highlightRaised', highlightRaised),
    ('onHighlightMuted', onHighlightMuted),
    ('accentOnHighlight', accentOnHighlight),
    ('onAccentOnHighlight', onAccentOnHighlight),
    ('linkOnHighlight', linkOnHighlight),
    ('userPriceBg', userPriceBg),
    ('userPriceText', userPriceText),
    ('brandTrack', brandTrack),
    ('brandDeep', brandDeep),
    ('cautionBg', cautionBg),
    ('onAccentCard', onAccentCard),
    ('onDanger', onDanger),
    ('onHighlight', onHighlight),
    ('highlightBorder', highlightBorder),
  ];

  @override
  PingganColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceRaised,
    Color? border,
    Color? divider,
    Color? inputBorder,
    Color? segmentTrack,
    Color? text,
    Color? textMuted,
    Color? receipt,
    Color? brand,
    Color? brandSoft,
    Color? brandSoftText,
    Color? brandLight,
    Color? kcal,
    Color? protein,
    Color? carbs,
    Color? fat,
    Color? barTrack,
    Color? bandTrack,
    Color? warning,
    Color? danger,
    Color? highlight,
    Color? highlightRaised,
    Color? onHighlightMuted,
    Color? accentOnHighlight,
    Color? onAccentOnHighlight,
    Color? linkOnHighlight,
    Color? userPriceBg,
    Color? userPriceText,
    Color? brandTrack,
    Color? brandDeep,
    Color? cautionBg,
    Color? onAccentCard,
    Color? onDanger,
    Color? onHighlight,
    Color? highlightBorder,
  }) => PingganColors(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    surfaceRaised: surfaceRaised ?? this.surfaceRaised,
    border: border ?? this.border,
    divider: divider ?? this.divider,
    inputBorder: inputBorder ?? this.inputBorder,
    segmentTrack: segmentTrack ?? this.segmentTrack,
    text: text ?? this.text,
    textMuted: textMuted ?? this.textMuted,
    receipt: receipt ?? this.receipt,
    brand: brand ?? this.brand,
    brandSoft: brandSoft ?? this.brandSoft,
    brandSoftText: brandSoftText ?? this.brandSoftText,
    brandLight: brandLight ?? this.brandLight,
    kcal: kcal ?? this.kcal,
    protein: protein ?? this.protein,
    carbs: carbs ?? this.carbs,
    fat: fat ?? this.fat,
    barTrack: barTrack ?? this.barTrack,
    bandTrack: bandTrack ?? this.bandTrack,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    highlight: highlight ?? this.highlight,
    highlightRaised: highlightRaised ?? this.highlightRaised,
    onHighlightMuted: onHighlightMuted ?? this.onHighlightMuted,
    accentOnHighlight: accentOnHighlight ?? this.accentOnHighlight,
    onAccentOnHighlight: onAccentOnHighlight ?? this.onAccentOnHighlight,
    linkOnHighlight: linkOnHighlight ?? this.linkOnHighlight,
    userPriceBg: userPriceBg ?? this.userPriceBg,
    userPriceText: userPriceText ?? this.userPriceText,
    brandTrack: brandTrack ?? this.brandTrack,
    brandDeep: brandDeep ?? this.brandDeep,
    cautionBg: cautionBg ?? this.cautionBg,
    onAccentCard: onAccentCard ?? this.onAccentCard,
    onDanger: onDanger ?? this.onDanger,
    onHighlight: onHighlight ?? this.onHighlight,
    highlightBorder: highlightBorder ?? this.highlightBorder,
  );

  @override
  PingganColors lerp(PingganColors? other, double t) {
    if (other == null) return this;
    return PingganColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t)!,
      segmentTrack: Color.lerp(segmentTrack, other.segmentTrack, t)!,
      text: Color.lerp(text, other.text, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      receipt: Color.lerp(receipt, other.receipt, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      brandSoft: Color.lerp(brandSoft, other.brandSoft, t)!,
      brandSoftText: Color.lerp(brandSoftText, other.brandSoftText, t)!,
      brandLight: Color.lerp(brandLight, other.brandLight, t)!,
      kcal: Color.lerp(kcal, other.kcal, t)!,
      protein: Color.lerp(protein, other.protein, t)!,
      carbs: Color.lerp(carbs, other.carbs, t)!,
      fat: Color.lerp(fat, other.fat, t)!,
      barTrack: Color.lerp(barTrack, other.barTrack, t)!,
      bandTrack: Color.lerp(bandTrack, other.bandTrack, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      highlight: Color.lerp(highlight, other.highlight, t)!,
      highlightRaised: Color.lerp(highlightRaised, other.highlightRaised, t)!,
      onHighlightMuted: Color.lerp(
        onHighlightMuted,
        other.onHighlightMuted,
        t,
      )!,
      accentOnHighlight: Color.lerp(
        accentOnHighlight,
        other.accentOnHighlight,
        t,
      )!,
      onAccentOnHighlight: Color.lerp(
        onAccentOnHighlight,
        other.onAccentOnHighlight,
        t,
      )!,
      linkOnHighlight: Color.lerp(linkOnHighlight, other.linkOnHighlight, t)!,
      userPriceBg: Color.lerp(userPriceBg, other.userPriceBg, t)!,
      userPriceText: Color.lerp(userPriceText, other.userPriceText, t)!,
      brandTrack: Color.lerp(brandTrack, other.brandTrack, t)!,
      brandDeep: Color.lerp(brandDeep, other.brandDeep, t)!,
      cautionBg: Color.lerp(cautionBg, other.cautionBg, t)!,
      onAccentCard: Color.lerp(onAccentCard, other.onAccentCard, t)!,
      onDanger: Color.lerp(onDanger, other.onDanger, t)!,
      onHighlight: Color.lerp(onHighlight, other.onHighlight, t)!,
      highlightBorder: Color.lerp(highlightBorder, other.highlightBorder, t)!,
    );
  }
}

extension PingganThemeContext on BuildContext {
  /// The current theme's [PingganColors].
  PingganColors get colors =>
      Theme.of(this).extension<PingganColors>() ?? PingganColors.light;
}

/// The 4/8 dp spacing scale. Section gaps are [xl], card padding [lg].
abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

/// Shared animation timings. Exits run at about 70% of their entrance.
abstract final class AppMotion {
  /// Press states and chips.
  static const fast = Duration(milliseconds: 150);

  /// Sheets, switches and content changing in place.
  static const base = Duration(milliseconds: 250);

  /// Bars and rings filling up.
  static const fill = Duration(milliseconds: 600);

  /// Numbers counting up to a new value.
  static const count = Duration(milliseconds: 600);

  /// The new tab fading in after a tab change. Short, so the most-tapped
  /// control never feels slow.
  static const tab = Duration(milliseconds: 210);

  /// The Week Receipt printing out of the till when a plan is saved.
  static const receiptPrint = Duration(milliseconds: 450);

  /// One beat of a loading skeleton's pulse (it runs there and back).
  static const pulse = Duration(milliseconds: 750);

  static const standard = Curves.easeOutCubic;
  static const exit = Curves.easeInCubic;

  /// Whether to keep motion to a minimum: the phone's Remove animations
  /// setting, or the app's own Reduce Motion (the app puts that into the
  /// same flag at its root, see `motionMediaQuery`).
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [duration], or nothing when motion is [reduced].
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;

  /// The exit for an entrance of [duration]: about 70% as long, or nothing
  /// when motion is [reduced].
  static Duration exitOf(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : exitFor(duration);

  /// 70% of [duration]: exits run faster than entrances.
  static Duration exitFor(Duration duration) =>
      Duration(microseconds: (duration.inMicroseconds * 0.7).round());
}

/// Icon sizes, so the same kind of icon is the same size everywhere.
abstract final class AppIconSizes {
  /// Inside a card title's chip.
  static const chip = 17.0;

  /// At the end of a list row.
  static const list = 22.0;

  /// The bottom navigation bar.
  static const nav = 24.0;
}
