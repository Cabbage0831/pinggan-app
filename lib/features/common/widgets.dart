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
    this.gap = 16,
  });
  final List<Widget> children;
  final bool dark;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? AppColors.dark : AppColors.surface,
        border: dark ? null : Border.all(color: AppColors.border),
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
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: target == 0 ? 0 : (eaten / target).clamp(0, 1).toDouble(),
            minHeight: 8,
            color: color,
            backgroundColor: AppColors.barTrack,
          ),
        ),
      ],
    );
  }
}
