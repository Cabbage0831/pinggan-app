import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/enums.dart';
import '../../domain/targets.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import 'form_errors.dart';
import 'goal_screen.dart';
import 'labelled.dart';
import 'step_header.dart';
import 'where_you_shop_screen.dart';

/// The youngest age Pinggan accepts. Its label and meal scans use the
/// Gemini API, whose terms require users to be 18 or over.
const minAge = 18;

/// Onboarding step 1 (FR-ACC-3, FR-ACC-7). From Settings, with
/// [editing], it opens filled in and goes on to the goal to recompute it.
class AboutYouScreen extends ConsumerStatefulWidget {
  const AboutYouScreen({super.key, this.editing = false});
  final bool editing;

  @override
  ConsumerState<AboutYouScreen> createState() => _AboutYouScreenState();
}

class _AboutYouScreenState extends ConsumerState<AboutYouScreen> {
  final _form = GlobalKey<FormState>();
  final _age = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();

  Sex _sex = Sex.male;
  ActivityLevel _activity = ActivityLevel.mostlySitting;
  int? _trainingDays;

  @override
  void initState() {
    super.initState();
    final p = widget.editing ? ref.read(profileProvider).value : null;
    if (p != null) {
      _sex = p.sex;
      _age.text = '${clock.now().year - p.birthYear}';
      _height.text = _trim(p.heightCm);
      _activity = p.activityLevel;
      _trainingDays = p.trainingDaysPerWeek;
      final w = ref.read(latestWeightProvider).value;
      if (w != null) _weight.text = _trim(w.weightKg);
    }
  }

  static String _trim(double v) =>
      v == v.roundToDouble() ? '${v.round()}' : '$v';

  @override
  void dispose() {
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  void _next() {
    if (!validateAndReveal(_form.currentState!)) return;
    final body = BodyInput(
      sex: _sex,
      age: int.parse(_age.text),
      heightCm: double.parse(_height.text),
      weightKg: double.parse(_weight.text),
      activity: _activity,
      trainingDays: _trainingDays!,
    );
    // From Settings the area stays as it is (Settings edits it on its own).
    final profile = ref.read(profileProvider).value;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => widget.editing && profile != null
            ? GoalScreen(
                body: body,
                state: profile.state,
                district: profile.district,
                editing: true,
              )
            : WhereYouShopScreen(body: body),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final stacked = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    const subtitle =
        'Used to work out your calorie burn. Everything stays on this '
        'phone; no account needed.';

    return Scaffold(
      appBar: AppBar(title: widget.editing ? const Text('About You') : null),
      body: SafeArea(
        child: Form(
          key: _form,
          // Not a ListView: that unmounts fields scrolled far off screen,
          // and the form only validates mounted ones (BUG-055).
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.editing)
                  Text(
                    subtitle,
                    style: text.bodyMedium?.copyWith(
                      color: context.colors.textMuted,
                    ),
                  )
                else
                  const StepHeader(
                    step: 1,
                    title: 'About You',
                    subtitle: subtitle,
                  ),
                const SizedBox(height: 16),
                SectionCard(
                  children: [
                    Labelled(
                      'Sex',
                      SegmentedButton<Sex>(
                        segments: const [
                          ButtonSegment(value: Sex.male, label: Text('Male')),
                          ButtonSegment(
                            value: Sex.female,
                            label: Text('Female'),
                          ),
                        ],
                        selected: {_sex},
                        showSelectedIcon: false,
                        onSelectionChanged: (s) =>
                            setState(() => _sex = s.single),
                      ),
                    ),
                    // Side by side; stacked at large text sizes, where three
                    // across leaves no room for the numbers or their errors.
                    Flex(
                      direction: stacked ? Axis.vertical : Axis.horizontal,
                      crossAxisAlignment: stacked
                          ? CrossAxisAlignment.stretch
                          : CrossAxisAlignment.start,
                      spacing: 10,
                      children: [
                        for (final f in [
                          _NumberField(
                            'Age',
                            _age,
                            min: minAge.toDouble(),
                            max: 100,
                            wholeNumber: true,
                            tooLow: 'Pinggan is for ages $minAge and up',
                          ),
                          _NumberField(
                            'Height',
                            _height,
                            unit: 'cm',
                            min: 100,
                            max: 250,
                          ),
                          _NumberField(
                            'Weight',
                            _weight,
                            unit: 'kg',
                            min: 30,
                            max: 300,
                          ),
                        ])
                          stacked ? f : Expanded(child: f),
                      ],
                    ),
                    Labelled(
                      'Activity Outside the Gym',
                      Column(
                        spacing: 8,
                        children: [
                          for (final (level, name, example) in _activities)
                            _ActivityTile(
                              name: name,
                              example: example,
                              selected: _activity == level,
                              onTap: () => setState(() => _activity = level),
                            ),
                        ],
                      ),
                    ),
                    FormField<int>(
                      validator: (_) => _trainingDays == null
                          ? 'Pick how many days you train'
                          : null,
                      builder: (field) => Labelled(
                        'Training Days per Week',
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (var d = 0; d <= 7; d++)
                                  ChoiceChip(
                                    label: Text('$d'),
                                    selected: _trainingDays == d,
                                    showCheckmark: false,
                                    onSelected: (_) {
                                      setState(() => _trainingDays = d);
                                      field.didChange(d);
                                    },
                                  ),
                              ],
                            ),
                            if (field.errorText != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  field.errorText!,
                                  style: text.bodySmall?.copyWith(
                                    color: context.colors.danger,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Pinggan gives general estimates, not medical advice.',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomAction(label: 'Next', onPressed: _next),
    );
  }
}

/// Activity outside the gym, each with everyday examples.
const _activities = [
  (ActivityLevel.mostlySitting, 'Mostly Sitting', 'Desk job, driving'),
  (
    ActivityLevel.onFeetSome,
    'Sitting and Standing',
    'Teaching, retail with breaks',
  ),
  (ActivityLevel.onFeetMost, 'Mostly on My Feet', 'Waiting tables, warehouse'),
];

/// One activity choice: name, examples, and a tick when chosen (so the
/// choice isn't shown by colour alone).
class _ActivityTile extends StatelessWidget {
  const _ActivityTile({
    required this.name,
    required this.example,
    required this.selected,
    required this.onTap,
  });
  final String name;
  final String example;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? context.colors.brandSoft : context.colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? context.colors.brand : context.colors.inputBorder,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
              child: Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: text.titleSmall),
                        Text(example, style: text.bodySmall),
                      ],
                    ),
                  ),
                  if (selected)
                    ExcludeSemantics(
                      child: Icon(
                        Icons.check_circle,
                        color: context.colors.brand,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField(
    this.label,
    this.controller, {
    required this.min,
    required this.max,
    this.unit,
    this.wholeNumber = false,
    this.tooLow,
  });
  final String label;
  final TextEditingController controller;
  final double min;
  final double max;
  final String? unit;
  final bool wholeNumber;

  /// Shown instead of the range when the number is below [min].
  final String? tooLow;

  @override
  Widget build(BuildContext context) {
    return Labelled(
      label,
      TextFormField(
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(decimal: !wholeNumber),
        decoration: InputDecoration(suffixText: unit, errorMaxLines: 3),
        validator: (v) {
          final n = wholeNumber
              ? int.tryParse(v ?? '')
              : double.tryParse(v ?? '');
          if (n == null) return 'Enter a number';
          if (n < min && tooLow != null) return tooLow;
          if (n < min || n > max) return '${min.round()}–${max.round()}';
          return null;
        },
      ),
    );
  }
}
