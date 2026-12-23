import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/haptics.dart';
import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/food_queries.dart';
import '../../data/price_queries.dart';
import '../../domain/food_value.dart';
import '../../domain/nutrition.dart';
import '../../domain/pricing.dart';
import '../../theme/app_theme.dart';
import '../common/load_state.dart';
import '../common/widgets.dart';
import 'meal_price_sheet.dart';
import 'meal_scan_flow.dart';

/// "Ate out": pick one of your dishes (or estimate a new one), its portion
/// and what you paid, in one sheet (FR-COST-13). Returns what was added,
/// e.g. "Regular Chicken rice", or null.
///
/// "One price for the whole meal" opens the meal price sheet instead.
Future<String?> showAteOutSheet(
  BuildContext context,
  WidgetRef ref, {
  required String day,
  required MealSlot slot,
}) async {
  // The sheet's own route, to wait for its slide-out (see Snap below).
  ModalRoute<Object?>? sheet;
  final result = await showModalBottomSheet<_Result>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.colors.surface,
    builder: (sheetContext) {
      sheet = ModalRoute.of(sheetContext);
      return _AteOutSheet(day: day, slot: slot);
    },
  );
  if (result case _WholeMeal() when context.mounted) {
    await showMealPriceSheet(context, day: day, slot: slot);
  }
  // A new dish from a photo (Snap Meal, item 11).
  if (result case _Snap() when context.mounted) {
    // Let this sheet finish sliding away before the next one slides up:
    // two sheets animating at once dropped frames. `completed` resolves
    // when the slide-out ends, however long it takes (none when motion is
    // reduced); the result above arrives as soon as it starts.
    await sheet?.completed;
    if (!context.mounted) return null;
    return snapMeal(context, ref, day: day, slot: slot);
  }
  return result is _Added ? result.what : null;
}

sealed class _Result {}

class _Added extends _Result {
  _Added(this.what);
  final String what;
}

class _WholeMeal extends _Result {}

class _Snap extends _Result {}

enum _Mode { list, picked, estimate }

class _AteOutSheet extends ConsumerStatefulWidget {
  const _AteOutSheet({required this.day, required this.slot});
  final String day;
  final MealSlot slot;

  @override
  ConsumerState<_AteOutSheet> createState() => _AteOutSheetState();
}

class _AteOutSheetState extends ConsumerState<_AteOutSheet> {
  List<Food>? _dishes;

  /// The dishes or prices couldn't be read.
  bool _loadFailed = false;
  PriceBook _book = PriceBook.empty(clock.now());
  _Mode _mode = _Mode.list;
  Food? _dish;
  double _share = 1;
  String _query = '';
  bool _saving = false;

  final _price = TextEditingController();
  final _name = TextEditingController();
  final _kcal = TextEditingController();
  final _protein = TextEditingController();
  final _carbs = TextEditingController();
  final _fat = TextEditingController();

  AppDatabase get _db => ref.read(databaseProvider);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final List<Food> dishes;
    final PriceBook book;
    try {
      dishes = await _db.myDishes();
      book = await _db.loadPriceBook();
    } on Object {
      if (mounted) setState(() => _loadFailed = true);
      return;
    }
    if (!mounted) return;
    setState(() {
      _dishes = dishes;
      _book = book;
      if (dishes.isEmpty) _mode = _Mode.estimate;
    });
  }

  @override
  void dispose() {
    for (final c in [_price, _name, _kcal, _protein, _carbs, _fat]) {
      c.dispose();
    }
    super.dispose();
  }

  static double? _num(TextEditingController c) =>
      double.tryParse(c.text.trim());

  String get _meal => slotName(widget.slot).toLowerCase();

  /// The price filled in for the picked portion, so it can follow portion
  /// changes until the user types their own.
  String _filledPrice = '';

  void _pick(Food dish) => setState(() {
    _dish = dish;
    _share = 1;
    _mode = _Mode.picked;
    _fillPrice();
  });

  void _setShare(double share) => setState(() {
    final typed = _price.text != _filledPrice;
    _share = share;
    if (!typed) _fillPrice();
  });

  /// What the last price paid for this dish works out to for the chosen
  /// portion: prices are kept per gram, so a Large plate's price is not
  /// what a Regular one costs.
  void _fillPrice() {
    final last = _book.quoteFor(_dish!);
    _filledPrice = last == null
        ? ''
        : roundSen(last.costFor(_share * dishPlateGrams)).toStringAsFixed(2);
    _price.text = _filledPrice;
  }

  void _startEstimate() => setState(() {
    _mode = _Mode.estimate;
    _name.text = _query.trim();
    _price.clear();
  });

  void _backToList() => setState(() {
    _mode = _Mode.list;
    _dish = null;
    _price.clear();
  });

  /// The quick estimate as entered, or the reason it can't be saved.
  ({Macros plate, bool estimated})? _estimate(List<String> problems) {
    final kcal = _num(_kcal);
    final protein = _num(_protein);
    if (kcal == null || protein == null) return null;
    try {
      return estimateDish(
        kcal: kcal,
        proteinG: protein,
        carbG: _num(_carbs),
        fatG: _num(_fat),
      );
    } on ArgumentError catch (e) {
      problems.add(
        kcal <= 0 || kcal > maxDishKcal
            ? 'Calories must be 1 to ${maxDishKcal.round()}.'
            : '${e.message}.',
      );
      return null;
    }
  }

  Future<void> _save({
    required Future<Food> Function() dish,
    required double grams,
    required double price,
    required String what,
  }) async {
    setState(() => _saving = true);
    // Prices change even if the sheet is closed meanwhile.
    final providers = ProviderScope.containerOf(context, listen: false);
    try {
      final food = await dish();
      await _db.logDishEatenOut(
        dish: food,
        day: widget.day,
        slot: widget.slot,
        grams: grams,
        priceRm: price,
      );
      unawaited(ref.read(hapticsProvider).play(Buzz.foodLogged));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    providers.invalidate(priceBookProvider);
    if (mounted) Navigator.of(context).pop(_Added(what));
  }

  @override
  Widget build(BuildContext context) {
    // Loads the Haptics setting before the first buzz.
    ref.watch(hapticsProvider);
    final text = Theme.of(context).textTheme;
    final dishes = _dishes;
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
            if (_loadFailed)
              const LoadFailed('Your dishes')
            else if (dishes == null)
              const Center(child: CircularProgressIndicator())
            else
              ...switch (_mode) {
                _Mode.list => _list(text, dishes),
                _Mode.picked => _picked(text, _dish!),
                _Mode.estimate => _estimateForm(text, dishes.isNotEmpty),
              },
          ],
        ),
      ),
    );
  }

  List<Widget> _list(TextTheme text, List<Food> dishes) {
    final q = _query.trim().toLowerCase();
    final shown = [
      for (final d in dishes)
        if (q.isEmpty || d.name.toLowerCase().contains(q)) d,
    ];
    return [
      Text('What did you have for $_meal?', style: text.bodySmall),
      if (dishes.length > 5)
        TextField(
          decoration: const InputDecoration(
            hintText: 'Search your dishes',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
      ?_snapButton(),
      for (final d in shown)
        _DishRow(dish: d, lastPrice: _book.quoteFor(d), onTap: () => _pick(d)),
      OutlinedButton.icon(
        onPressed: _startEstimate,
        icon: const Icon(Icons.add),
        label: const Text('New Dish: Quick Estimate'),
      ),
      ?_wholeMealLink(),
    ];
  }

  /// "Snap a New One": photo → Gemini's estimate (Snap Meal). Not shown
  /// when the build has no scan Worker.
  Widget? _snapButton() => ref.watch(mealScannerProvider).isAvailable
      ? FilledButton.icon(
          onPressed: () => Navigator.of(context).pop(_Snap()),
          icon: const Icon(Icons.photo_camera_outlined),
          label: const Text('Snap a New One'),
        )
      : null;

  /// Only once the meal has items: a price paid is split across them, so a
  /// price with nothing logged has nowhere to show.
  Widget? _wholeMealLink() {
    final logged =
        (ref.watch(entriesForDayProvider(widget.day)).value ??
                const <MealEntry>[])
            .any((e) => e.slot == widget.slot);
    if (!logged) return null;
    return TextButton(
      onPressed: () => Navigator.of(context).pop(_WholeMeal()),
      child: const Text('Logged it already? One price for the whole meal'),
    );
  }

  List<Widget> _picked(TextTheme text, Food dish) {
    final grams = _share * dishPlateGrams;
    final m = macrosFor(dish, grams: grams);
    final price = _num(_price);
    final portion = dishPortionName(grams);
    final what = '$portion ${dish.name}';
    return [
      Row(
        children: [
          Expanded(child: Text(dish.name, style: text.titleSmall)),
          TextButton(onPressed: _backToList, child: const Text('Change')),
        ],
      ),
      SegmentedButton<double>(
        segments: [
          for (final (name, share) in dishPortions)
            ButtonSegment(value: share, label: Text(name)),
        ],
        selected: {_share},
        showSelectedIcon: false,
        onSelectionChanged: (s) => _setShare(s.single),
      ),
      _Macros(macros: m, estimated: dish.macrosEstimated),
      _PriceField(controller: _price, onChanged: () => setState(() {})),
      FilledButton(
        onPressed: price == null || _saving
            ? null
            : () => _save(
                dish: () async => dish,
                grams: grams,
                price: price,
                what: what,
              ),
        child: Text(
          price == null ? 'Add $portion' : 'Add $portion · ${rm(price)}',
        ),
      ),
    ];
  }

  List<Widget> _estimateForm(TextTheme text, bool hasDishes) {
    final problems = <String>[];
    final est = _estimate(problems);
    final name = _name.text.trim();
    final price = _num(_price);
    final ready = est != null && name.isNotEmpty && price != null;
    void changed(String _) => setState(() {});

    Widget field(TextEditingController c, String label, {String? suffix}) =>
        Expanded(
          child: TextField(
            controller: c,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            decoration: InputDecoration(labelText: label, suffixText: suffix),
            onChanged: changed,
          ),
        );

    return [
      if (!hasDishes) ?_snapButton(),
      Text(
        'A rough guess is fine. Next time it\'s one tap.',
        style: text.bodySmall,
      ),
      TextField(
        controller: _name,
        autofocus: _name.text.isEmpty,
        textCapitalization: TextCapitalization.sentences,
        maxLength: 120,
        decoration: const InputDecoration(
          labelText: 'Dish',
          hintText: 'e.g. Chicken rice, Ah Seng',
          counterText: '',
        ),
        onChanged: changed,
      ),
      _PriceField(controller: _price, onChanged: () => setState(() {})),
      Text('For a Regular Plate', style: text.titleSmall),
      Row(
        spacing: 12,
        children: [
          field(_kcal, 'Calories', suffix: 'kcal'),
          field(_protein, 'Protein', suffix: 'g'),
        ],
      ),
      Row(
        spacing: 12,
        children: [
          field(_carbs, 'Carbs (Optional)', suffix: 'g'),
          field(_fat, 'Fat (Optional)', suffix: 'g'),
        ],
      ),
      if (problems.isNotEmpty)
        Text(
          problems.first,
          style: text.bodySmall?.copyWith(color: context.colors.danger),
        )
      else if (est != null) ...[
        _Macros(macros: est.plate, estimated: est.estimated),
        if (est.estimated)
          Text(
            'Blank carbs or fat are filled in from the calories, as on a '
            'typical hawker plate.',
            style: text.bodySmall,
          ),
      ],
      FilledButton(
        onPressed: !ready || _saving
            ? null
            : () => _save(
                dish: () => _db.addDish(
                  name: name,
                  plate: est.plate,
                  estimated: est.estimated,
                ),
                grams: dishPlateGrams,
                price: price,
                what: 'Regular $name',
              ),
        child: Text(price == null ? 'Add Dish' : 'Add Dish · ${rm(price)}'),
      ),
      if (hasDishes)
        TextButton(
          onPressed: _backToList,
          child: const Text('Back to My Dishes'),
        )
      else
        ?_wholeMealLink(),
    ];
  }
}

class _PriceField extends StatelessWidget {
  const _PriceField({required this.controller, required this.onChanged});
  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
    style: Theme.of(context).textTheme.headlineSmall,
    decoration: const InputDecoration(
      labelText: 'Price You Paid',
      prefixText: 'RM ',
    ),
    onChanged: (_) => onChanged(),
  );
}

/// kcal, protein, carbs and fat in a row; carbs and fat marked "est." when
/// they were filled in.
class _Macros extends StatelessWidget {
  const _Macros({required this.macros, required this.estimated});
  final Macros macros;
  final bool estimated;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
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
    final est = estimated ? ' (est.)' : '';
    return Row(
      spacing: 8,
      children: [
        stat('${macros.kcal.round()}', 'kcal'),
        stat(grams(macros.proteinG), 'protein', color: context.colors.protein),
        stat(grams(macros.carbG), 'carbs$est'),
        stat(grams(macros.fatG), 'fat$est'),
      ],
    );
  }
}

class _DishRow extends StatelessWidget {
  const _DishRow({
    required this.dish,
    required this.lastPrice,
    required this.onTap,
  });
  final Food dish;
  final PriceQuote? lastPrice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final m = macrosFor(dish, grams: dishPlateGrams);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
        decoration: BoxDecoration(
          border: Border.all(color: context.colors.border),
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(dish.name, style: text.titleSmall),
                  Text(
                    [
                      kcal(m.kcal),
                      '${grams(m.proteinG)} protein',
                      if (lastPrice case final p?) 'last ${rm(p.rm)}',
                      if (proteinPerRm(dish, lastPrice) case final v?)
                        '${v.toStringAsFixed(1)} g per RM',
                    ].join(' · '),
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Theme.of(context).colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}
