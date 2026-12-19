import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/food_queries.dart';
import '../../data/price_queries.dart';
import '../../domain/food_search.dart';
import '../../domain/food_value.dart';
import '../../domain/nutrition.dart';
import '../../domain/pricing.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';

/// What the picker's chips show.
enum FoodShow { all, myFoods, recent, bestValue, savedMeals }

/// The search box for a [FoodPicker]. It is separate so a screen can place
/// it where it likes, e.g. in Log Food's tinted header band.
class FoodSearchField extends StatelessWidget {
  const FoodSearchField({super.key, required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    textInputAction: TextInputAction.search,
    decoration: const InputDecoration(
      hintText: 'Search foods',
      prefixIcon: Icon(Icons.search),
    ),
  );
}

/// Filter chips and a list of foods to pick from, searched with [search]
/// (Log Food; reused to add foods to a meal-scan review). Each row shows
/// kcal, protein and price, and marks good value for protein.
///
/// The list reloads after every callback finishes, so a food just logged
/// shows up under Recent.
class FoodPicker extends ConsumerStatefulWidget {
  const FoodPicker({
    super.key,
    required this.search,
    required this.onPick,
    this.onQuickAdd,
    this.onPickSavedMeal,
    this.onDelete,
    this.onAddFromLabel,
    this.searchHint,
    this.initialShow = FoodShow.all,
    this.showBestValue = true,
  });

  /// The search text, from a [FoodSearchField].
  final TextEditingController search;

  /// A food row was tapped.
  final Future<void> Function(Food food) onPick;

  /// The row's add button, for a food logged before: log [last] again.
  /// Foods never logged go to [onPick]. Null: the button calls [onPick].
  final Future<void> Function(Food food, LastLog last)? onQuickAdd;

  /// A saved meal was tapped. Null hides the Saved Meals chip.
  final Future<void> Function(SavedMealWithItems meal)? onPickSavedMeal;

  /// Deletes one of the user's own foods. Null hides the row menu.
  final Future<void> Function(Food food)? onDelete;

  /// The empty state's Add From Label button. Null hides it.
  final Future<void> Function()? onAddFromLabel;

  /// Shown under the results while searching All, e.g. where dishes go.
  final String? searchHint;

  final FoodShow initialShow;

  /// Offer the Best Value chip.
  final bool showBestValue;

  @override
  ConsumerState<FoodPicker> createState() => _FoodPickerState();
}

class _FoodPickerState extends ConsumerState<FoodPicker> {
  late FoodShow _show = widget.initialShow;

  /// The list, with the chip it was loaded for: while the next one loads,
  /// the old list stays up and must keep drawing as what it is.
  late Future<(FoodShow, List<Object>)> _results = _listed(_load());

  /// [load], whose error the list shows. Marked as handled now, because a
  /// load that fails before the list draws it (or is replaced first) would
  /// otherwise count as an uncaught error.
  Future<(FoodShow, List<Object>)> _listed(
    Future<(FoodShow, List<Object>)> load,
  ) {
    load.then<void>((_) {}, onError: (Object _) {});
    return load;
  }

  /// Prices and values for the rows. Loaded when the picker opens and
  /// after each callback (a price may have been set), not on every key.
  /// Every list load waits for the newest one, so a chip tapped or a key
  /// typed before prices arrive still lists (and ranks) with them.
  late Future<void> _prices = _loadPrices();
  PriceBook _book = PriceBook.empty(clock.now());
  FoodValues _values = FoodValues.empty;

  AppDatabase get _db => ref.read(databaseProvider);

  @override
  void initState() {
    super.initState();
    widget.search.addListener(_reload);
  }

  @override
  void didUpdateWidget(FoodPicker old) {
    super.didUpdateWidget(old);
    if (old.search != widget.search) {
      old.search.removeListener(_reload);
      widget.search.addListener(_reload);
    }
  }

  @override
  void dispose() {
    widget.search.removeListener(_reload);
    super.dispose();
  }

  Future<void> _loadPrices() async {
    final book = await _db.loadPriceBook();
    final values = await _db.foodValues(book);
    _book = book;
    _values = values;
  }

  Future<(FoodShow, List<Object>)> _load({bool prices = false}) async {
    final show = _show;
    final q = widget.search.text;
    if (prices) _prices = _loadPrices();
    await _prices;
    return (show, await _items(show, q));
  }

  Future<List<Object>> _items(FoodShow show, String q) async {
    return switch (show) {
      FoodShow.savedMeals => await _db.savedMealsWithItems(query: q),
      FoodShow.all => _withHeader(await _db.searchFoodsRanked(q)),
      FoodShow.myFoods => _withHeader(
        await _db.searchFoodsRanked(q, filter: FoodFilter.myFoods),
      ),
      FoodShow.recent => await _db.searchFoods(q, filter: FoodFilter.recent),
      FoodShow.bestValue => await _db.bestValueFoods(_values, query: q),
    };
  }

  /// Foods found, under a note when none matched every word (item 15).
  List<Object> _withHeader(FoodSearchResult<Food> r) => [
    if (r.closest && r.matches.isNotEmpty) const _ClosestHeader(),
    ...r.items,
  ];

  void _reload({bool prices = false}) {
    if (!mounted) return;
    setState(() {
      _results = _listed(_load(prices: prices));
    });
  }

  /// Runs a callback, then shows what changed.
  Future<void> _then(Future<void> Function() action) async {
    await action();
    _reload(prices: true);
  }

  Future<void> _add(Food food) => _then(() async {
    final quick = widget.onQuickAdd;
    final last = quick == null ? null : await _db.lastLogFor(food.id);
    if (quick != null && last != null) {
      await quick(food, last);
    } else {
      await widget.onPick(food);
    }
  });

  @override
  Widget build(BuildContext context) {
    // New prices downloaded while the list is open.
    ref.listen(priceBookProvider, (_, _) => _reload(prices: true));
    final text = Theme.of(context).textTheme;
    final onDelete = widget.onDelete;
    final onSaved = widget.onPickSavedMeal;
    final onLabel = widget.onAddFromLabel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            spacing: 8,
            children: [
              for (final (s, label) in [
                (FoodShow.all, 'All'),
                (FoodShow.myFoods, 'My Foods'),
                (FoodShow.recent, 'Recent'),
                if (widget.showBestValue) (FoodShow.bestValue, 'Best Value'),
                if (onSaved != null) (FoodShow.savedMeals, 'Saved Meals'),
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
              if (snap.hasError) {
                return _LoadFailed(onRetry: () => _reload(prices: true));
              }
              final data = snap.data;
              if (data == null) {
                return const Center(child: CircularProgressIndicator());
              }
              final (show, items) = data;
              if (items.isEmpty) {
                return _Empty(
                  show: show,
                  searchHint: widget.searchHint,
                  onAddFromLabel: onLabel == null ? null : () => _then(onLabel),
                );
              }
              final hint = widget.searchHint;
              final showHint =
                  hint != null &&
                  show == FoodShow.all &&
                  widget.search.text.trim().isNotEmpty;
              final foods = show != FoodShow.savedMeals;
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: items.length + (foods ? 1 : 0) + (showHint ? 1 : 0),
                separatorBuilder: (_, i) =>
                    foods && i == 0 ? const SizedBox.shrink() : const Divider(),
                itemBuilder: (_, index) {
                  // The caption first, then the items, then the hint.
                  final i = foods ? index - 1 : index;
                  if (i < 0) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(perAmountCaption, style: text.labelSmall),
                    );
                  }
                  return switch (i < items.length ? items[i] : null) {
                    null => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        hint ?? '',
                        style: text.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    final Food f => FoodRow(
                      food: f,
                      price: _book.quoteFor(f),
                      goodValue: _values.isGoodValue(f),
                      value: show == FoodShow.bestValue
                          ? _values.valueOf(f)
                          : null,
                      onTap: () => _then(() => widget.onPick(f)),
                      onAdd: () => _add(f),
                      onDelete:
                          onDelete != null && f.source == FoodSource.custom
                          ? () => _then(() => onDelete(f))
                          : null,
                    ),
                    final SavedMealWithItems m => _SavedMealRow(
                      meal: m,
                      onTap: onSaved == null
                          ? null
                          : () => _then(() => onSaved(m)),
                    ),
                    _ClosestHeader() => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(closestHint, style: text.bodySmall),
                    ),
                    _ => const SizedBox.shrink(),
                  };
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

/// The list couldn't be read, e.g. the prices failed to load.
class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Text(
          'Couldn\'t load your foods.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        TextButton(onPressed: onRetry, child: const Text('Try Again')),
      ],
    ),
  );
}

/// Above the food rows: what their numbers are for.
const perAmountCaption = 'Per 100 g · dishes per plate';

/// One food: name, its own-food and good-value pills, and kcal, protein
/// and price per 100 g (per plate for a dish).
class FoodRow extends StatelessWidget {
  const FoodRow({
    super.key,
    required this.food,
    required this.price,
    required this.onTap,
    required this.onAdd,
    this.goodValue = false,
    this.value,
    this.onDelete,
  });
  final Food food;
  final PriceQuote? price;
  final bool goodValue;

  /// Grams of protein per ringgit, shown on the Best Value list.
  final double? value;
  final VoidCallback onTap;

  /// The 48 dp add button.
  final VoidCallback onAdd;

  /// Offered only for the user's own foods.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final onDelete = this.onDelete;
    final dish = food.kind == FoodKind.dish;
    final m = macrosFor(food, grams: dish ? dishPlateGrams : 100);
    final details =
        [
              if (!dish && food.brand != null) food.brand!,
              kcal(m.kcal),
              '${grams(m.proteinG)} protein',
              if (price case final p?)
                dish ? 'last ${rm(p.rm)}' : rm(p.per100g),
              if (value case final v?) '${v.toStringAsFixed(1)} g per RM',
            ]
            // Each part wraps as a whole: never "59.8 g per" then "RM".
            .map((part) => part.replaceAll(' ', '\u00A0'))
            .join(' · ');
    final pills = [
      if (food.source == FoodSource.custom)
        _Pill(
          label: dish ? 'My Dish' : 'My Food',
          background: scheme.primaryContainer,
          foreground: scheme.onPrimaryContainer,
        ),
      if (goodValue)
        _Pill(
          semanticsLabel: 'Good value for protein',
          label: 'Good Value',
          icon: Icons.savings_outlined,
          background: context.colors.brandSoft,
          foreground: context.colors.brandSoftText,
        ),
    ];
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
                  spacing: 2,
                  children: [
                    Text(food.name, style: text.titleSmall),
                    if (pills.isNotEmpty)
                      Wrap(spacing: 6, runSpacing: 4, children: pills),
                    Text(details, style: text.bodySmall),
                  ],
                ),
              ),
              if (onDelete != null)
                PopupMenuButton<String>(
                  tooltip: 'More for ${food.name}',
                  onSelected: (_) => onDelete(),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              IconButton(
                tooltip: 'Add ${food.name}',
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: onAdd,
                icon: Icon(Icons.add_circle_outline, color: scheme.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small label under a food's name. It has text (and maybe an icon), so
/// it never relies on colour alone.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
    this.semanticsLabel,
  });
  final String label;
  final String? semanticsLabel;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: foreground, fontWeight: FontWeight.w600);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 3,
        children: [
          if (icon case final i?)
            ExcludeSemantics(
              child: Icon(
                i,
                size: MediaQuery.textScalerOf(context).scale(13),
                color: foreground,
              ),
            ),
          Text(label, style: style, semanticsLabel: semanticsLabel),
        ],
      ),
    );
  }
}

class _SavedMealRow extends StatelessWidget {
  const _SavedMealRow({required this.meal, required this.onTap});
  final SavedMealWithItems meal;
  final VoidCallback? onTap;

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

class _Empty extends StatelessWidget {
  const _Empty({
    required this.show,
    required this.searchHint,
    required this.onAddFromLabel,
  });
  final FoodShow show;
  final String? searchHint;
  final VoidCallback? onAddFromLabel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final hint = searchHint;
    final (title, body) = switch (show) {
      FoodShow.savedMeals => (
        'No Saved Meals Yet',
        'Open a meal on Home and tap "Save as a Meal".',
      ),
      FoodShow.recent => ('Nothing Logged Yet', 'Foods you log show up here.'),
      FoodShow.bestValue => (
        'No Prices Yet',
        'Foods with a price and plenty of protein show up here, the most '
            'protein per ringgit first.',
      ),
      _ => (
        'No Match',
        ['Packaged food? Copy its nutrition label.', ?hint].join('\n'),
      ),
    };
    final onLabel = onAddFromLabel;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        spacing: 8,
        children: [
          Text(title, style: text.titleSmall),
          Text(body, style: text.bodySmall, textAlign: TextAlign.center),
          if (onLabel != null &&
              (show == FoodShow.all || show == FoodShow.myFoods))
            OutlinedButton(
              onPressed: onLabel,
              child: const Text('Add From Label'),
            ),
        ],
      ),
    );
  }
}
