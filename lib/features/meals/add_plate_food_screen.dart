import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/food_queries.dart';
import '../../domain/meal_scan.dart';
import '../../domain/nutrition.dart';
import '../log_food/amount_sheet.dart';
import '../log_food/food_picker.dart';

/// Picks one of the user's foods and its amount to add to a snapped meal
/// (something Gemini missed). Returns the new plate item, or null.
///
/// Nothing is logged here: the item goes back to the review screen and is
/// saved with the rest of the plate.
Future<MealScanItem?> pickPlateFood(BuildContext context) =>
    Navigator.of(context).push<MealScanItem>(
      MaterialPageRoute(builder: (_) => const AddPlateFoodScreen()),
    );

/// Asks how much of [food] is on the plate, in Log Food's amount sheet: S/M/L
/// for a dish, grams (raw or cooked) for anything else. With [current], the
/// sheet starts at that item's amount, to change it. Null if dismissed.
Future<MealScanItem?> askPlateAmount(
  BuildContext context,
  WidgetRef ref,
  Food food, {
  MealScanItem? current,
}) async {
  final servings = await ref.read(databaseProvider).servingsFor(food.id);
  if (!context.mounted) return null;
  // No cost: the meal's price (or none, when home-cooked) covers it.
  final amount = await showAmountSheet(
    context,
    food: food,
    servings: servings,
    initialGrams: current?.grams ?? startGrams(food, servings),
    initialCooked: current?.cooked ?? false,
    action: current == null ? 'Add' : 'Update',
    showCost: false,
  );
  if (amount == null) return null;
  return MealScanItem.fromFood(
    food,
    grams: amount.grams,
    cooked: amount.cooked,
  );
}

class AddPlateFoodScreen extends ConsumerStatefulWidget {
  const AddPlateFoodScreen({super.key});

  @override
  ConsumerState<AddPlateFoodScreen> createState() => _AddPlateFoodState();
}

class _AddPlateFoodState extends ConsumerState<AddPlateFoodScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _pick(Food food) async {
    final item = await askPlateAmount(context, ref, food);
    if (item == null || !mounted) return;
    Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Add Food')),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: FoodSearchField(controller: _search),
        ),
        Expanded(
          // All, My Foods and Recent only. No quick-add, saved meals,
          // delete or Add From Label: this only picks a food for the plate.
          child: FoodPicker(
            search: _search,
            onPick: _pick,
            showBestValue: false,
          ),
        ),
      ],
    ),
  );
}
