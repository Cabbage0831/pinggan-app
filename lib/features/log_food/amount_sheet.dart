import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../domain/nutrition.dart';
import '../../domain/pricing.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';

typedef Amount = ({double grams, bool cooked});

/// Asks how much of [food] was eaten (FR-LOG-2, 3, 4) and shows what it
/// costs (FR-COST-2, 4). Returns null if dismissed.
///
/// [price] is the food's resolved price; [onSetPrice] lets the user enter
/// their own and returns the new price (FR-COST-7, 8). With [mealPaid] the
/// item is costed from the price paid for its meal instead (FR-COST-14).
/// With [showCost] false there's no cost at all (a food added to a snapped
/// meal, whose price is the meal's). [onWrongFood] adds a "Wrong Food?"
/// button that closes the sheet first (a food opened by its barcode).
Future<Amount?> showAmountSheet(
  BuildContext context, {
  required Food food,
  required List<FoodServing> servings,
  double initialGrams = 100,
  bool initialCooked = false,
  String action = 'Add',
  PriceQuote? price,
  Future<PriceQuote?> Function()? onSetPrice,
  bool mealPaid = false,
  bool showCost = true,
  VoidCallback? onWrongFood,
}) => showModalBottomSheet<Amount>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: context.colors.surface,
  builder: (_) => _AmountSheet(
    food: food,
    servings: servings,
    initialGrams: initialGrams,
    initialCooked: initialCooked,
    action: action,
    price: price,
    onSetPrice: onSetPrice,
    mealPaid: mealPaid,
    showCost: showCost,
    onWrongFood: onWrongFood,
  ),
);

class _AmountSheet extends StatefulWidget {
  const _AmountSheet({
    required this.food,
    required this.servings,
    required this.initialGrams,
    required this.initialCooked,
    required this.action,
    this.price,
    this.onSetPrice,
    this.mealPaid = false,
    this.showCost = true,
    this.onWrongFood,
  });
  final Food food;
  final List<FoodServing> servings;
  final double initialGrams;
  final bool initialCooked;
  final String action;
  final PriceQuote? price;
  final Future<PriceQuote?> Function()? onSetPrice;
  final bool mealPaid;
  final bool showCost;
  final VoidCallback? onWrongFood;

  @override
  State<_AmountSheet> createState() => _AmountSheetState();
}

class _AmountSheetState extends State<_AmountSheet> {
  late double _grams = widget.initialGrams;
  late bool _cooked =
      widget.initialCooked && widget.food.cookedYieldFactor != null;
  late final _field = TextEditingController(text: _fmt(_grams));
  late PriceQuote? _price = widget.price;

  Future<void> _setPrice() async {
    final p = await widget.onSetPrice?.call();
    if (p != null && mounted) setState(() => _price = p);
  }

  static String _fmt(double g) =>
      g == g.roundToDouble() ? '${g.round()}' : g.toStringAsFixed(1);

  void _set(double g) => setState(() {
    _grams = g.clamp(0, 5000).toDouble();
    _field.text = _fmt(_grams);
  });

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final f = widget.food;
    final m = macrosFor(f, grams: _grams, cooked: _cooked);
    final raw = rawGrams(
      grams: _grams,
      cooked: _cooked,
      cookedYieldFactor: f.cookedYieldFactor,
    );
    final cost = widget.mealPaid || !widget.showCost
        ? null
        : _price?.costFor(raw);
    final dish = f.kind == FoodKind.dish;
    final source = switch (f.source) {
      FoodSource.usda => 'USDA FoodData Central',
      FoodSource.myfcd => 'Malaysian Food Composition Database',
      FoodSource.sgFoodId => 'SG FoodID, Health Promotion Board Singapore',
      FoodSource.custom when dish =>
        f.macrosEstimated
            ? 'My dish · your estimate, carbs and fat filled in'
            : 'My dish · your estimate',
      FoodSource.custom => f.brand == null ? 'My food' : 'My food · ${f.brand}',
    };

    Widget stat(String value, String label, {Color? color}) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: context.colors.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: text.titleMedium?.copyWith(
                fontFamily: AppFonts.display,
                color: color,
                fontSize: 18,
              ),
            ),
            Text(label, style: text.bodySmall?.copyWith(fontSize: 12)),
          ],
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        f.name,
                        style: text.titleMedium?.copyWith(fontSize: 18),
                      ),
                      Text(
                        source,
                        style: text.bodySmall?.copyWith(fontSize: 12),
                      ),
                      if (widget.onWrongFood case final wrong?)
                        TextButton(
                          style: TextButton.styleFrom(padding: EdgeInsets.zero),
                          onPressed: () {
                            Navigator.of(context).pop();
                            wrong();
                          },
                          child: const Text('Wrong Food?'),
                        ),
                    ],
                  ),
                ),
                if (f.cookedYieldFactor != null)
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('Raw')),
                      ButtonSegment(value: true, label: Text('Cooked')),
                    ],
                    selected: {_cooked},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) =>
                        setState(() => _cooked = s.single),
                  ),
              ],
            ),
            Row(
              children: [
                Text('Amount', style: text.labelLarge?.copyWith(fontSize: 14)),
                const Spacer(),
                IconButton.outlined(
                  tooltip: 'Decrease by 10 grams',
                  onPressed: () => _set(_grams - 10),
                  icon: const Icon(Icons.remove),
                ),
                SizedBox(
                  width: 96,
                  child: TextField(
                    controller: _field,
                    textAlign: TextAlign.center,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                    style: text.headlineSmall,
                    decoration: const InputDecoration(
                      suffixText: 'g',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      filled: false,
                      semanticCounterText: 'grams',
                    ),
                    onChanged: (v) =>
                        setState(() => _grams = double.tryParse(v) ?? 0),
                  ),
                ),
                IconButton.outlined(
                  tooltip: 'Increase by 10 grams',
                  onPressed: () => _set(_grams + 10),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in widget.servings)
                  if (dish)
                    ChoiceChip(
                      label: Text(s.name),
                      selected: (_grams - s.grams).abs() < 1,
                      showCheckmark: false,
                      onSelected: (_) => _set(s.grams),
                    )
                  else
                    ActionChip(
                      label: Text('${s.name} · ${grams(s.grams)}'),
                      onPressed: () => _set(s.grams),
                    ),
                if (!dish)
                  for (final g in const [100.0, 150.0, 200.0, 250.0])
                    ChoiceChip(
                      label: Text(grams(g)),
                      selected: _grams == g,
                      showCheckmark: false,
                      onSelected: (_) => _set(g),
                    ),
              ],
            ),
            if (_cooked)
              Text(
                'Cooked weight. Counted as ${grams(rawGrams(grams: _grams, cooked: true, cookedYieldFactor: f.cookedYieldFactor))} raw.',
                style: text.bodySmall,
              ),
            Row(
              spacing: 8,
              children: [
                stat('${m.kcal.round()}', 'kcal'),
                stat(
                  grams(m.proteinG),
                  'protein',
                  color: context.colors.protein,
                ),
                stat(grams(m.carbG), 'carbs'),
                stat(grams(m.fatG), 'fat'),
              ],
            ),
            if (widget.showCost)
              _CostBox(
                price: _price,
                cost: cost,
                mealPaid: widget.mealPaid,
                onSetPrice: widget.onSetPrice == null ? null : _setPrice,
              ),
            FilledButton(
              onPressed: _grams > 0
                  ? () =>
                        Navigator.of(context)
                            .pop((grams: _grams, cooked: _cooked))
                  : null,
              child: Text(
                [
                  '${widget.action} ${dish ? dishPortionName(_grams) : grams(_grams)}',
                  kcal(m.kcal),
                  if (cost != null) rm(cost),
                ].join(' · '),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The cost of the amount chosen and where its price comes from.
class _CostBox extends StatelessWidget {
  const _CostBox({
    required this.price,
    required this.cost,
    required this.mealPaid,
    required this.onSetPrice,
  });
  final PriceQuote? price;
  final double? cost;
  final bool mealPaid;
  final VoidCallback? onSetPrice;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = price;
    final small = text.bodySmall?.copyWith(fontSize: 12);
    final lines = <Widget>[
      if (mealPaid)
        Text(
          'Part of the price paid for this meal, shared by calories.',
          style: small,
        )
      else if (p == null)
        Text('No price for this food yet.', style: small)
      else ...[
        Text(
          [
            priceLevelName(p.level, area: p.area),
            '${rm(p.rm)} per ${p.unitLabel}',
            if (p.level == PriceLevel.personal)
              'set ${shortDate(p.date)}'
            else
              'price from ${shortDate(p.date)}',
          ].join(' · '),
          style: small,
        ),
        if (isPriceCatcher(p.level))
          Text(
            p.ediblePct < 100
                ? '$priceCatcherCredit. Sold with bones, shells or peel: '
                      'about ${p.ediblePct.round()}% is eaten.'
                : priceCatcherCredit,
            style: small,
          ),
      ],
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 6),
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Row(
            children: [
              Text('Cost', style: text.labelLarge?.copyWith(fontSize: 14)),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  cost == null ? '–' : rm(cost!),
                  style: text.titleMedium?.copyWith(
                    fontFamily: AppFonts.display,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          ...lines,
          if (!mealPaid && onSetPrice != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: onSetPrice,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 0),
                ),
                child: Text(
                  p == null
                      ? 'Add Your Price'
                      : p.level == PriceLevel.personal
                      ? 'Change my price'
                      : 'Use My Own Price',
                ),
              ),
            ),
        ],
      ),
    );
  }
}
