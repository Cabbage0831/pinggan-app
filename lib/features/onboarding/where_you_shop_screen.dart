import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../domain/targets.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import 'form_errors.dart';
import 'goal_screen.dart';
import 'labelled.dart';
import 'step_header.dart';

/// Onboarding step 2: the area whose prices meal costs use, and an
/// optional weekly food budget (FR-COST-12). [body] comes from step 1.
class WhereYouShopScreen extends ConsumerStatefulWidget {
  const WhereYouShopScreen({super.key, required this.body});
  final BodyInput body;

  @override
  ConsumerState<WhereYouShopScreen> createState() => _WhereYouShopScreenState();
}

class _WhereYouShopScreenState extends ConsumerState<WhereYouShopScreen> {
  final _form = GlobalKey<FormState>();
  final _budget = TextEditingController();
  String? _state;
  String? _district;

  @override
  void dispose() {
    _budget.dispose();
    super.dispose();
  }

  /// The budget typed, or null when left blank (no budget). Same rule as
  /// Settings' budget dialog: more than zero.
  double? get _budgetRm => double.tryParse(_budget.text.trim());

  void _next() {
    if (!validateAndReveal(_form.currentState!)) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GoalScreen(
          body: widget.body,
          state: _state!,
          district: _district!,
          budgetRm: _budgetRm,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final areas = ref.watch(areasProvider);
    final districts =
        areas.value?.where((a) => a.name == _state).firstOrNull?.districts ??
        const <String>[];

    return Scaffold(
      appBar: AppBar(),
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
                const StepHeader(
                  step: 2,
                  title: 'Where You Shop',
                  subtitle: 'Meal costs use prices from shops in your area.',
                ),
                const SizedBox(height: 16),
                SectionCard(
                  gap: 12,
                  // Riverpod retries a failed load, which shows as loading
                  // with the error kept, so check for the error before
                  // falling back to the spinner.
                  children: switch (areas) {
                    AsyncValue(:final value?) => [
                      Labelled(
                        'State',
                        DropdownButtonFormField<String>(
                          initialValue: _state,
                          isExpanded: true,
                          hint: const Text('Choose'),
                          items: [
                            for (final a in value)
                              DropdownMenuItem(
                                value: a.name,
                                child: Text(a.name),
                              ),
                          ],
                          validator: (v) =>
                              v == null ? 'Choose your state' : null,
                          onChanged: (v) => setState(() {
                            _state = v;
                            _district = null;
                          }),
                        ),
                      ),
                      Labelled(
                        'District',
                        DropdownButtonFormField<String>(
                          // A new state starts its district list afresh.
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
                    AsyncValue(hasError: true) => [
                      Text(
                        'The list of areas couldn\'t be loaded. Close and '
                        'open Pinggan to try again.',
                        style: text.bodyMedium?.copyWith(
                          color: context.colors.danger,
                        ),
                      ),
                    ],
                    _ => [const Center(child: CircularProgressIndicator())],
                  },
                ),
                const SizedBox(height: 16),
                SectionCard(
                  gap: 12,
                  children: [
                    Labelled(
                      'Weekly Food Budget',
                      TextFormField(
                        controller: _budget,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                        decoration: const InputDecoration(
                          prefixText: 'RM ',
                          helperText: 'Optional. Leave blank to skip.',
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return null;
                          final rm = double.tryParse(v.trim());
                          return rm != null && rm > 0
                              ? null
                              : 'Enter an amount, or leave it blank';
                        },
                      ),
                    ),
                    Text(
                      'Today and Progress show your spend against it, Monday '
                      'to Sunday. You can change it in Settings.',
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      // Only once the areas are there to choose from (BUG-050).
      bottomNavigationBar: BottomAction(
        label: 'Next',
        onPressed: areas.hasValue ? _next : null,
      ),
    );
  }
}
