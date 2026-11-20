import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/food_queries.dart';
import '../../domain/nutrition.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../log_food/amount_sheet.dart';
import '../log_food/log_food_screen.dart';

/// One meal of one day: its items and totals (FR-LOG-8, FR-LOG-7).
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

    void toast(String m) => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m)));

    Future<void> edit(MealEntry e) async {
      final food = e.foodId == null ? null : await db.foodById(e.foodId!);
      if (food == null) return;
      final servings = await db.servingsFor(food.id);
      if (!context.mounted) return;
      final amount = await showAmountSheet(
        context,
        food: food,
        servings: servings,
        initialGrams: e.grams,
        initialCooked: e.isCooked,
        action: 'Save',
      );
      if (amount != null) {
        await db.updateEntryAmount(
          e,
          grams: amount.grams,
          cooked: amount.cooked,
        );
      }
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
          title: Text('Delete ${slotName(slot).toLowerCase()}?'),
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
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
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
                    color: AppColors.primary,
                  ),
                  stat(grams(total.carbG), 'carbs'),
                  stat(grams(total.fatG), 'fat'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            entries.isEmpty
                ? 'Nothing logged'
                : '${entries.length} item${entries.length == 1 ? '' : 's'}',
            style: text.labelMedium?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 8),
          if (entries.isNotEmpty)
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppRadii.card),
              ),
              child: Column(
                children: [
                  for (final (i, e) in entries.indexed) ...[
                    if (i > 0) const Divider(),
                    _EntryRow(
                      entry: e,
                      onEdit: () => edit(e),
                      onDuplicate: () async {
                        await db.duplicateEntry(e);
                        toast('Duplicated ${e.name}');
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
            'Nutrition: USDA FoodData Central, or your own labels.',
            style: text.labelSmall,
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => LogFoodScreen(slot: slot, pushed: true),
              ),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Add food'),
          ),
          if (entries.isNotEmpty) ...[
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: saveAsMeal,
              child: const Text('Save as a meal'),
            ),
            TextButton(
              onPressed: deleteAll,
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              child: Text('Delete ${slotName(slot).toLowerCase()}'),
            ),
          ],
        ],
      ),
    );
  }
}

Future<String?> _askName(BuildContext context, String suggestion) {
  final c = TextEditingController(text: suggestion);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Save as a meal'),
      content: TextField(
        controller: c,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Name'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () =>
              Navigator.pop(ctx, c.text.trim().isEmpty ? null : c.text.trim()),
          child: const Text('Save'),
        ),
      ],
    ),
  ).whenComplete(c.dispose);
}

enum _Action { edit, duplicate, delete }

class _EntryRow extends StatelessWidget {
  const _EntryRow({
    required this.entry,
    required this.onEdit,
    required this.onDuplicate,
    required this.onDelete,
  });
  final MealEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onDuplicate;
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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${e.name} · ${grams(e.grams)}${e.isCooked ? ' cooked' : ''}',
                    style: text.titleSmall,
                  ),
                  Text(
                    '${kcal(e.kcal)} · ${grams(e.proteinG)} protein',
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
            PopupMenuButton<_Action>(
              tooltip: 'More for ${e.name}',
              onSelected: (a) => switch (a) {
                _Action.edit => onEdit(),
                _Action.duplicate => onDuplicate(),
                _Action.delete => onDelete(),
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: _Action.edit,
                  child: Text('Change amount'),
                ),
                PopupMenuItem(
                  value: _Action.duplicate,
                  child: Text('Duplicate'),
                ),
                PopupMenuItem(value: _Action.delete, child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
