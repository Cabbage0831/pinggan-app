import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/gemini_key.dart';
import '../../app/haptics.dart';
import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/food_queries.dart';
import '../../data/label_photo_picker.dart';
import '../../data/meal_scan_queries.dart';
import '../../data/meal_scanner.dart';
import '../../data/price_queries.dart';
import '../../data/scan_quota.dart';
import '../../domain/meal_scan.dart';
import '../../domain/nutrition.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../settings/gemini_key_screen.dart';
import 'add_plate_food_screen.dart';

/// Snap Meal (roadmap item 11): photo → Gemini's estimate → the user checks
/// and edits it → saved as a dish. Nothing is saved without the review.
/// Returns what was added, e.g. "Nasi lemak to lunch", or null.
Future<String?> snapMeal(
  BuildContext context,
  WidgetRef ref, {
  required String day,
  required MealSlot slot,
}) async {
  final start = await showModalBottomSheet<({bool camera, String note})>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _StartSheet(),
  );
  if (start == null || !context.mounted) return null;

  Uint8List? photo;
  try {
    photo = await ref.read(mealPhotoPickerProvider).pick(camera: start.camera);
  } on Object catch (e) {
    if (context.mounted) {
      _snack(context, photoPickProblem(e, camera: start.camera));
    }
    return null;
  }
  if (photo == null || !context.mounted) return null;

  final dishes = await ref.read(databaseProvider).myDishes();
  if (!context.mounted) return null;
  final scan = await showDialog<MealScan>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ScanningDialog(
      photo: photo!,
      run: () => ref
          .read(mealScannerProvider)
          .scan(
            photo!,
            note: start.note,
            myDishes: [for (final d in dishes) d.name],
          ),
    ),
  );
  if (scan == null || !context.mounted) return null;

  return Navigator.of(context).push<String>(
    MaterialPageRoute(
      builder: (_) => MealScanReviewScreen(
        scan: scan,
        photo: photo!,
        day: day,
        slot: slot,
        dishes: dishes,
      ),
    ),
  );
}

void _snack(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));

/// Camera or gallery, and an optional note that helps with portions.
class _StartSheet extends ConsumerStatefulWidget {
  const _StartSheet();

  @override
  ConsumerState<_StartSheet> createState() => _StartSheetState();
}

class _StartSheetState extends ConsumerState<_StartSheet> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _go(bool camera) =>
      Navigator.of(context).pop((camera: camera, note: _note.text.trim()));

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final left = ref.watch(scansLeftProvider).value;
    final usedUp = left == 0;
    final leftLine = switch (left) {
      0 => 'Today\'s scans are used up. They reset at midnight.',
      1 => '1 scan left today.',
      final k? when k <= fewScansLeft => '$k scans left today.',
      _ => null,
    };
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Text(
                'Snap Your Meal',
                style: text.titleMedium?.copyWith(fontSize: 18),
              ),
              TextField(
                controller: _note,
                maxLength: 120,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Note (Optional)',
                  hintText: 'e.g. half rice, extra egg, shared with 2',
                ),
              ),
              FilledButton.icon(
                onPressed: usedUp ? null : () => _go(true),
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Take Photo'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: usedUp ? null : () => _go(false),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Choose From Gallery'),
              ),
              Text(
                'Get the whole plate in, from above. The photo is sent to '
                'Google Gemini to estimate the meal, and kept on this phone '
                'with the meal (see Auto-Delete Meal Photos in Settings).',
                style: text.bodySmall,
              ),
              if (leftLine != null)
                Text(
                  leftLine,
                  style: usedUp
                      ? text.bodySmall?.copyWith(fontWeight: FontWeight.w600)
                      : text.bodySmall,
                ),
              if (usedUp) const OwnKeyOffer(),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Looking at your meal…" with Cancel. Pops the scan, or null after an
/// error (shown as a snack bar) or Cancel.
class _ScanningDialog extends ConsumerStatefulWidget {
  const _ScanningDialog({required this.photo, required this.run});

  /// Shown while it works, so you know which photo it's looking at.
  final Uint8List photo;
  final Future<MealScan> Function() run;

  @override
  ConsumerState<_ScanningDialog> createState() => _ScanningDialogState();
}

class _ScanningDialogState extends ConsumerState<_ScanningDialog> {
  bool _done = false;

  @override
  void initState() {
    super.initState();
    () async {
      MealScan? scan;
      String? problem;
      try {
        scan = await widget.run();
      } on MealScanException catch (e) {
        problem = e.message;
      } on Object catch (_) {
        problem = const MealScanException(MealScanFailure.unreadable).message;
      }
      if (!mounted || _done) return;
      _done = true;
      if (scan != null) {
        unawaited(ref.read(hapticsProvider).play(Buzz.scanDone));
      }
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop(scan);
      if (problem != null) {
        messenger.showSnackBar(SnackBar(content: Text(problem)));
      }
    }();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Loaded now, so the buzz at the end knows whether haptics are on.
    ref.watch(hapticsProvider);
    return AlertDialog(
      // 2 px lower than Flutter's centre (4 px more inset on top than the
      // default 24 below), which looked a touch high on the phone.
      insetPadding: const EdgeInsets.fromLTRB(40, 28, 40, 24),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.card),
            child: SizedBox(
              height: 120,
              width: double.infinity,
              child: Image.memory(
                widget.photo,
                fit: BoxFit.cover,
                cacheWidth: 480,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) =>
                    ColoredBox(color: context.colors.background),
              ),
            ),
          ),
          const SizedBox.square(
            dimension: 44,
            child: CircularProgressIndicator(strokeWidth: 4),
          ),
          Text(
            'Looking at your meal…',
            textAlign: TextAlign.center,
            style: text.titleMedium,
          ),
          Text(
            'This can take up to a minute.',
            textAlign: TextAlign.center,
            style: text.bodySmall,
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () {
            _done = true;
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}

enum _Where { ateOut, home }

/// Gemini's estimate, to check and change before saving (M3–M7 in
/// MEAL_SCAN_PLAN.md): dish name or one of your dishes, the items and
/// their weights, eaten out (with the price) or home-cooked, and the meal.
class MealScanReviewScreen extends ConsumerStatefulWidget {
  const MealScanReviewScreen({
    super.key,
    required this.scan,
    required this.photo,
    required this.day,
    required this.slot,
    required this.dishes,
  });

  final MealScan scan;
  final Uint8List photo;
  final String day;
  final MealSlot slot;

  /// The user's dishes eaten out, to save the scan as one of them.
  final List<Food> dishes;

  @override
  ConsumerState<MealScanReviewScreen> createState() =>
      _MealScanReviewScreenState();
}

class _MealScanReviewScreenState extends ConsumerState<MealScanReviewScreen> {
  late final _name = TextEditingController(text: widget.scan.dishName);
  final _price = TextEditingController();
  late List<MealScanItem> _items = [...widget.scan.items];
  late Food? _dish = matchDish(
    widget.scan.dishName,
    widget.dishes,
    (d) => d.name,
  );
  late MealSlot _slot = widget.slot;
  _Where? _where;

  /// "Save to My Dishes" for a new dish: off keeps it out of the lists.
  bool _keepDish = true;
  bool _saving = false;
  String? _problem;

  @override
  void initState() {
    super.initState();
    _fillLastPrice();
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  /// The dish's price from last time, as Ate Out does.
  Future<void> _fillLastPrice() async {
    final dish = _dish;
    if (dish == null) return;
    final book = await ref.read(databaseProvider).loadPriceBook();
    final last = book.quoteFor(dish);
    if (!mounted || last == null || _price.text.isNotEmpty) return;
    _price.text = last.rm.toStringAsFixed(2);
  }

  Future<void> _editItem(int i) async {
    final item = _items[i];
    final food = item.food;
    if (food != null) {
      // One of the user's foods: the same sheet it was added with, so a dish
      // keeps its portions and a cooked weight stays cooked.
      final changed = await askPlateAmount(context, ref, food, current: item);
      if (changed == null || !mounted) return;
      setState(() => _items[i] = changed);
      return;
    }
    final grams = await showDialog<double>(
      context: context,
      builder: (_) => _GramsDialog(item: item),
    );
    if (grams == null || !mounted) return;
    setState(() => _items[i] = item.withGrams(grams));
  }

  /// One of the user's foods, for something Gemini missed.
  Future<void> _addFood() async {
    final item = await pickPlateFood(context);
    if (item == null || !mounted) return;
    setState(() => _items = [..._items, item]);
  }

  Future<void> _save() async {
    final total = totalOfItems(_items);
    final name = (_dish?.name ?? _name.text).trim();
    final priceText = _price.text.trim();
    final price = priceText.isEmpty ? null : double.tryParse(priceText);
    final problem = switch (()) {
      _ when name.isEmpty => 'Give the dish a name.',
      _ when total.kcal <= 0 => 'Keep at least one item.',
      _ when total.kcal > maxDishKcal =>
        'That\'s over ${maxDishKcal.round()} kcal. Check the weights.',
      _ when overfullPlate(total) =>
        'That\'s over ${maxDishMacroG.round()} g of protein, carbs or fat. '
            'Check the weights.',
      _ when _where == null => 'Pick Ate Out or Home-Cooked.',
      _ when _where == _Where.ateOut && priceText.isNotEmpty && price == null =>
        'The price isn\'t a number.',
      _ => null,
    };
    if (problem != null) {
      setState(() => _problem = problem);
      return;
    }
    setState(() {
      _saving = true;
      _problem = null;
    });

    // Used after awaits, when this screen may have closed.
    final providers = ProviderScope.containerOf(context, listen: false);
    // The photo is kept on the phone with the meal (M9). If it can't be
    // written, the meal is still saved, without it.
    String? photo = '${newId()}.jpg';
    try {
      await providers.read(mealPhotoStoreProvider).save(photo, widget.photo);
    } on Object catch (_) {
      photo = null;
    }
    try {
      await providers
          .read(databaseProvider)
          .logScannedMeal(
            day: widget.day,
            slot: _slot,
            name: name,
            plate: total,
            dish: _dish,
            priceRm: _where == _Where.ateOut ? price : null,
            photo: photo,
            keepDish: _keepDish,
          );
    } on Object catch (_) {
      if (photo != null) {
        await providers.read(mealPhotoStoreProvider).delete(photo);
      }
      if (mounted) {
        setState(() {
          _saving = false;
          _problem = 'Couldn\'t save it. Check the numbers and try again.';
        });
      }
      return;
    }
    unawaited(providers.read(hapticsProvider).play(Buzz.foodLogged));
    providers.invalidate(priceBookProvider);
    if (mounted) {
      Navigator.of(context).pop('$name to ${slotName(_slot).toLowerCase()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scan = widget.scan;
    final total = totalOfItems(_items);
    return Scaffold(
      appBar: AppBar(title: const Text('Check Your Meal')),
      bottomNavigationBar: BottomAction(
        label: 'Save Meal',
        onPressed: _saving ? null : _save,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.card),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.memory(
                widget.photo,
                fit: BoxFit.cover,
                // Decode at about screen size, not the photo's full size.
                cacheWidth: 1080,
                errorBuilder: (_, _, _) =>
                    ColoredBox(color: context.colors.background),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _Note(scan: scan),
          const SizedBox(height: 12),
          SectionCard(
            children: [
              const CardTitle(Icons.restaurant, 'Dish'),
              if (widget.dishes.isNotEmpty)
                DropdownButtonFormField<Food?>(
                  initialValue: _dish,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Save As'),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('A New Dish'),
                    ),
                    for (final d in widget.dishes)
                      DropdownMenuItem(
                        value: d,
                        child: Text(d.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: _saving
                      ? null
                      : (d) {
                          setState(() => _dish = d);
                          _fillLastPrice();
                        },
                ),
              if (_dish == null) ...[
                TextField(
                  controller: _name,
                  enabled: !_saving,
                  maxLength: 120,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Dish Name'),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Save to My Dishes', style: text.titleSmall),
                          Text(
                            _keepDish
                                ? 'Log it again later without a photo.'
                                : 'Only this meal is logged; the dish '
                                      'isn\'t kept.',
                            style: text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _keepDish,
                      onChanged: _saving
                          ? null
                          : (v) => setState(() => _keepDish = v),
                    ),
                  ],
                ),
              ] else
                Text(
                  'Today\'s photo is logged as it is; ${_dish!.name} becomes '
                  'the average of all your photos of it.',
                  style: text.bodySmall,
                ),
            ],
          ),
          const SizedBox(height: 12),
          SectionCard(
            children: [
              const CardTitle(Icons.scale_outlined, 'What\'s on the Plate'),
              for (final (i, item) in _items.indexed)
                _ItemRow(
                  item: item,
                  onEdit: _saving ? null : () => _editItem(i),
                  onRemove: _saving
                      ? null
                      : () => setState(() => _items = [..._items]..removeAt(i)),
                ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  onPressed: _saving ? null : _addFood,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Food'),
                ),
              ),
              Text(
                'Tap a food to change its weight. Rice and noodles carry most '
                'of the calories. Add only what\'s on this plate; log drinks '
                'separately.',
                style: text.bodySmall,
              ),
              const Divider(),
              _Totals(total: total),
            ],
          ),
          const SizedBox(height: 12),
          SectionCard(
            children: [
              const CardTitle(Icons.storefront_outlined, 'Where From'),
              SegmentedButton<_Where>(
                segments: const [
                  ButtonSegment(value: _Where.ateOut, label: Text('Ate Out')),
                  ButtonSegment(value: _Where.home, label: Text('Home-Cooked')),
                ],
                emptySelectionAllowed: true,
                showSelectedIcon: false,
                selected: {?_where},
                onSelectionChanged: _saving
                    ? null
                    : (s) => setState(() => _where = s.firstOrNull),
              ),
              if (_where == _Where.ateOut)
                TextField(
                  controller: _price,
                  enabled: !_saving,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Price You Paid (Optional)',
                    prefixText: 'RM ',
                  ),
                ),
              DropdownButtonFormField<MealSlot>(
                initialValue: _slot,
                decoration: const InputDecoration(labelText: 'Meal'),
                items: [
                  for (final s in MealSlot.values)
                    DropdownMenuItem(value: s, child: Text(slotName(s))),
                ],
                onChanged: _saving
                    ? null
                    : (s) => setState(() => _slot = s ?? _slot),
              ),
            ],
          ),
          if (_problem case final p?) ...[
            const SizedBox(height: 12),
            Text(
              p,
              style: text.bodySmall?.copyWith(color: context.colors.danger),
            ),
          ],
          if (_saving) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
          ],
        ],
      ),
    );
  }
}

/// The accuracy note. How sure Gemini was shows as words with an icon,
/// never colour alone (SCAN_REDESIGN_PLAN.md M3, Q4).
class _Note extends ConsumerWidget {
  const _Note({required this.scan});
  final MealScan scan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final colors = context.colors;
    final low = scan.confidence == ScanConfidence.low;
    final (sure, icon) = switch (scan.confidence) {
      ScanConfidence.high => ('Fairly Sure', Icons.check_circle_outline),
      ScanConfidence.medium => ('Rough Guess', Icons.help_outline),
      ScanConfidence.low => ('Hard to Tell', Icons.warning_amber_rounded),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: low ? colors.cautionBg : colors.background,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      icon,
                      size: MediaQuery.textScalerOf(context).scale(18),
                      color: colors.text,
                    ),
                  ),
                  Flexible(
                    child: Text('Estimate · $sure', style: text.titleSmall),
                  ),
                ],
              ),
              // Only with the user's own key, which asks Flash first:
              // shared scans nearly always use the lighter model.
              if (scan.byLiteModel &&
                  ref.watch(geminiKeyProvider).value != null)
                Tooltip(
                  message: _liteNote,
                  child: TagPill(
                    label: 'Lighter Model',
                    icon: Icons.bolt_outlined,
                    semanticsLabel: _liteNote,
                    background: colors.surface,
                    foreground: colors.text,
                  ),
                ),
            ],
          ),
          Text(
            low
                ? 'This photo was hard to read. Check the amounts.'
                : 'A guess from the photo. Portions and oil are hard to see; '
                      'change anything you know better.',
            style: text.bodySmall,
          ),
          if (scan.notes case final n?) Text(n, style: text.bodySmall),
        ],
      ),
    );
  }
}

const _liteNote =
    'Made with the lighter model (Flash is busy or used up for today), so '
    'it may be rougher.';

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.item,
    required this.onEdit,
    required this.onRemove,
  });
  final MealScanItem item;
  final VoidCallback? onEdit;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onEdit,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [item.name, ?item.amountText].join(' · '),
                  style: text.titleSmall,
                ),
                if (item.added || item.grams <= 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        // Its numbers come from your food list, not
                        // Gemini's guess.
                        if (item.added)
                          TagPill(
                            label: 'Added',
                            icon: Icons.playlist_add_check,
                            semanticsLabel: 'Added by you, from your foods',
                            background: scheme.primaryContainer,
                            foreground: scheme.onPrimaryContainer,
                          ),
                        if (item.grams <= 0)
                          TagPill(
                            label: 'No Weight',
                            icon: Icons.scale_outlined,
                            semanticsLabel:
                                'No weight guessed. Tap to add one.',
                            background: context.colors.cautionBg,
                            foreground: context.colors.text,
                          ),
                      ],
                    ),
                  ),
                Text(
                  '${kcal(item.macros.kcal)} · '
                  '${grams(item.macros.proteinG)} protein',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove ${item.name}',
            icon: const Icon(Icons.close),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals({required this.total});
  final Macros total;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget stat(String value, String label, {Color? color}) => Expanded(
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
    );
    return Row(
      children: [
        stat('${total.kcal.round()}', 'kcal', color: context.colors.kcal),
        stat(grams(total.proteinG), 'protein', color: context.colors.protein),
        stat(grams(total.carbG), 'carbs'),
        stat(grams(total.fatG), 'fat'),
      ],
    );
  }
}

class _GramsDialog extends StatefulWidget {
  const _GramsDialog({required this.item});
  final MealScanItem item;

  @override
  State<_GramsDialog> createState() => _GramsDialogState();
}

class _GramsDialogState extends State<_GramsDialog> {
  late final _grams = TextEditingController(
    text: widget.item.grams.round().toString(),
  );

  @override
  void dispose() {
    _grams.dispose();
    super.dispose();
  }

  void _ok() {
    final g = double.tryParse(_grams.text.trim());
    if (g == null || g <= 0 || g > 3000) return;
    Navigator.of(context).pop(g);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.item.name),
    content: widget.item.grams <= 0
        ? const Text(
            'No weight was guessed for this one, so it can\'t be '
            'scaled. Remove it if it\'s wrong.',
          )
        : TextField(
            controller: _grams,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            decoration: const InputDecoration(
              labelText: 'Weight',
              suffixText: 'g',
            ),
            onSubmitted: (_) => _ok(),
          ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      if (widget.item.grams > 0)
        FilledButton(onPressed: _ok, child: const Text('Done')),
    ],
  );
}

/// A meal's photo as a small square, opening full size on tap. Shows
/// nothing when the photo isn't on this phone (auto-deleted, or a backup
/// restored without it).
class MealPhotoThumb extends ConsumerWidget {
  const MealPhotoThumb(this.name, {super.key, this.size = 48});
  final String name;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder(
      future: ref.watch(mealPhotoStoreProvider).file(name),
      builder: (context, snap) {
        final file = snap.data;
        if (file == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(right: 12),
          child: GestureDetector(
            onTap: () => showDialog<void>(
              context: context,
              builder: (_) => Dialog(
                clipBehavior: Clip.antiAlias,
                child: InteractiveViewer(child: Image.file(file)),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                file,
                width: size,
                height: size,
                fit: BoxFit.cover,
                cacheWidth: (size * 3).round(),
                errorBuilder: (_, _, _) => SizedBox.square(dimension: size),
              ),
            ),
          ),
        );
      },
    );
  }
}
