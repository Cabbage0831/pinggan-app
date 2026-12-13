import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/enums.dart';
import '../../domain/targets.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import 'goal_screen.dart';
import 'step_header.dart';

/// Onboarding step 1 (FR-ACC-3, FR-ACC-7). From Settings, with
/// [editing], it opens filled in and goes on to the goal to recompute it.
/// The youngest age Pinggan accepts. Its label and meal scans use the
/// Gemini API, whose terms require users to be 18 or over.
const minAge = 18;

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
  String? _state;
  String? _district;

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
      _state = p.state;
      _district = p.district;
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
    if (!_form.currentState!.validate()) return;
    final body = BodyInput(
      sex: _sex,
      age: int.parse(_age.text),
      heightCm: double.parse(_height.text),
      weightKg: double.parse(_weight.text),
      activity: _activity,
      trainingDays: _trainingDays!,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GoalScreen(
          body: body,
          state: _state!,
          district: _district!,
          editing: widget.editing,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final areas = ref.watch(areasProvider).value ?? const [];
    final districts =
        areas.where((a) => a.name == _state).firstOrNull?.districts ??
        const <String>[];

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
            children: [
              if (widget.editing)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Back'),
                  ),
                ),
              const StepHeader(
                step: 1,
                title: 'About You',
                subtitle: 'Used to work out your calorie burn. Everything stays on this phone; no account needed.',
              ),
              const SizedBox(height: 16),
              SectionCard(
                children: [
                  _Labelled(
                    'Sex',
                    SegmentedButton<Sex>(
                      segments: const [
                        ButtonSegment(value: Sex.male, label: Text('Male')),
                        ButtonSegment(value: Sex.female, label: Text('Female')),
                      ],
                      selected: {_sex},
                      showSelectedIcon: false,
                      onSelectionChanged: (s) =>
                          setState(() => _sex = s.single),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 10,
                    children: [
                      Expanded(
                        child: _NumberField(
                          'Age',
                          _age,
                          min: minAge.toDouble(),
                          max: 100,
                          wholeNumber: true,
                          tooLow: 'Pinggan is for ages $minAge and up',
                        ),
                      ),
                      Expanded(
                        child: _NumberField(
                          'Height',
                          _height,
                          unit: 'cm',
                          min: 100,
                          max: 250,
                        ),
                      ),
                      Expanded(
                        child: _NumberField(
                          'Weight',
                          _weight,
                          unit: 'kg',
                          min: 30,
                          max: 300,
                        ),
                      ),
                    ],
                  ),
                  _Labelled(
                    'Activity Outside the Gym',
                    DropdownButtonFormField<ActivityLevel>(
                      initialValue: _activity,
                      isExpanded: true,
                      items: const [
                        DropdownMenuItem(
                          value: ActivityLevel.mostlySitting,
                          child: Text('Mostly sitting (desk job)'),
                        ),
                        DropdownMenuItem(
                          value: ActivityLevel.onFeetSome,
                          child: Text('On my feet some of the day'),
                        ),
                        DropdownMenuItem(
                          value: ActivityLevel.onFeetMost,
                          child: Text('On my feet most of the day'),
                        ),
                      ],
                      onChanged: (v) => setState(() => _activity = v!),
                    ),
                  ),
                  FormField<int>(
                    validator: (_) => _trainingDays == null
                        ? 'Pick how many days you train'
                        : null,
                    builder: (field) => _Labelled(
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
              SectionCard(
                gap: 12,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Where You Buy Food', style: text.titleSmall),
                      Text(
                        'Meal costs use prices from your area.',
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                  _Labelled(
                    'State',
                    DropdownButtonFormField<String>(
                      initialValue: _state,
                      isExpanded: true,
                      hint: const Text('Choose'),
                      items: [
                        for (final a in areas)
                          DropdownMenuItem(value: a.name, child: Text(a.name)),
                      ],
                      validator: (v) => v == null ? 'Choose your state' : null,
                      onChanged: (v) => setState(() {
                        _state = v;
                        _district = null;
                      }),
                    ),
                  ),
                  _Labelled(
                    'District',
                    DropdownButtonFormField<String>(
                      key: ValueKey(_state),
                      initialValue: _district,
                      isExpanded: true,
                      hint: const Text('Choose'),
                      items: [
                        for (final d in districts)
                          DropdownMenuItem(value: d, child: Text(d)),
                      ],
                      validator: (v) =>
                          v == null ? 'Choose your district' : null,
                      onChanged: (v) => setState(() => _district = v),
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
      bottomNavigationBar: BottomAction(label: 'Next', onPressed: _next),
    );
  }
}

class _Labelled extends StatelessWidget {
  const _Labelled(this.label, this.child);
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelMedium),
      child,
    ],
  );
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
    return _Labelled(
      label,
      TextFormField(
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(decimal: !wholeNumber),
        decoration: InputDecoration(suffixText: unit),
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
