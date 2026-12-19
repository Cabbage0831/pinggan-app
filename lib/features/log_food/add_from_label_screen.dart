import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/food_queries.dart';
import '../../data/label_scanner.dart';
import '../../domain/label_scan.dart';
import '../../domain/nutrition.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';

/// Add a packaged food from its nutrition label (FR-LOG-10). Pops with the
/// saved Food. Scan (FR-LOG-12, roadmap item 10) fills the form in from a
/// photo of the label, read by Gemini; it never saves by itself.
class AddFromLabelScreen extends ConsumerStatefulWidget {
  const AddFromLabelScreen({super.key});

  @override
  ConsumerState<AddFromLabelScreen> createState() => _AddFromLabelScreenState();
}

class _AddFromLabelScreenState extends ConsumerState<AddFromLabelScreen> {
  final _form = GlobalKey<FormState>();
  final _c = {
    for (final k in [
      'name',
      'brand',
      'servingName',
      'servingGrams',
      'energy',
      'protein',
      'carb',
      'fat',
      'sugar',
      'fibre',
      'sodium',
      'pack',
      'price',
    ])
      k: TextEditingController(),
  };
  LabelBasis _basis = LabelBasis.perServing;
  bool _kj = false;
  bool _saving = false;

  /// Boxes the last scan filled, with what it put there. A box drops out
  /// once its text is changed, so the "From photo" mark goes.
  final Map<String, String> _fromPhoto = {};
  LabelFormFill? _lastFill;
  bool _filling = false;
  bool _scanning = false;

  /// Bumped to drop a scan's result when it's cancelled.
  int _scanRun = 0;

  @override
  void initState() {
    super.initState();
    for (final MapEntry(:key, value: c) in _c.entries) {
      c.addListener(() {
        if (!_filling && _fromPhoto[key] != null && _fromPhoto[key] != c.text) {
          _fromPhoto.remove(key);
        }
        setState(() {});
      });
    }
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  double? _n(String key) => double.tryParse(_c[key]!.text.trim());
  String? _s(String key) =>
      _c[key]!.text.trim().isEmpty ? null : _c[key]!.text.trim();

  /// Per-100 g values from what's typed so far, or null if incomplete.
  Per100g? get _per100g {
    final energy = _n('energy'),
        p = _n('protein'),
        c = _n('carb'),
        f = _n('fat');
    if (energy == null || p == null || c == null || f == null) return null;
    final serving = _n('servingGrams');
    if (_basis == LabelBasis.perServing && (serving == null || serving <= 0)) {
      return null;
    }
    return labelToPer100g(
      LabelValues(
        energy: energy,
        energyInKj: _kj,
        proteinG: p,
        carbG: c,
        fatG: f,
        sugarG: _n('sugar'),
        fibreG: _n('fibre'),
        sodiumMg: _n('sodium'),
      ),
      basis: _basis,
      servingGrams: serving,
    );
  }

  /// A per-100 g value no real food can have usually means a wrong serving size.
  String? get _implausible {
    final v = _per100g;
    if (v == null) return null;
    final grams = [v.proteinG, v.carbG, v.fatG, v.sugarG ?? 0, v.fibreG ?? 0];
    if (v.kcal > 900 ||
        grams.any((g) => g > 100) ||
        v.proteinG + v.carbG + v.fatG > 100) {
      return 'Per 100 g this comes to over 100 g of nutrients or 900 kcal. Check the serving size and column.';
    }
    if ((v.sodiumMg ?? 0) > maxSodiumMg100g) {
      return 'Per 100 g this comes to over ${maxSodiumMg100g ~/ 1000} g of sodium, more than salt has. Check the sodium is in mg.';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() ||
        _per100g == null ||
        _implausible != null) {
      return;
    }
    setState(() => _saving = true);
    // Per 100 g labels can still give a serving (Q5): kept when its size is.
    final servingGrams = _n('servingGrams');
    final keepServing =
        _basis == LabelBasis.perServing ||
        (servingGrams != null && servingGrams > 0);
    final Food food;
    try {
      food = await ref
          .read(databaseProvider)
          .addLabelFood(
            name: _s('name')!,
            brand: _s('brand'),
            values: _per100g!,
            servingName: keepServing
                ? (_s('servingName') ?? '1 serving')
                : null,
            servingGrams: keepServing ? servingGrams : null,
            packGrams: _n('pack'),
            priceRm: _n('price'),
          );
    } on Object catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        _snack('Couldn\'t save it. Check the numbers and try again.');
      }
      return;
    }
    if (mounted) Navigator.of(context).pop(food);
  }

  /// Scan: camera or gallery, ask before replacing typed boxes (Q6), send
  /// the photo, fill in what was read. The photo isn't kept.
  Future<void> _scan() async {
    final text = Theme.of(context).textTheme;
    final camera = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take Photo'),
              onTap: () => Navigator.of(context).pop(true),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose From Gallery'),
              onTap: () => Navigator.of(context).pop(false),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Text(
                'Get the whole nutrition panel in, flat and without glare. '
                'The photo is sent to Google Gemini to read the label, then '
                'thrown away.',
                style: text.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
    if (camera == null || !mounted) return;

    final typed = _c.entries.any(
      (e) => e.key != 'price' && e.value.text.trim().isNotEmpty,
    );
    if (typed) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Replace What You Typed?'),
          content: const Text(
            'Some boxes are already filled in. The scan will replace them '
            'with what it reads from the photo.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Replace'),
            ),
          ],
        ),
      );
      if (replace != true || !mounted) return;
    }

    Object? pickError;
    final photo = await ref
        .read(labelPhotoPickerProvider)
        .pick(camera: camera)
        .catchError((Object e) {
          pickError = e;
          return null;
        });
    if (!mounted) return;
    if (pickError != null) {
      _snack('Couldn\'t open the ${camera ? 'camera' : 'gallery'}.');
      return;
    }
    if (photo == null) return;

    final run = ++_scanRun;
    setState(() => _scanning = true);
    try {
      final scan = await ref.read(labelScannerProvider).scan(photo);
      if (!mounted || run != _scanRun) return;
      _apply(labelScanToForm(scan));
    } on LabelScanException catch (e) {
      if (mounted && run == _scanRun) _snack(e.message);
    } finally {
      if (mounted && run == _scanRun) setState(() => _scanning = false);
    }
  }

  void _cancelScan() => setState(() {
    _scanRun++;
    _scanning = false;
  });

  void _apply(LabelFormFill fill) {
    _filling = true;
    for (final MapEntry(:key, :value) in fill.fields.entries) {
      _c[key]?.text = value;
    }
    _filling = false;
    setState(() {
      _basis = fill.basis;
      _kj = fill.energyInKj;
      _fromPhoto
        ..clear()
        ..addAll(fill.fields);
      _lastFill = fill;
    });
  }

  void _snack(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final perServing = _basis == LabelBasis.perServing;
    final v = _per100g;
    final pack = _n('pack'), price = _n('price');

    return Scaffold(
      // As on Log Food: the header sits on the tab's tinted band, which
      // draws under the status bar itself.
      body: SafeArea(
        top: false,
        bottom: false,
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TabHeaderBand(
                padding: const EdgeInsets.fromLTRB(8, 12, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 6,
                  children: [
                    Row(
                      children: [
                        const BackButton(),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Add From Label',
                              style: text.titleLarge,
                            ),
                          ),
                        ),
                        // Hidden when the build has no scan Worker.
                        if (ref.watch(labelScannerProvider).isAvailable)
                          OutlinedButton.icon(
                            // White, to stand out on the tinted band.
                            style: OutlinedButton.styleFrom(
                              backgroundColor: context.colors.surface,
                            ),
                            onPressed: _scanning || _saving ? null : _scan,
                            icon: const Icon(
                              Icons.document_scanner_outlined,
                              size: 18,
                            ),
                            label: const Text('Scan'),
                          ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Text(
                        'Copy the nutrition panel from the pack. The food is '
                        'saved to My Foods on this phone.',
                        style: text.bodySmall,
                      ),
                    ),
                    if (_scanning)
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Row(
                          spacing: 10,
                          children: [
                            const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            Expanded(
                              child: Text(
                                'Reading the label…',
                                style: text.bodySmall,
                              ),
                            ),
                            TextButton(
                              onPressed: _cancelScan,
                              child: const Text('Cancel'),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  children: [
                    if (_lastFill case final fill?) ...[
                      SectionCard(
                        gap: 4,
                        children: [
                          const CardTitle(
                            Icons.document_scanner_outlined,
                            'Filled In From the Photo',
                          ),
                          Text(
                            'Check each number against the pack before '
                            'saving.',
                            style: text.bodySmall,
                          ),
                          if (fill.unreadable.isNotEmpty)
                            Text(
                              'Couldn\'t read: ${fill.unreadable.join(', ')}.',
                              style: text.bodySmall,
                            ),
                          if (fill.inMl)
                            Text(
                              'This label is in ml. Pinggan counts 1 ml as '
                              '1 g.',
                              style: text.bodySmall,
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                    SectionCard(
                      gap: 14,
                      children: [
                        const CardTitle(Icons.restaurant, 'Food'),
                        _field(
                          'Name',
                          'name',
                          number: false,
                          required: true,
                          maxLength: maxFoodNameLength,
                        ),
                        _field(
                          'Brand (Optional)',
                          'brand',
                          number: false,
                          maxLength: maxBrandLength,
                          hint: 'Who makes it',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SectionCard(
                      gap: 12,
                      children: [
                        // The icon shows the column picked: weighed per
                        // 100 g, or a serving of food.
                        if (perServing)
                          CardTitle.glyph(
                            (color, size) =>
                                SteamingPlateIcon(color: color, size: size),
                            'Label Column',
                          )
                        else
                          CardTitle.glyph(
                            (color, size) =>
                                KitchenScaleIcon(color: color, size: size),
                            'Label Column',
                          ),
                        Text(
                          'Which column of the panel are you copying?',
                          style: text.bodySmall,
                        ),
                        _chips<LabelBasis>(
                          {
                            LabelBasis.per100g: 'Per 100 g',
                            LabelBasis.perServing: 'Per Serving',
                          },
                          _basis,
                          (b) => setState(() => _basis = b),
                        ),
                        // Per 100 g labels can still name a serving: kept
                        // as a quick amount when its size is given.
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10,
                          children: [
                            Expanded(
                              child: _field(
                                'Serving Name',
                                'servingName',
                                number: false,
                                maxLength: maxServingNameLength,
                                hint: '1 slice',
                              ),
                            ),
                            Expanded(
                              child: _field(
                                perServing
                                    ? 'Serving Size'
                                    : 'Serving Size (Optional)',
                                'servingGrams',
                                unit: 'g',
                                required: perServing,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SectionCard(
                      gap: 14,
                      children: [
                        CardTitle(
                          Icons.donut_large,
                          perServing ? 'Per Serving' : 'Per 100 g',
                        ),
                        Row(
                          spacing: 10,
                          children: [
                            Expanded(
                              child: _field('Energy', 'energy', required: true),
                            ),
                            _chips<bool>(
                              {false: 'kcal', true: 'kJ'},
                              _kj,
                              (k) => setState(() => _kj = k),
                            ),
                          ],
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10,
                          children: [
                            Expanded(
                              child: _field(
                                'Protein',
                                'protein',
                                unit: 'g',
                                required: true,
                              ),
                            ),
                            Expanded(
                              child: _field(
                                'Carbs',
                                'carb',
                                unit: 'g',
                                required: true,
                              ),
                            ),
                            Expanded(
                              child: _field(
                                'Fat',
                                'fat',
                                unit: 'g',
                                required: true,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Also on the Label (Optional)',
                          style: text.labelMedium,
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10,
                          children: [
                            Expanded(
                              child: _field('Sugar', 'sugar', unit: 'g'),
                            ),
                            Expanded(
                              child: _field('Fibre', 'fibre', unit: 'g'),
                            ),
                            Expanded(
                              child: _field('Sodium', 'sodium', unit: 'mg'),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SectionCard(
                      gap: 12,
                      children: [
                        const CardTitle(
                          Icons.payments_outlined,
                          'Price (Optional)',
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10,
                          children: [
                            Expanded(
                              child: _field(
                                'Pack Size',
                                'pack',
                                unit: 'g',
                                pairedWith: 'price',
                              ),
                            ),
                            Expanded(
                              child: _field(
                                'Price Paid',
                                'price',
                                prefix: 'RM ',
                                pairedWith: 'pack',
                              ),
                            ),
                          ],
                        ),
                        if (pack != null && price != null && pack > 0)
                          Text(
                            'RM ${pricePer100g(packGrams: pack, priceRm: price).toStringAsFixed(2)} per 100 g · '
                            'saved as your price for this food',
                            style: text.bodySmall,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_implausible case final problem?)
                      Text(
                        problem,
                        style: text.bodyMedium?.copyWith(
                          color: context.colors.danger,
                        ),
                      )
                    else if (v != null)
                      // The result, in the tab's colour like Workout's
                      // session card.
                      SectionCard(
                        accent: true,
                        gap: 4,
                        children: [
                          Text(
                            'Saved per 100 g',
                            style: text.bodySmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            kcal(v.kcal),
                            style: text.headlineSmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Protein ${grams(v.proteinG)} · Carbs ${grams(v.carbG)} · Fat ${grams(v.fatG)}',
                            style: text.bodySmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomAction(
        label: 'Save to My Foods',
        onPressed: _saving ? null : _save,
      ),
    );
  }

  /// A single choice as chips, like Log Food's filter chips.
  Widget _chips<T>(Map<T, String> options, T selected, ValueChanged<T> pick) =>
      Wrap(
        spacing: 8,
        children: [
          for (final MapEntry(key: value, value: label) in options.entries)
            ChoiceChip(
              label: Text(label),
              selected: value == selected,
              showCheckmark: false,
              onSelected: (_) => pick(value),
            ),
        ],
      );

  Widget _field(
    String label,
    String key, {
    bool number = true,
    bool required = false,
    String? unit,
    String? prefix,
    String? hint,
    String? pairedWith,
    int? maxLength,
  }) {
    return TextFormField(
      controller: _c[key],
      inputFormatters: [
        if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
      ],
      keyboardType: number
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      textCapitalization: number
          ? TextCapitalization.none
          : TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: label,
        suffixText: unit,
        prefixText: prefix,
        hintText: hint,
        helperText: _fromPhoto.containsKey(key) ? 'From photo' : null,
      ),
      validator: (raw) {
        final v = raw?.trim() ?? '';
        if (v.isEmpty) {
          if (required) return 'Needed';
          if (pairedWith != null && _s(pairedWith) != null) {
            return 'Needed with ${pairedWith == 'pack' ? 'pack size' : 'price'}';
          }
          return null;
        }
        // A scan fills boxes without the length limit, so check it too.
        if (maxLength != null && v.length > maxLength) {
          return 'Up to $maxLength characters';
        }
        if (!number) return null;
        final n = double.tryParse(v);
        if (n == null || n < 0) return 'Enter a number';
        if ((key == 'servingGrams' || key == 'pack') && n == 0) {
          return 'Above 0';
        }
        return null;
      },
    );
  }
}
