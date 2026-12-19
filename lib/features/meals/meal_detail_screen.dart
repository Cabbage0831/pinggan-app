import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/food_queries.dart';
import '../../data/price_queries.dart';
import '../../domain/nutrition.dart';
import '../../domain/pricing.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../log_food/amount_sheet.dart';
import '../log_food/log_food_screen.dart';
import '../prices/price_dialogs.dart';
import 'ate_out_sheet.dart';
import 'meal_scan_flow.dart';
import 'meal_price_sheet.dart';
import 'move_sheet.dart';

/// One meal of one day: its items, totals and cost (FR-LOG-7, 8,
/// FR-COST-4, 8, 10, 13).
class MealDetailScreen extends ConsumerWidget {
  const MealDetailScreen({super.key, required this.day, required this.slot});
  final String day;
  final MealSlot slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final db = ref.watch(databaseProvider);
    final entries =
        (ref.watch(entriesForDayProvider(day)).value ?? const <MealEntry>[])
            .where((e) => e.slot == slot)
            .toList();
    final total = totalOf(entries);
    final payment =
        (ref.watch(paymentsBetweenProvider((day, day))).value ??
                const <MealPayment>[])
            .where((p) => p.slot == slot)
            .firstOrNull;
    final spend = spendOf(entries, [?payment]);
    final priced = payment != null || spend.unpriced < entries.length;
    final dishIds = ref.watch(dishIdsProvider).value ?? const <String>{};
    String amountOf(MealEntry e) => dishIds.contains(e.foodId)
        ? dishPortionName(e.grams)
        : '${grams(e.grams)}${e.isCooked ? ' cooked' : ''}';

    // Called after a save: the page may have closed meanwhile.
    void toast(String m) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(m)));
    }

    Future<void> edit(MealEntry e) async {
      final food = e.foodId == null ? null : await db.foodById(e.foodId!);
      if (food == null) return;
      final servings = await db.servingsFor(food.id);
      final book = await db.loadPriceBook();
      if (!context.mounted) return;
      final amount = await showAmountSheet(
        context,
        food: food,
        servings: servings,
        initialGrams: e.grams,
        initialCooked: e.isCooked,
        action: 'Save',
        price: book.quoteFor(food),
        mealPaid: payment != null,
      );
      if (amount != null) {
        await db.updateEntryAmount(
          e,
          grams: amount.grams,
          cooked: amount.cooked,
        );
      }
    }

    Future<void> setPrice(MealEntry e) async {
      final p = await showEntryPriceDialog(
        context,
        itemName: e.name,
        amount: amountOf(e),
        currentRm: e.costRm,
      );
      if (p == null || !context.mounted) return;
      final providers = ProviderScope.containerOf(context, listen: false);
      await db.setEntryPrice(e, priceRm: p.rm, remember: p.remember);
      providers.invalidate(priceBookProvider);
    }

    Future<void> saveAsMeal() async {
      final name = await _askName(context, slotName(slot));
      if (name == null) return;
      await db.saveAsMeal(name, entries);
      toast('Saved "$name". Find it under Saved meals.');
    }

    Future<void> deleteAll() async {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text('Delete ${slotName(slot)}?'),
          content: Text(
            '${entries.length} item${entries.length == 1 ? '' : 's'} will be removed from this day.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              style: TextButton.styleFrom(
                foregroundColor: context.colors.danger,
              ),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
      if (ok != true) return;
      await db.deleteEntries(entries.map((e) => e.id));
      if (context.mounted) Navigator.of(context).pop();
    }

    Widget stat(String value, String label, {Color? color}) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: text.titleMedium?.copyWith(
              fontFamily: AppFonts.display,
              fontSize: 20,
              color: color,
            ),
          ),
          Text(label, style: text.bodySmall?.copyWith(fontSize: 12)),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(slotName(slot)),
            Text(
              DateFormat('EEEE, d MMMM').format(DateTime.parse(day)),
              style: text.bodySmall,
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          SectionCard(
            children: [
              Row(
                children: [
                  stat('${total.kcal.round()}', 'kcal'),
                  stat(
                    grams(total.proteinG),
                    'protein',
                    color: context.colors.protein,
                  ),
                  stat(grams(total.carbG), 'carbs'),
                  stat(priced ? rm(spend.rm) : '–', 'cost'),
                ],
              ),
            ],
          ),
          if (payment != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
              decoration: BoxDecoration(
                color: context.colors.userPriceBg,
                borderRadius: BorderRadius.circular(AppRadii.card),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Ate out · ${rm(payment.priceRm)} paid, shared by calories',
                      style: text.bodyMedium,
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        showMealPriceSheet(context, day: day, slot: slot),
                    child: const Text('Change'),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          Text(
            entries.isEmpty
                ? 'Nothing logged'
                : [
                    '${entries.length} item${entries.length == 1 ? '' : 's'}',
                    if (payment != null)
                      'price paid'
                    else if (spend.unpriced == 0)
                      'all priced'
                    else
                      '${spend.unpriced} without a price',
                  ].join(' · '),
            style: text.labelMedium?.copyWith(color: context.colors.textMuted),
          ),
          const SizedBox(height: 8),
          if (entries.isNotEmpty)
            Container(
              decoration: BoxDecoration(
                color: context.colors.surface,
                border: Border.all(color: context.colors.border),
                borderRadius: BorderRadius.circular(AppRadii.card),
              ),
              child: Column(
                children: [
                  for (final (i, e) in entries.indexed) ...[
                    if (i > 0) const Divider(),
                    _EntryRow(
                      entry: e,
                      amount: amountOf(e),
                      onEdit: () => edit(e),
                      onSetPrice: payment == null ? () => setPrice(e) : null,
                      onDuplicate: () async {
                        await db.duplicateEntry(e);
                        toast('Duplicated ${e.name}');
                      },
                      onMove: () async {
                        final to = await showMoveSheet(
                          context,
                          day: day,
                          slot: slot,
                        );
                        if (to == null) return;
                        await db.moveEntries(
                          [e.id],
                          day: to.day,
                          slot: to.slot,
                        );
                        toast(
                          'Moved ${e.name} to ${slotName(to.slot).toLowerCase()}'
                          '${to.day == day ? '' : ', ${DateFormat('d MMM').format(DateTime.parse(to.day))}'}',
                        );
                      },
                      onDelete: () async {
                        await db.deleteEntries([e.id]);
                        toast('Removed ${e.name}');
                      },
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Prices: DOSM PriceCatcher (CC BY 4.0), or your own. '
            'Nutrition: USDA FoodData Central, SG FoodID (HPB Singapore), or your own labels.',
            style: text.labelSmall,
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    LogFoodScreen(slot: slot, day: day, pushed: true),
              ),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Add Food'),
          ),
          TextButton.icon(
            onPressed: () async {
              final added = await showAteOutSheet(
                context,
                ref,
                day: day,
                slot: slot,
              );
              if (added != null) toast('Added $added');
            },
            icon: const Icon(Icons.storefront_outlined),
            label: const Text('Ate Out? Pick the Dish and Price'),
          ),
          if (entries.isNotEmpty) ...[
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: saveAsMeal,
              child: const Text('Save as a Meal'),
            ),
            TextButton(
              onPressed: deleteAll,
              style: TextButton.styleFrom(
                foregroundColor: context.colors.danger,
              ),
              child: Text('Delete ${slotName(slot)}'),
            ),
          ],
        ],
      ),
    );
  }
}

Future<String?> _askName(BuildContext context, String suggestion) =>
    showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(suggestion: suggestion),
    );

/// Owns its controller, disposed only once the dialog has finished closing
/// (disposing when the Future completes crashes the closing animation).
class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.suggestion});
  final String suggestion;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.suggestion);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Save as a Meal'),
      content: TextField(
        controller: _name,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Name'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            final name = _name.text.trim();
            Navigator.pop(context, name.isEmpty ? null : name);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

enum _Action { edit, price, move, duplicate, delete }

/// Where an entry's saved cost came from (FR-COST-4).
String _costSource(MealEntry e) {
  final level = e.priceLevel;
  if (e.costRm == null || level == null) return 'No price · add one from ⋮';
  final date = e.priceDate == null ? '' : ' · ${shortDate(e.priceDate!)}';
  return switch (level) {
    PriceLevel.mealPrice => 'Share of price paid, by calories',
    PriceLevel.personal => 'Your price$date',
    PriceLevel.receipt => 'Your receipt$date',
    PriceLevel.premise => 'PriceCatcher · your shop$date',
    PriceLevel.nearbyShop => 'PriceCatcher · shop nearest yours$date',
    PriceLevel.district => 'PriceCatcher · district median$date',
    PriceLevel.state => 'PriceCatcher · state median$date',
    PriceLevel.national => 'PriceCatcher · national median$date',
  };
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({
    required this.entry,
    required this.amount,
    required this.onEdit,
    required this.onSetPrice,
    required this.onDuplicate,
    required this.onMove,
    required this.onDelete,
  });
  final MealEntry entry;

  /// "150 g", "150 g cooked" or, for a dish, "Regular".
  final String amount;
  final VoidCallback onEdit;
  final VoidCallback? onSetPrice;
  final VoidCallback onDuplicate;
  final VoidCallback onMove;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final e = entry;
    return InkWell(
      onTap: onEdit,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
        child: Row(
          children: [
            if (e.photo case final photo?) MealPhotoThumb(photo),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${e.name} · $amount', style: text.titleSmall),
                  Text(
                    '${kcal(e.kcal)} · ${grams(e.proteinG)} protein',
                    style: text.bodySmall,
                  ),
                  Text(
                    _costSource(e),
                    style: text.labelSmall?.copyWith(
                      color: e.costRm == null ? context.colors.warning : null,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              e.costRm == null ? '–' : rm(e.costRm!),
              style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            PopupMenuButton<_Action>(
              tooltip: 'More for ${e.name}',
              onSelected: (a) => switch (a) {
                _Action.edit => onEdit(),
                _Action.price => onSetPrice?.call(),
                _Action.move => onMove(),
                _Action.duplicate => onDuplicate(),
                _Action.delete => onDelete(),
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: _Action.edit,
                  child: Text('Change Amount'),
                ),
                if (onSetPrice != null)
                  const PopupMenuItem(
                    value: _Action.price,
                    child: Text('Change Price'),
                  ),
                const PopupMenuItem(
                  value: _Action.move,
                  child: Text('Move To…'),
                ),
                const PopupMenuItem(
                  value: _Action.duplicate,
                  child: Text('Duplicate'),
                ),
                const PopupMenuItem(
                  value: _Action.delete,
                  child: Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
