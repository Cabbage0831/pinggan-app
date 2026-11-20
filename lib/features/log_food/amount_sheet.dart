import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../domain/nutrition.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';

typedef Amount = ({double grams, bool cooked});

/// Asks how much of [food] was eaten (FR-LOG-2, 3, 4). Returns null if
/// dismissed.
Future<Amount?> showAmountSheet(
  BuildContext context, {
  required Food food,
  required List<FoodServing> servings,
  double initialGrams = 100,
  bool initialCooked = false,
  String action = 'Add',
}) => showModalBottomSheet<Amount>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: AppColors.surface,
  builder: (_) => _AmountSheet(
    food: food,
    servings: servings,
    initialGrams: initialGrams,
    initialCooked: initialCooked,
    action: action,
  ),
);

class _AmountSheet extends StatefulWidget {
  const _AmountSheet({
    required this.food,
    required this.servings,
    required this.initialGrams,
    required this.initialCooked,
    required this.action,
  });
  final Food food;
  final List<FoodServing> servings;
  final double initialGrams;
  final bool initialCooked;
  final String action;

  @override
  State<_AmountSheet> createState() => _AmountSheetState();
}

class _AmountSheetState extends State<_AmountSheet> {
  late double _grams = widget.initialGrams;
  late bool _cooked =
      widget.initialCooked && widget.food.cookedYieldFactor != null;
  late final _field = TextEditingController(text: _fmt(_grams));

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
    final source = switch (f.source) {
      FoodSource.usda => 'USDA FoodData Central',
      FoodSource.myfcd => 'Malaysian Food Composition Database',
      FoodSource.custom => f.brand == null ? 'My food' : 'My food · ${f.brand}',
    };

    Widget stat(String value, String label, {Color? color}) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: AppColors.background,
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
                  ActionChip(
                    label: Text('${s.name} · ${grams(s.grams)}'),
                    onPressed: () => _set(s.grams),
                  ),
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
                stat(grams(m.proteinG), 'protein', color: AppColors.primary),
                stat(grams(m.carbG), 'carbs'),
                stat(grams(m.fatG), 'fat'),
              ],
            ),
            FilledButton(
              onPressed: _grams > 0
                  ? () =>
                        Navigator.of(context)
                            .pop((grams: _grams, cooked: _cooked))
                  : null,
              child: Text(
                '${widget.action} ${grams(_grams)} · ${kcal(m.kcal)}',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
