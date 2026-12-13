import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/food_queries.dart';
import '../../data/price_queries.dart';
import '../../data/queries.dart';
import '../../domain/food_search.dart';
import '../../domain/nutrition.dart';
import '../../domain/pricing.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../meals/ate_out_sheet.dart';
import '../prices/price_dialogs.dart';
import '../shell/home_shell.dart';
import 'add_from_label_screen.dart';
import 'amount_sheet.dart';

enum _Show { all, myFoods, recent, savedMeals }

/// Log food (FR-LOG-1, 2, 5, 7, 11; costs FR-COST-2 to 8, 13). Used as a tab ([pushed] false) and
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
  late _Show _show = widget.myFoods ? _Show.myFoods : _Show.all;
  late Future<List<Object>> _results = _load();

  /// Prices for the rows, loaded with each search.
  PriceBook _book = PriceBook.empty(clock.now());

  AppDatabase get _db => ref.read(databaseProvider);

  /// Where food goes: the day passed in, or today.
  String get _day => widget.day ?? isoDay(clock.now());

  Future<List<Object>> _load() async {
    final q = _search.text;
    _book = await _db.loadPriceBook();
    return switch (_show) {
      _Show.savedMeals => await _db.savedMealsWithItems(query: q),
      _Show.all => _withHeader(await _db.searchFoodsRanked(q)),
      _Show.myFoods => _withHeader(
        await _db.searchFoodsRanked(q, filter: FoodFilter.myFoods),
      ),
      _Show.recent => await _db.searchFoods(q, filter: FoodFilter.recent),
    };
  }

  /// Foods found, under a note when none matched every word (item 15).
  List<Object> _withHeader(FoodSearchResult<Food> r) => [
    if (r.closest && r.matches.isNotEmpty) const _ClosestHeader(),
    ...r.items,
  ];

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
    _reload();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Deleted ${food.name}')));
  }

  void _reload() => setState(() {
    _results = _load();
  });

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Confirms what was added, with a shortcut to the meals on Home.
  void _toast(String message) {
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

  Future<void> _pickFood(Food food) async {
    final day = _day;
    final servings = await _db.servingsFor(food.id);
    final book = await _db.loadPriceBook();
    final paid = await _db.paymentFor(day, _slot) != null;
    if (!mounted) return;
    final amount = await showAmountSheet(
      context,
      food: food,
      servings: servings,
      initialGrams: food.kind == FoodKind.dish
          ? dishPlateGrams
          : servings.isNotEmpty && food.source == FoodSource.custom
          ? servings.first.grams
          : 100,
      price: book.quoteFor(food),
      mealPaid: paid,
      onSetPrice: () => _askPrice(food, book.quoteFor(food)),
    );
    if (amount == null) return;
    await _db.logFood(
      food: food,
      day: day,
      slot: _slot,
      grams: amount.grams,
      cooked: amount.cooked,
    );
    if (!mounted) return;
    _reload();
    final amountLabel = food.kind == FoodKind.dish
        ? dishPortionName(amount.grams)
        : grams(amount.grams);
    _toast(
      'Added $amountLabel ${food.name} to ${slotName(_slot).toLowerCase()}',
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
    if (p == null) return null;
    await _db.setPersonalPrice(food.id, priceRm: p.rm, unitGrams: p.grams);
    ref.invalidate(priceBookProvider);
    return (await _db.loadPriceBook()).quoteFor(food);
  }

  Future<void> _ateOut() async {
    final added = await showAteOutSheet(context, ref, day: _day, slot: _slot);
    if (added == null || !mounted) return;
    _reload();
    _toast('Added $added to ${slotName(_slot).toLowerCase()}');
  }

  Future<void> _pickSavedMeal(SavedMealWithItems meal) async {
    await _db.logSavedMeal(meal, day: _day, slot: _slot);
    _toast('Added ${meal.meal.name} to ${slotName(_slot).toLowerCase()}');
  }

  Future<void> _addFromLabel() async {
    final food = await Navigator.of(
      context,
    ).push<Food>(MaterialPageRoute(builder: (_) => const AddFromLabelScreen()));
    if (food == null) return;
    _reload();
    await _pickFood(food);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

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
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: TextField(
                      controller: _search,
                      textInputAction: TextInputAction.search,
                      decoration: const InputDecoration(
                        hintText: 'Search foods',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (_) => _reload(),
                    ),
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                spacing: 8,
                children: [
                  for (final (s, label) in const [
                    (_Show.all, 'All'),
                    (_Show.myFoods, 'My foods'),
                    (_Show.recent, 'Recent'),
                    (_Show.savedMeals, 'Saved meals'),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: _show == s,
                      showCheckmark: false,
                      onSelected: (_) {
                        _show = s;
                        _reload();
                      },
                    ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder(
                future: _results,
                builder: (context, snap) {
                  final items = snap.data;
                  if (items == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (items.isEmpty) {
                    return _Empty(show: _show, onAddFromLabel: _addFromLabel);
                  }
                  // While searching, a dish may not be on the list: say
                  // where dishes go.
                  final hint =
                      _show == _Show.all && _search.text.trim().isNotEmpty;
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: items.length + (hint ? 1 : 0),
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (_, i) =>
                        switch (i < items.length ? items[i] : null) {
                          null => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              ateOutHint,
                              style: Theme.of(context).textTheme.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          final Food f => _FoodRow(
                            food: f,
                            price: _book.quoteFor(f),
                            onTap: () => _pickFood(f),
                            onDelete: () => _deleteMyFood(f),
                          ),
                          final SavedMealWithItems m => _SavedMealRow(
                            meal: m,
                            onTap: () => _pickSavedMeal(m),
                          ),
                          _ClosestHeader() => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              closestHint,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                          _ => const SizedBox.shrink(),
                        },
                  );
                },
              ),
            ),
            DecoratedBox(
              // Tinted in the tab's colour so it stands out from the list
              // (new users missed it on the plain background).
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                border: Border(top: BorderSide(color: context.colors.border)),
              ),
              // Your dishes, a quick estimate, or Snap a New One (item 11).
              child: TextButton.icon(
                onPressed: _ateOut,
                icon: const Icon(Icons.storefront_outlined),
                label: const Text('Ate Out?'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FoodRow extends StatelessWidget {
  const _FoodRow({
    required this.food,
    required this.price,
    required this.onTap,
    required this.onDelete,
  });
  final Food food;
  final PriceQuote? price;
  final VoidCallback onTap;

  /// Offered only for the user's own foods.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final mine = food.source == FoodSource.custom;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(food.name, style: text.titleSmall),
                    const SizedBox(height: 2),
                    Row(
                      spacing: 6,
                      children: [
                        if (mine)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primaryContainer,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'My food',
                              style: text.labelSmall?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onPrimaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        Flexible(
                          child: Text(
                            food.kind == FoodKind.dish
                                ? [
                                    '${kcal(food.kcal100g * dishPlateGrams / 100)} a plate',
                                    if (price case final p?) 'last ${rm(p.rm)}',
                                  ].join(' · ')
                                : [
                                    if (food.brand != null) food.brand!,
                                    '${food.kcal100g.round()} kcal per 100 g',
                                    if (price case final p?)
                                      '${rm(p.per100g)} / 100 g',
                                  ].join(' · '),
                            style: text.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (mine)
                PopupMenuButton<String>(
                  tooltip: 'More for ${food.name}',
                  onSelected: (_) => onDelete(),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              Icon(
                Icons.add_circle_outline,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SavedMealRow extends StatelessWidget {
  const _SavedMealRow({required this.meal, required this.onTap});
  final SavedMealWithItems meal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final n = meal.items.length;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(meal.meal.name, style: text.titleSmall),
                  Text(
                    '$n item${n == 1 ? '' : 's'} · tap to add all',
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.playlist_add,
              color: Theme.of(context).colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown above the results when no food matched every word (item 15).
const closestHint = 'No food matches every word. Closest matches:';

class _ClosestHeader {
  const _ClosestHeader();
}

/// Prepared dishes aren't on the food list (item 13): they're logged with
/// Ate Out.
const ateOutHint =
    'A dish like nasi lemak or chicken rice? Log it with Ate Out below.';

class _Empty extends StatelessWidget {
  const _Empty({required this.show, required this.onAddFromLabel});
  final _Show show;
  final VoidCallback onAddFromLabel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (title, body) = switch (show) {
      _Show.savedMeals => (
        'No saved meals yet',
        'Open a meal on Home and tap "Save as a Meal".',
      ),
      _Show.recent => ('Nothing logged yet', 'Foods you log show up here.'),
      _ => (
        'No match',
        'Packaged food? Copy its nutrition label.\n$ateOutHint',
      ),
    };
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        spacing: 8,
        children: [
          Text(title, style: text.titleSmall),
          Text(body, style: text.bodySmall, textAlign: TextAlign.center),
          if (show == _Show.all || show == _Show.myFoods)
            OutlinedButton(
              onPressed: onAddFromLabel,
              child: const Text('Add From Label'),
            ),
        ],
      ),
    );
  }
}
