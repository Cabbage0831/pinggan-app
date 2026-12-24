import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/haptics.dart';
import '../../app/providers.dart';
import '../../data/barcode_queries.dart';
import '../../data/database.dart';
import '../../data/food_queries.dart';
import '../../data/label_photo_picker.dart';
import '../../data/label_scanner.dart';
import '../../data/scan_quota.dart';
import '../../domain/label_scan.dart';
import '../../domain/nutrition.dart';
import '../../theme/app_theme.dart';
import '../common/skeleton.dart';
import '../common/widgets.dart';
import '../settings/gemini_key_screen.dart';
import 'scan_barcode_screen.dart';

/// Add a packaged food from its nutrition label (FR-LOG-10). Pops with the
/// saved Food. Scan (FR-LOG-12, roadmap item 10) fills the form in from a
/// photo of the label, read by Gemini; it never saves by itself. The scan
/// card comes first, since most people will scan (SCAN_REDESIGN_PLAN.md).
class AddFromLabelScreen extends ConsumerStatefulWidget {
  const AddFromLabelScreen({super.key, this.barcode});

  /// The pack's barcode, when it was scanned first (FR-LOG-13).
  final String? barcode;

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

  /// The pack's barcode, saved with the food so a scan opens it.
  late String? _barcode = widget.barcode;

  /// Another food [_barcode] opens now: saving moves it here.
  Food? _barcodeOwner;

  /// Boxes the last scan filled, with what it put there. A box drops out
  /// once its text is changed, so the "From photo" mark goes.
  final Map<String, String> _fromPhoto = {};

  /// Boxes the form needs that the last scan couldn't fill: marked "Not
  /// Read" until something is typed in.
  Set<String> _notRead = {};
  LabelFormFill? _lastFill;
  bool _filling = false;
  bool _scanning = false;

  /// Bumped to drop a scan's result when it's cancelled.
  int _scanRun = 0;

  @override
  void initState() {
    super.initState();
    if (widget.barcode case final code?) unawaited(_findOwner(code));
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
            barcode: _barcode,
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

  Future<void> _scanPackBarcode() async {
    final code = await scanBarcode(context);
    if (code == null || !mounted) return;
    setState(() {
      _barcode = code;
      _barcodeOwner = null;
    });
    await _findOwner(code);
  }

  /// Looks up which food [code] opens now.
  Future<void> _findOwner(String code) async {
    final owner = await ref.read(databaseProvider).foodByBarcode(code);
    // Removed, or another one scanned, meanwhile.
    if (!mounted || _barcode != code) return;
    setState(() => _barcodeOwner = owner);
  }

  /// Scan: ask before replacing typed boxes (Q6), take or pick the photo,
  /// send it, fill in what was read. The photo isn't kept.
  Future<void> _scan({required bool camera}) async {
    // Pack size and price aren't on labels, so a scan never replaces them.
    final typed = _c.entries.any(
      (e) =>
          e.key != 'pack' && e.key != 'price' && e.value.text.trim().isNotEmpty,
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
      _snack(photoPickProblem(pickError!, camera: camera));
      return;
    }
    if (photo == null) return;

    final run = ++_scanRun;
    setState(() => _scanning = true);
    try {
      final scan = await ref.read(labelScannerProvider).scan(photo);
      if (!mounted || run != _scanRun) return;
      _apply(labelScanToForm(scan));
      // Not awaited: the buzz mustn't hold up the form.
      unawaited(ref.read(hapticsProvider).play(Buzz.scanDone));
    } on LabelScanException catch (e) {
      if (mounted && run == _scanRun) _snack(e.message);
    } finally {
      if (mounted) {
        // Booked, or given back after a failure: count again either way.
        ref.invalidate(scansLeftProvider);
        if (run == _scanRun) setState(() => _scanning = false);
      }
    }
  }

  void _cancelScan() => setState(() {
    _scanRun++;
    _scanning = false;
  });

  void _apply(LabelFormFill fill) {
    _filling = true;
    for (final key in staleScanBoxes(_fromPhoto, fill)) {
      _c[key]?.clear();
    }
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
      _notRead = missingAfterScan(fill);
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
    final canScan = ref.watch(labelScannerProvider).isAvailable;
    // Loaded now, so the first buzz knows whether haptics are on.
    ref.watch(hapticsProvider);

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
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  children: [
                    // Hidden when the build has no scan Worker.
                    if (canScan) ...[
                      _ScanCard(
                        left: ref.watch(scansLeftProvider),
                        scanning: _scanning,
                        fill: _lastFill,
                        onScan: _saving
                            ? null
                            : (camera) => _scan(camera: camera),
                        onCancel: _cancelScan,
                      ),
                      if (_lastFill == null && !_scanning)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            'Or type it in below',
                            textAlign: TextAlign.center,
                            style: text.labelMedium,
                          ),
                        )
                      else
                        const SizedBox(height: 12),
                    ],
                    if (_scanning) ...[
                      // The boxes the scan will fill, as placeholders, so
                      // nothing is typed only to be replaced. Price stays:
                      // no label shows it.
                      for (final (i, rows) in const [2, 2, 4].indexed) ...[
                        if (i > 0) const SizedBox(height: 12),
                        SkeletonCard(
                          semanticsLabel: 'Reading the label',
                          rows: rows,
                        ),
                      ],
                    ] else ...[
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
                                child: _field(
                                  'Energy',
                                  'energy',
                                  required: true,
                                ),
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
                    ],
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
                    _BarcodeCard(
                      barcode: _barcode,
                      owner: _barcodeOwner,
                      onScan: _saving ? null : _scanPackBarcode,
                      onRemove: () => setState(() {
                        _barcode = null;
                        _barcodeOwner = null;
                      }),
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
                            'Saved Per 100 g',
                            style: text.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryFixed,
                            ),
                          ),
                          Text(
                            kcal(v.kcal),
                            style: text.headlineSmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryFixed,
                            ),
                          ),
                          Text(
                            'Protein ${grams(v.proteinG)} · Carbs ${grams(v.carbG)} · Fat ${grams(v.fatG)}',
                            style: text.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryFixed,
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
        onPressed: _saving || _scanning ? null : _save,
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

  /// "From Photo" on a box the scan filled, "Not Read" on a needed box it
  /// couldn't. Both go once the box is changed.
  Widget? _scanMark(String key) {
    final colors = context.colors;
    // Three boxes to a row are too narrow for words: icon only there.
    final narrow = const {
      'protein',
      'carb',
      'fat',
      'sugar',
      'fibre',
      'sodium',
    }.contains(key);
    if (_fromPhoto.containsKey(key)) {
      return TagPill(
        label: 'From Photo',
        icon: Icons.photo_camera_outlined,
        semanticsLabel: 'Filled in from the photo. Check it against the pack.',
        iconOnly: narrow,
        background: colors.brandSoft,
        foreground: colors.brandSoftText,
      );
    }
    if (_notRead.contains(key) && _c[key]!.text.trim().isEmpty) {
      return TagPill(
        label: 'Not Read',
        icon: Icons.help_outline,
        semanticsLabel: 'Not read from the photo. Type it in from the pack.',
        iconOnly: narrow,
        background: colors.cautionBg,
        foreground: colors.text,
      );
    }
    return null;
  }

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
        helper: _scanMark(key),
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

/// The pack's barcode: scan it here and the next scan on Log Food opens the
/// food (FR-LOG-13).
class _BarcodeCard extends StatelessWidget {
  const _BarcodeCard({
    required this.barcode,
    required this.owner,
    required this.onScan,
    required this.onRemove,
  });
  final String? barcode;
  final Food? owner;

  /// Null while saving.
  final VoidCallback? onScan;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final code = barcode;
    return SectionCard(
      gap: 8,
      children: [
        const CardTitle(barcodeIcon, 'Barcode (Optional)'),
        if (code == null) ...[
          Text(
            'Save it with the food, and next time scan the pack on Log Food '
            'to log it. Works offline.',
            style: text.bodySmall,
          ),
          OutlinedButton(onPressed: onScan, child: const Text('Scan Barcode')),
        ] else ...[
          Row(
            children: [
              Expanded(child: Text(code, style: text.titleSmall)),
              TextButton(
                onPressed: onScan == null ? null : onRemove,
                child: const Text('Remove'),
              ),
            ],
          ),
          Text(
            owner == null
                ? 'Scan the pack on Log Food next time to log it.'
                : 'It opens ${owner!.name} now. Saving moves it to this food.',
            style: text.bodySmall,
          ),
        ],
      ],
    );
  }
}

/// The first card when scanning is set up: Take Photo and Choose From
/// Gallery, then "Reading the label…" with Cancel, then what the scan
/// filled in, with Scan Again. Shows the scans left only when few are.
class _ScanCard extends StatelessWidget {
  const _ScanCard({
    required this.left,
    required this.scanning,
    required this.fill,
    required this.onScan,
    required this.onCancel,
  });

  final AsyncValue<int?> left;
  final bool scanning;
  final LabelFormFill? fill;

  /// Null while saving.
  final void Function(bool camera)? onScan;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final n = left.value;
    final usedUp = n == 0;
    final scan = usedUp ? null : onScan;
    const tall = Size.fromHeight(48);

    if (scanning) {
      return SectionCard(
        gap: 4,
        children: [
          const CardTitle(Icons.document_scanner_outlined, 'Scan the Label'),
          Row(
            spacing: 10,
            children: [
              const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              Expanded(
                child: Text('Reading the label…', style: text.bodyMedium),
              ),
              TextButton(onPressed: onCancel, child: const Text('Cancel')),
            ],
          ),
        ],
      );
    }

    final leftLine = switch (n) {
      0 => 'Today\'s scans are used up. They reset at midnight.',
      1 => '1 scan left today.',
      final k? when k <= fewScansLeft => '$k scans left today.',
      _ => null,
    };

    if (fill case final f?) {
      return SectionCard(
        gap: 4,
        children: [
          const CardTitle(
            Icons.document_scanner_outlined,
            'Filled In From the Photo',
          ),
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(
                  text: 'Check each number against the pack before saving. ',
                ),
                _inlineIcon(context, Icons.photo_camera_outlined),
                const TextSpan(text: ' came from the photo, '),
                _inlineIcon(context, Icons.help_outline),
                const TextSpan(text: ' couldn\'t be read.'),
              ],
            ),
            style: text.bodySmall,
          ),
          if (f.unreadable.isNotEmpty)
            Text(
              'Couldn\'t read: ${f.unreadable.join(', ')}.',
              style: text.bodySmall,
            ),
          if (f.inMl)
            Text(
              'This label is in ml. Pinggan counts 1 ml as 1 g.',
              style: text.bodySmall,
            ),
          if (leftLine != null) Text(leftLine, style: text.bodySmall),
          if (usedUp) const OwnKeyOffer(),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: scan == null ? null : () => scan(true),
                icon: const Icon(Icons.photo_camera_outlined, size: 18),
                label: const Text('Scan Again'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: scan == null ? null : () => scan(false),
                icon: const Icon(Icons.photo_library_outlined, size: 18),
                label: const Text('From Gallery'),
              ),
            ],
          ),
        ],
      );
    }

    return SectionCard(
      gap: 8,
      children: [
        const CardTitle(Icons.document_scanner_outlined, 'Scan the Label'),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: tall),
          onPressed: scan == null ? null : () => scan(true),
          icon: const Icon(Icons.photo_camera_outlined),
          label: const Text('Take Photo'),
        ),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: tall),
          onPressed: scan == null ? null : () => scan(false),
          icon: const Icon(Icons.photo_library_outlined),
          label: const Text('Choose From Gallery'),
        ),
        Text(
          'Get the whole nutrition panel in, flat and without glare. The '
          'photo is sent to Google Gemini to read the label, then thrown '
          'away.',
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
    );
  }
}

/// A small icon inside a line of text, matching the text's size.
WidgetSpan _inlineIcon(BuildContext context, IconData icon) => WidgetSpan(
  alignment: PlaceholderAlignment.middle,
  child: ExcludeSemantics(
    child: Icon(
      icon,
      size: MediaQuery.textScalerOf(context).scale(14),
      color: context.colors.textMuted,
    ),
  ),
);
