import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/price_queries.dart';
import '../../domain/pricing.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';

/// "Ate out": the price paid for a meal becomes its cost, split across its
/// items by calories (FR-COST-13, 14).
Future<void> showMealPriceSheet(
  BuildContext context, {
  required String day,
  required MealSlot slot,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: context.colors.surface,
  builder: (_) => _MealPriceSheet(day: day, slot: slot),
);

class _MealPriceSheet extends ConsumerStatefulWidget {
  const _MealPriceSheet({required this.day, required this.slot});
  final String day;
  final MealSlot slot;

  @override
  ConsumerState<_MealPriceSheet> createState() => _MealPriceSheetState();
}

class _MealPriceSheetState extends ConsumerState<_MealPriceSheet> {
  final _field = TextEditingController();
  MealPayment? _payment;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    ref.read(databaseProvider).paymentFor(widget.day, widget.slot).then((p) {
      if (!mounted) return;
      setState(() {
        _payment = p;
        _loaded = true;
        if (p != null) _field.text = p.priceRm.toStringAsFixed(2);
      });
    });
  }

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final db = ref.watch(databaseProvider);
    final entries =
        (ref.watch(entriesForDayProvider(widget.day)).value ??
                const <MealEntry>[])
            .where((e) => e.slot == widget.slot)
            .toList();
    final price = double.tryParse(_field.text.trim());
    final valid = price != null && price >= 0;
    final shares = valid
        ? splitByCalories(price, [for (final e in entries) e.kcal])
        : const <double>[];
    final meal = slotName(widget.slot).toLowerCase();

    Future<void> save() async {
      await db.setMealPrice(widget.day, widget.slot, price!);
      if (context.mounted) Navigator.of(context).pop();
    }

    Future<void> remove() async {
      await db.removeMealPrice(widget.day, widget.slot);
      if (context.mounted) Navigator.of(context).pop();
    }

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
          spacing: 12,
          children: [
            Text('Ate Out', style: text.titleMedium?.copyWith(fontSize: 18)),
            Text(
              'Enter what you paid for $meal, and it becomes the meal\'s cost.',
              style: text.bodySmall,
            ),
            TextField(
              controller: _field,
              autofocus: true,
              enabled: _loaded,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              style: text.headlineSmall,
              decoration: const InputDecoration(
                labelText: 'Price You Paid',
                prefixText: 'RM ',
              ),
              onChanged: (_) => setState(() {}),
            ),
            Text('How the Cost Is Split', style: text.titleSmall),
            Text(
              entries.isEmpty
                  ? 'Add what you ate to $meal and the price is shared across it by calories, so cost per protein still works.'
                  : 'By each item\'s share of the calories, so cost per protein still works.',
              style: text.bodySmall,
            ),
            for (final (i, e) in entries.indexed)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${e.name} · ${kcal(e.kcal)}',
                      style: text.bodyMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    valid ? rm(shares[i]) : '–',
                    style: text.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            FilledButton(
              onPressed: valid && _loaded ? save : null,
              child: Text(
                valid ? 'Save Price Paid · ${rm(price)}' : 'Save Price Paid',
              ),
            ),
            if (_payment != null)
              TextButton(
                onPressed: remove,
                child: const Text('Remove Price Paid, Use Item Prices'),
              ),
          ],
        ),
      ),
    );
  }
}
