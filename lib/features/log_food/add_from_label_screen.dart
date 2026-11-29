import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/version.dart';
import '../../data/food_queries.dart';
import '../../domain/nutrition.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';

/// Add a packaged food from its nutrition label (FR-LOG-10). Pops with the
/// saved Food. Camera scanning (FR-LOG-12) is Phase 2.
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

  @override
  void initState() {
    super.initState();
    for (final c in _c.values) {
      c.addListener(() => setState(() {}));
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
    return null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() ||
        _per100g == null ||
        _implausible != null) {
      return;
    }
    setState(() => _saving = true);
    final food = await ref
        .read(databaseProvider)
        .addLabelFood(
          name: _s('name')!,
          brand: _s('brand'),
          values: _per100g!,
          servingName: _basis == LabelBasis.perServing
              ? (_s('servingName') ?? '1 serving')
              : null,
          servingGrams: _basis == LabelBasis.perServing
              ? _n('servingGrams')
              : null,
          packGrams: _n('pack'),
          priceRm: _n('price'),
        );
    if (mounted) Navigator.of(context).pop(food);
  }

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
                        // Unfinished, so only the dev build shows it.
                        if (isDevBuild)
                          Tooltip(
                            message:
                                'Scanning the label with the camera comes in '
                                'phase 2',
                            child: OutlinedButton.icon(
                              // White, to stand out on the tinted band.
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppColors.surface,
                              ),
                              onPressed: null,
                              icon: const Icon(
                                Icons.document_scanner_outlined,
                                size: 18,
                              ),
                              label: const Text('Scan'),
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
                    SectionCard(
                      gap: 14,
                      children: [
                        const CardTitle(Icons.restaurant, 'Food'),
                        _field('Name', 'name', number: false, required: true),
                        _field(
                          'Brand (Optional)',
                          'brand',
                          number: false,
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
                        if (perServing)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 10,
                            children: [
                              Expanded(
                                child: _field(
                                  'Serving Name',
                                  'servingName',
                                  number: false,
                                  hint: '1 slice',
                                ),
                              ),
                              Expanded(
                                child: _field(
                                  'Serving Size',
                                  'servingGrams',
                                  unit: 'g',
                                  required: true,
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
                          color: AppColors.danger,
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
  }) {
    return TextFormField(
      controller: _c[key],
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
