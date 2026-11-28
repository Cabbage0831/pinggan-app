import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/enums.dart';
import '../../theme/app_theme.dart';

final _thousands = NumberFormat.decimalPattern('en');

/// 2450 -> "2,450".
String groupDigits(num n) => _thousands.format(n);

/// "Cut · −0.5 kg/week", as on the Today badge.
String goalLabel(GoalType type, double rateKgPerWeek) {
  String rate(String sign) => '$sign${_trim(rateKgPerWeek)} kg/week';
  return switch (type) {
    GoalType.maintain => 'Maintain',
    GoalType.cut => 'Cut · ${rate('−')}',
    GoalType.recomp => 'Recomp · ${rate('−')}',
    GoalType.bulk => 'Bulk · ${rate('+')}',
  };
}

String _trim(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

String slotName(MealSlot slot) => switch (slot) {
  MealSlot.breakfast => 'Breakfast',
  MealSlot.lunch => 'Lunch',
  MealSlot.dinner => 'Dinner',
  MealSlot.snack => 'Snack',
  MealSlot.preWorkout => 'Pre-workout',
  MealSlot.postWorkout => 'Post-workout',
};

/// Grams shown to 0.1 g under 10 g, else whole (NFR-ACC-2 rounding).
String grams(num g) => g < 10 && g != g.roundToDouble()
    ? '${g.toStringAsFixed(1)} g'
    : '${g.round()} g';

/// Whole kilocalories with thousands separators.
String kcal(num k) => '${groupDigits(k.round())} kcal';

/// 2.8 -> "RM 2.80".
String rm(num v) => 'RM ${NumberFormat('#,##0.00', 'en').format(v)}';

/// '2026-11-12' -> "12 Nov".
String shortDate(String isoDate) =>
    DateFormat('d MMM').format(DateTime.parse(isoDate));

/// Where a price came from (FR-COST-4), e.g. "District median, Petaling".
String priceLevelName(PriceLevel level, {String? area}) => switch (level) {
  PriceLevel.personal => 'Your price',
  PriceLevel.receipt => 'Your receipt',
  PriceLevel.premise => area ?? 'Your shop',
  PriceLevel.district => 'District median${area == null ? '' : ', $area'}',
  PriceLevel.state => 'State median${area == null ? '' : ', $area'}',
  PriceLevel.national => 'National median',
  PriceLevel.mealPrice => 'Price paid',
};

/// True for prices that come from DOSM PriceCatcher.
bool isPriceCatcher(PriceLevel level) => switch (level) {
  PriceLevel.premise ||
  PriceLevel.district ||
  PriceLevel.state ||
  PriceLevel.national => true,
  _ => false,
};

/// FR-COST-4: shown with every PriceCatcher price.
const priceCatcherCredit = 'Source: DOSM PriceCatcher';

/// White rounded card with the design's border and padding.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.children,
    this.dark = false,
    this.accent = false,
    this.gap = 16,
  });
  final List<Widget> children;
  final bool dark;

  /// A bold card in the tab's colour (a gradient), for white text: the
  /// headline card of a page, like Workout's session card.
  final bool accent;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent
            ? null
            : dark
            ? AppColors.dark
            : AppColors.surface,
        gradient: accent ? accentCardGradient(scheme) : null,
        border: dark || accent ? null : Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: children,
      ),
    );
  }
}

/// The fill of a bold card in the tab's colour, for white text. It
/// darkens rather than lightens, so white text stays at 4.5:1 or better.
LinearGradient accentCardGradient(ColorScheme scheme) => LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [scheme.primary, Color.lerp(scheme.primary, Colors.black, 0.22)!],
);

/// A card's title with a small icon chip in the tab's colour:
/// "(◔) Today's Macros". [trailing] sits at the right (an average, a count).
class CardTitle extends StatelessWidget {
  const CardTitle(this.icon, this.text, {super.key, this.trailing});
  final IconData icon;
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 17, color: scheme.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.titleMedium),
        ),
        ?trailing,
      ],
    );
  }
}

/// A tab page: its header on a band tinted in the tab's colour that runs
/// up under the status bar and fades into the background, then [children]
/// with the usual 16 dp margins.
class TabPage extends StatelessWidget {
  const TabPage({
    super.key,
    required this.header,
    required this.children,
    this.shown = true,
  });
  final Widget header;
  final List<Widget> children;

  /// Whether the tab is the one on screen. Tabs are built at start-up, off
  /// screen; rebuilding the content when the tab is shown makes its bars
  /// and rings fill up where you can see them (see [AnimatedFill]).
  final bool shown;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        TabHeaderBand(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 14),
          child: header,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            key: ValueKey(shown),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ],
    );
  }
}

/// The tinted band behind a tab's header: the tab's soft colour at the top,
/// running up under the status bar, fading into the background. [padding]
/// is inside the band, below the status bar; [safeTop] false when the page
/// already sits below it (a pushed screen with a back button).
class TabHeaderBand extends StatelessWidget {
  const TabHeaderBand({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.safeTop = true,
  });
  final Widget child;
  final EdgeInsets padding;
  final bool safeTop;

  @override
  Widget build(BuildContext context) {
    final top = safeTop ? MediaQuery.paddingOf(context).top : 0.0;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Theme.of(context).colorScheme.primaryContainer,
            AppColors.background,
          ],
        ),
      ),
      child: Padding(
        padding: padding + EdgeInsets.only(top: top),
        child: child,
      ),
    );
  }
}

/// The white bar pinned to the bottom with the screen's main button.
class BottomAction extends StatelessWidget {
  const BottomAction({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: FilledButton(onPressed: onPressed, child: Text(label)),
        ),
      ),
    );
  }
}

/// A labelled progress bar: "Protein   128 / 160 g".
class MacroBar extends StatelessWidget {
  const MacroBar({
    super.key,
    required this.label,
    required this.eaten,
    required this.target,
    required this.color,
    this.unit = 'g',
  });
  final String label;
  final num eaten;
  final num target;
  final Color color;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 5,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: text.labelMedium),
            Text(
              '${groupDigits(eaten)} / ${groupDigits(target)} $unit',
              style: text.bodySmall,
            ),
          ],
        ),
        FillBar(
          value: target == 0 ? 0 : (eaten / target).toDouble(),
          color: color,
        ),
      ],
    );
  }
}

/// How long every bar and ring takes to fill.
const fillDuration = Duration(milliseconds: 800);
const fillCurve = Curves.easeOutCubic;

/// Animates a 0–1 fill: up from empty when first shown, then gliding to
/// each new value. Every bar and ring in the app uses it.
class AnimatedFill extends StatelessWidget {
  const AnimatedFill({super.key, required this.value, required this.builder});
  final double value;
  final Widget Function(BuildContext context, double value) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: value.clamp(0, 1).toDouble()),
    duration: fillDuration,
    curve: fillCurve,
    builder: (context, v, _) => builder(context, v),
  );
}

/// A rounded progress bar that fills up (see [AnimatedFill]).
class FillBar extends StatelessWidget {
  const FillBar({
    super.key,
    required this.value,
    required this.color,
    this.height = 8,
  });
  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(height / 2),
    child: AnimatedFill(
      value: value,
      builder: (_, v) => LinearProgressIndicator(
        value: v,
        minHeight: height,
        color: color,
        backgroundColor: AppColors.barTrack,
      ),
    ),
  );
}
