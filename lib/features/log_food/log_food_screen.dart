import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/haptics.dart';
import '../../app/providers.dart';
import '../../data/barcode_queries.dart';
import '../../data/database.dart';
import '../../data/food_queries.dart';
import '../../data/price_queries.dart';
import '../../data/queries.dart';
import '../../domain/nutrition.dart';
import '../../domain/pricing.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../meals/ate_out_sheet.dart';
import '../meals/meal_scan_flow.dart';
import '../prices/price_dialogs.dart';
import '../shell/home_shell.dart';
import 'add_from_label_screen.dart';
import 'amount_sheet.dart';
import 'food_picker.dart';
import 'hide_on_scroll.dart';
import 'new_barcode_sheet.dart';
import 'scan_barcode_screen.dart';

/// Log food (FR-LOG-1, 2, 5, 7, 11, 13; costs FR-COST-2 to 8, 13). Used as a tab ([pushed] false) and
/// as a page opened from Today or Meal detail for one slot.
class LogFoodScreen extends ConsumerStatefulWidget {
  const LogFoodScreen({
    super.key,
    this.slot,
    this.day,
    this.pushed = false,
    this.myFoods = false,
  });
  final MealSlot? slot;

  /// The day food is logged to ('YYYY-MM-DD'); null is today. Earlier
  /// days come from Today's day arrows and their meals.
  final String? day;
  final bool pushed;

  /// Opens on the "My foods" filter (from Settings).
  final bool myFoods;

  @override
  ConsumerState<LogFoodScreen> createState() => _LogFoodScreenState();
}

class _LogFoodScreenState extends ConsumerState<LogFoodScreen> {
  late MealSlot _slot = widget.slot ?? slotForTime(clock.now());
  final _search = TextEditingController();
  final _searchFocus = FocusNode();

  /// The search bar, hidden while the list scrolls down (the filters stay).
  bool _searchShown = true;

  /// On the search bar, for its height (see [shownAfterScroll]'s room).
  final _searchKey = GlobalKey();

  void _showSearch(bool shown) {
    if (shown == _searchShown) return;
    // Hiding it closes the keyboard too, so the list has the room.
    if (!shown) _searchFocus.unfocus();
    setState(() => _searchShown = shown);
  }

  AppDatabase get _db => ref.read(databaseProvider);

  /// A light tap for food logged (not for Undo).
  void _buzz() => unawaited(ref.read(hapticsProvider).play(Buzz.foodLogged));

  /// Where food goes: the day passed in, or today.
  String get _day => widget.day ?? isoDay(clock.now());

  Future<void> _deleteMyFood(Food food) async {
    final ok = await confirmDanger(
      context,
      title: 'Delete ${food.name}?',
      body:
          'It comes off My Foods and your price for it is removed. Meals '
          'already logged with it keep their calories and cost.',
    );
    if (!ok || !mounted) return;
    await _db.deleteMyFood(food.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Deleted ${food.name}')));
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  /// Confirms what was added, with a shortcut to the meals on Home.
  void _toast(String message) {
    // Called after a save: the screen may have closed meanwhile.
    if (!mounted) return;
    final navigator = Navigator.of(context);
    final tabs = ref.read(homeTabProvider.notifier);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$message. See it on Home.'),
          action: SnackBarAction(
            label: 'View on Home',
            onPressed: () {
              // Close any pages opened over the tabs, then show Today.
              navigator.popUntil((r) => r.isFirst);
              tabs.show(HomeTab.today);
            },
          ),
        ),
      );
  }

  Future<void> _pickFood(Food food, {VoidCallback? onWrongFood}) async {
    final day = _day;
    final servings = await _db.servingsFor(food.id);
    final book = await _db.loadPriceBook();
    final paid = await _db.paymentFor(day, _slot) != null;
    if (!mounted) return;
    final amount = await showAmountSheet(
      context,
      food: food,
      servings: servings,
      initialGrams: startGrams(food, servings),
      price: book.quoteFor(food),
      mealPaid: paid,
      onSetPrice: () => _askPrice(food, book.quoteFor(food)),
      onWrongFood: onWrongFood,
    );
    if (amount == null) return;
    await _db.logFood(
      food: food,
      day: day,
      slot: _slot,
      grams: amount.grams,
      cooked: amount.cooked,
    );
    _buzz();
    if (!mounted) return;
    _toast(
      'Added ${_amountLabel(food, amount.grams)} ${food.name} to '
      '${slotName(_slot).toLowerCase()}',
    );
  }

  String _amountLabel(Food food, double g) =>
      food.kind == FoodKind.dish ? dishPortionName(g) : grams(g);

  /// The row's add button: the same amount as last time, with Undo.
  Future<void> _quickAdd(Food food, LastLog last) async {
    final id = await _db.logFood(
      food: food,
      day: _day,
      slot: _slot,
      grams: last.grams,
      cooked: last.cooked,
    );
    _buzz();
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final what = '${_amountLabel(food, last.grams)} ${food.name}';
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Added $what to ${slotName(_slot).toLowerCase()}'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              await _db.deleteEntries([id]);
              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text('Removed $what')));
            },
          ),
        ),
      );
  }

  /// Asks for the user's own price and returns the food's new price.
  Future<PriceQuote?> _askPrice(Food food, PriceQuote? current) async {
    final own = current?.level == PriceLevel.personal ? current : null;
    final servings = await _db.servingsFor(food.id);
    if (!mounted) return null;
    final p = await showPersonalPriceDialog(
      context,
      foodName: food.name,
      currentRm: own?.rm,
      initialGrams:
          own?.unitGrams ??
          (food.source == FoodSource.custom && servings.isNotEmpty
              ? servings.last.grams
              : 1000),
    );
    if (p == null || !mounted) return null;
    final providers = ProviderScope.containerOf(context, listen: false);
    await _db.setPersonalPrice(food.id, priceRm: p.rm, unitGrams: p.grams);
    providers.invalidate(priceBookProvider);
    return (await _db.loadPriceBook()).quoteFor(food);
  }

  Future<void> _ateOut() async {
    final added = await showAteOutSheet(context, ref, day: _day, slot: _slot);
    if (added == null || !mounted) return;
    _toast('Added $added to ${slotName(_slot).toLowerCase()}');
  }

  /// A new dish from a photo (Snap Meal, item 11).
  Future<void> _snapMeal() async {
    final added = await snapMeal(context, ref, day: _day, slot: _slot);
    if (added == null || !mounted) return;
    _toast('Added $added');
  }

  Future<void> _pickSavedMeal(SavedMealWithItems meal) async {
    await _db.logSavedMeal(meal, day: _day, slot: _slot);
    _buzz();
    _toast('Added ${meal.meal.name} to ${slotName(_slot).toLowerCase()}');
  }

  /// Scan a pack (FR-LOG-13): its food opens at the amount sheet. A new
  /// barcode asks which food it is first.
  Future<void> _scanBarcode() async {
    final code = await scanBarcode(context);
    if (code == null || !mounted) return;
    final food = await _db.foodByBarcode(code);
    if (!mounted) return;
    if (food == null) return _setUpBarcode(code);
    var wrong = false;
    await _pickFood(food, onWrongFood: () => wrong = true);
    if (wrong && mounted) await _setUpBarcode(code, current: food);
  }

  /// Gives [code] its food, then goes on to log it.
  Future<void> _setUpBarcode(String code, {Food? current}) async {
    final choice = await showNewBarcodeSheet(context, current: current);
    if (choice == null || !mounted) return;
    switch (choice) {
      case BarcodeChoice.addFromLabel:
        await _addFromLabel(barcode: code);
      case BarcodeChoice.savedFood:
        final food = await Navigator.of(context).push<Food>(
          MaterialPageRoute(builder: (_) => const ChooseFoodScreen()),
        );
        if (food == null || !mounted) return;
        await _db.linkBarcode(code, food.id);
        if (mounted) await _pickFood(food);
    }
  }

  Future<void> _addFromLabel({String? barcode}) async {
    final food = await Navigator.of(context).push<Food>(
      MaterialPageRoute(builder: (_) => AddFromLabelScreen(barcode: barcode)),
    );
    if (food == null || !mounted) return;
    // The label may have come with a price: the list shows it.
    ref.invalidate(priceBookProvider);
    await _pickFood(food);
  }

  @override
  Widget build(BuildContext context) {
    // Loads the Haptics setting before the first buzz.
    ref.watch(hapticsProvider);
    final text = Theme.of(context).textTheme;
    final snap = ref.watch(mealScannerProvider).isAvailable;

    return Scaffold(
      // The band draws under the status bar itself.
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TabHeaderBand(
              padding: const EdgeInsets.fromLTRB(0, 12, 0, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
                    child: Row(
                      children: [
                        if (widget.pushed)
                          const BackButton()
                        else
                          const SizedBox(width: 8),
                        // The title shrinks to fit before anything overflows, e.g.
                        // "Post-workout" or large text settings.
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              children: [
                                Text('Add To:', style: text.titleLarge),
                                const SizedBox(width: 8),
                                PopupMenuButton<MealSlot>(
                                  tooltip: 'Change meal',
                                  initialValue: _slot,
                                  onSelected: (s) => setState(() => _slot = s),
                                  itemBuilder: (_) => [
                                    for (final s in MealSlot.values)
                                      PopupMenuItem(
                                        value: s,
                                        child: Text(slotName(s)),
                                      ),
                                  ],
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          slotName(_slot),
                                          style: text.titleLarge?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                          ),
                                        ),
                                        Icon(
                                          Icons.arrow_drop_down,
                                          size: 20,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        OutlinedButton(
                          // White, to stand out on the tinted band.
                          style: OutlinedButton.styleFrom(
                            backgroundColor: context.colors.surface,
                          ),
                          onPressed: _addFromLabel,
                          child: const Text('From Label'),
                        ),
                      ],
                    ),
                  ),
                  // Adding to an earlier day: say which, so it's not
                  // mistaken for today.
                  if (widget.day case final d? when d != isoDay(clock.now()))
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                      child: Text(
                        'On ${DateFormat('EEEE, d MMMM').format(DateTime.parse(d))}',
                        style: text.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  SlideUpHide(
                    shown: _searchShown,
                    child: Padding(
                      key: _searchKey,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: FoodSearchField(
                        controller: _search,
                        focusNode: _searchFocus,
                        onScanBarcode: _scanBarcode,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: NotificationListener<ScrollMetricsNotification>(
                onNotification: (n) {
                  _showSearch(shownAfterResize(_searchShown, n.metrics));
                  return false;
                },
                child: NotificationListener<ScrollNotification>(
                  onNotification: (n) {
                    _showSearch(
                      shownAfterScroll(
                        _searchShown,
                        n,
                        room: _searchKey.currentContext?.size?.height ?? 0,
                      ),
                    );
                    return false;
                  },
                  child: FoodPicker(
                    search: _search,
                    initialShow: widget.myFoods
                        ? FoodShow.myFoods
                        : FoodShow.all,
                    searchHint: ateOutHint,
                    onPick: _pickFood,
                    onQuickAdd: _quickAdd,
                    onPickSavedMeal: _pickSavedMeal,
                    onDelete: _deleteMyFood,
                    onAddFromLabel: _addFromLabel,
                  ),
                ),
              ),
            ),
            _MealOutBar(onAteOut: _ateOut, onSnapMeal: snap ? _snapMeal : null),
          ],
        ),
      ),
    );
  }
}

/// Prepared dishes aren't on the food list (item 13): they're logged with
/// Ate Out.
const ateOutHint =
    'A dish like nasi lemak or chicken rice? Log it with Ate Out below.';

/// Ate Out and Snap Meal, pinned under the list. Tinted in the tab's colour
/// so it stands out from the list (new users missed it on the plain
/// background).
class _MealOutBar extends StatelessWidget {
  const _MealOutBar({required this.onAteOut, required this.onSnapMeal});
  final VoidCallback onAteOut;

  /// Null when the build has no scan Worker.
  final VoidCallback? onSnapMeal;

  @override
  Widget build(BuildContext context) {
    final onSnap = onSnapMeal;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        border: Border(top: BorderSide(color: context.colors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: TextButton.icon(
                style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: onAteOut,
                icon: const Icon(Icons.storefront_outlined),
                label: const Text('Ate Out'),
              ),
            ),
            if (onSnap != null)
              Expanded(
                child: TextButton.icon(
                  style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                  onPressed: onSnap,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Snap Meal'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
