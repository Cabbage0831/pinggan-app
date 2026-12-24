import 'package:material_ui/material_ui.dart';

import '../../domain/nutrition.dart';
import '../../domain/pricing.dart';
import '../../domain/targets.dart';
import '../../theme/app_theme.dart';
import '../common/count_up.dart';
import '../common/receipt.dart';
import '../common/widgets.dart';

/// The ring's centre while it counts: kcal left, or "+250" once over.
/// Rounds first, so a value just under zero reads "0", not "+0".
String kcalLeftLabel(double kcalLeft) {
  final left = kcalLeft.round();
  return left < 0 ? '+${groupDigits(-left)}' : groupDigits(left);
}

/// Today's hero (redesign item 18, §3): the day as a shop receipt.
/// Calories and macros on top, then below the till's dashed rule what the
/// day cost, how much protein each ringgit bought and the week's budget.
class DayReceipt extends StatelessWidget {
  const DayReceipt({
    super.key,
    required this.eaten,
    required this.targets,
    required this.today,
    required this.week,
    required this.budgetRm,
    required this.isToday,
    this.weekOf,
    this.onAddPrices,
    this.adjustedOn,
    this.onAdjusted,
  });

  final Macros eaten;
  final DayTargets targets;
  final Spend today;
  final Spend week;
  final double? budgetRm;

  /// Today, rather than an earlier day: "left" only makes sense while the
  /// day is still being eaten.
  final bool isToday;

  /// The Monday ('YYYY-MM-DD') of the day's week when it isn't this week,
  /// so the week's spend isn't called "This Week".
  final String? weekOf;

  /// Opens a meal with unpriced foods; null when there's none.
  final VoidCallback? onAddPrices;

  /// The day ('YYYY-MM-DD') of the weekly check-in the target came from;
  /// null for the goal's own. [onAdjusted] opens it.
  final String? adjustedOn;
  final VoidCallback? onAdjusted;

  @override
  Widget build(BuildContext context) {
    final left = targets.kcal - eaten.kcal.round();
    final perRm = today.proteinPerRm;
    final budget = budgetRm;
    return ReceiptCard(
      children: [
        CardTitle(
          Icons.receipt_long_outlined,
          isToday ? 'Today\'s Receipt' : 'Day Receipt',
        ),
        _RingAndTotals(
          ring: _CalorieRing(
            left: left,
            eaten: eaten.kcal,
            target: targets.kcal,
          ),
          totals: [
            ReceiptLine('Eaten', kcal(eaten.kcal)),
            ReceiptLine(switch (targets.kind) {
              DayKind.training => 'Target · Training',
              DayKind.rest => 'Target · Lighter',
              DayKind.flat => 'Target',
            }, kcal(targets.kcal)),
            if (adjustedOn case final date?)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: onAdjusted,
                  child: Text('Adjusted ${shortDate(date)}'),
                ),
              ),
          ],
        ),
        MacroBar(
          label: 'Protein',
          eaten: eaten.proteinG.round(),
          target: targets.proteinG,
          color: context.colors.protein,
          showLeft: isToday,
        ),
        MacroBar(
          label: 'Carbs',
          eaten: eaten.carbG.round(),
          target: targets.carbG,
          color: context.colors.carbs,
          showLeft: isToday,
        ),
        MacroBar(
          label: 'Fat',
          eaten: eaten.fatG.round(),
          target: targets.fatG,
          color: context.colors.fat,
          showLeft: isToday,
        ),
        const DashedRule(),
        ReceiptLine.counting(
          isToday ? 'Spent Today' : 'Spent',
          amount: today.rm,
          format: rm,
          bold: true,
        ),
        if (perRm == null)
          const ReceiptLine(
            'Protein per RM',
            '–',
            semanticsLabel: 'Protein per ringgit, not known yet',
          )
        else
          ReceiptLine.counting(
            'Protein per RM',
            amount: perRm,
            format: (v) => '${v.toStringAsFixed(1)} g',
            semanticsLabel:
                'Protein per ringgit, ${perRm.toStringAsFixed(1)} grams. '
                'Higher is better.',
          ),
        if (today.unpriced > 0)
          _AddPrices(count: today.unpriced, onTap: onAddPrices),
        const DashedRule(),
        ReceiptLine.counting(
          switch (weekOf) {
            final monday? => 'Week of ${shortDate(monday)}',
            null => 'This Week',
          },
          amount: week.rm,
          format: budget != null && budget > 0
              ? (v) => '${rm(v)} of ${rm(budget)}'
              : rm,
        ),
        if (budget != null && budget > 0) ...[
          // Orange from 80% (the FR-COST-12 warning); past the budget it
          // gains stripes and says by how much, like the Week Receipt and
          // Progress: a tracker, not a judge, so never red.
          FillBar(
            value: week.rm / budget,
            color: week.rm >= budget * 0.8
                ? context.colors.warning
                : Theme.of(context).colorScheme.primary,
            striped: week.rm > budget,
          ),
          if (week.rm > budget)
            ReceiptLine.counting(
              'Over Budget',
              amount: week.rm - budget,
              format: rm,
              bold: true,
            ),
        ],
      ],
    );
  }
}

/// The ring beside its totals; under large text (over 1.5x) the totals go
/// under the ring, so neither is squeezed.
class _RingAndTotals extends StatelessWidget {
  const _RingAndTotals({required this.ring, required this.totals});
  final Widget ring;
  final List<Widget> totals;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(1) > 1.5) {
      return Column(spacing: 10, children: [ring, ...totals]);
    }
    return Row(
      children: [
        ring,
        const SizedBox(width: 20),
        Expanded(child: Column(spacing: 10, children: totals)),
      ],
    );
  }
}

/// "2 items have no price. Add Prices", one tap from fixing it.
class _AddPrices extends StatelessWidget {
  const _AddPrices({required this.count, required this.onTap});
  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Icon(Icons.sell_outlined, size: 18, color: context.colors.warning),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '$count item${count == 1 ? ' has' : 's have'} no price, '
                'so ${count == 1 ? 'it isn\'t' : 'they aren\'t'} counted.',
                style: text.bodySmall,
              ),
            ),
            if (onTap != null)
              Text(
                'Add Prices',
                style: text.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CalorieRing extends StatelessWidget {
  const _CalorieRing({
    required this.left,
    required this.eaten,
    required this.target,
  });
  final int left;
  final double eaten;
  final int target;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final over = left < 0;
    return Semantics(
      label: over
          ? '${groupDigits(-left)} calories over your ${groupDigits(target)} target'
          : '${groupDigits(left)} calories left of ${groupDigits(target)}',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 120,
        child: Stack(
          fit: StackFit.expand,
          children: [
            FillRing(
              value: eaten / target,
              color: over ? context.colors.warning : context.colors.kcal,
              striped: over,
            ),
            // Shrinks to stay inside the ring under large text; the
            // screen reader reads the label above instead.
            Padding(
              padding: const EdgeInsets.all(18),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Counts down as food is logged; the label above is
                    // what screen readers hear.
                    CountUp(
                      value: left.toDouble(),
                      format: kcalLeftLabel,
                      style: text.headlineSmall,
                    ),
                    Text(
                      over ? 'kcal Over' : 'kcal left',
                      style: over
                          ? text.bodySmall?.copyWith(
                              color: context.colors.text,
                              fontWeight: FontWeight.w700,
                            )
                          : text.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
