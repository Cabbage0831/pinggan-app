import '../../domain/food_name.dart';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../common/widgets.dart';

final _money = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))];

double? _parse(String s) {
  final v = double.tryParse(s.trim());
  return v == null || v < 0 ? null : v;
}

String _fmt(double v) =>
    v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(2);

// The dialogs below own their text controllers and dispose them in
// State.dispose, which runs only once the dialog has finished closing.
// Disposing them when the dialog's Future completes is too early: the
// dialog still redraws during its closing animation, and that crashes.

/// Asks for the user's own price for a food, as RM for some grams
/// (FR-COST-7, 8). Returns null if cancelled.
Future<({double rm, double grams})?> showPersonalPriceDialog(
  BuildContext context, {
  required String foodName,
  double? currentRm,
  double initialGrams = 1000,
}) => showDialog<({double rm, double grams})>(
  context: context,
  builder: (_) => _PersonalPriceDialog(
    foodName: foodName,
    currentRm: currentRm,
    initialGrams: initialGrams,
  ),
);

class _PersonalPriceDialog extends StatefulWidget {
  const _PersonalPriceDialog({
    required this.foodName,
    required this.currentRm,
    required this.initialGrams,
  });
  final String foodName;
  final double? currentRm;
  final double initialGrams;

  @override
  State<_PersonalPriceDialog> createState() => _PersonalPriceDialogState();
}

class _PersonalPriceDialogState extends State<_PersonalPriceDialog> {
  late final _price = TextEditingController(
    text: widget.currentRm == null ? '' : _fmt(widget.currentRm!),
  );
  late final _weight = TextEditingController(text: _fmt(widget.initialGrams));

  @override
  void dispose() {
    _price.dispose();
    _weight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rmValue = _parse(_price.text);
    final g = _parse(_weight.text);
    final ok = rmValue != null && g != null && g > 0;
    return AlertDialog(
      title: Text('Your Price for ${shortFoodName(widget.foodName)}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          const Text(
            'What you pay, weighed as you log it. Used for this food from now on.',
          ),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: TextField(
                  controller: _price,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: _money,
                  decoration: const InputDecoration(
                    labelText: 'Price',
                    prefixText: 'RM ',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Expanded(
                child: TextField(
                  controller: _weight,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: _money,
                  decoration: const InputDecoration(
                    labelText: 'For',
                    suffixText: 'g',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          if (ok)
            Text(
              '${rm(rmValue / g * 100)} per 100 g',
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: ok
              ? () => Navigator.pop(context, (rm: rmValue, grams: g))
              : null,
          child: const Text('Save Price'),
        ),
      ],
    );
  }
}

/// Asks what one logged item cost (FR-COST-8, per entry). Returns null if
/// cancelled.
Future<({double rm, bool remember})?> showEntryPriceDialog(
  BuildContext context, {
  required String itemName,
  required String amount,
  double? currentRm,
}) => showDialog<({double rm, bool remember})>(
  context: context,
  builder: (_) => _EntryPriceDialog(
    itemName: itemName,
    amount: amount,
    currentRm: currentRm,
  ),
);

class _EntryPriceDialog extends StatefulWidget {
  const _EntryPriceDialog({
    required this.itemName,
    required this.amount,
    required this.currentRm,
  });
  final String itemName;
  final String amount;
  final double? currentRm;

  @override
  State<_EntryPriceDialog> createState() => _EntryPriceDialogState();
}

class _EntryPriceDialogState extends State<_EntryPriceDialog> {
  late final _price = TextEditingController(
    text: widget.currentRm == null ? '' : widget.currentRm!.toStringAsFixed(2),
  );
  bool _remember = false;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = _parse(_price.text);
    return AlertDialog(
      title: Text(
        'Price of ${widget.amount} ${shortFoodName(widget.itemName)}',
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _price,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: _money,
            decoration: const InputDecoration(
              labelText: 'Price',
              prefixText: 'RM ',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 4),
          CheckboxListTile(
            value: _remember,
            onChanged: (x) => setState(() => _remember = x ?? false),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('Use this price for this food from now on'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: v == null
              ? null
              : () => Navigator.pop(context, (rm: v, remember: _remember)),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
