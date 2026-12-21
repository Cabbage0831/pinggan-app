import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

/// A number that counts to its new value: up from zero when first shown,
/// then from the old value to each new one, over [AppMotion.count]. Use it
/// for a few headline totals only (the receipts and Your Goal's Daily
/// Target, ADR 0004), never for numbers the user types. The theme's
/// tabular figures keep its width steady while it counts. Screen readers
/// hear only the final value; under reduced motion it shows the final
/// value at once.
class CountUp extends StatelessWidget {
  const CountUp({
    super.key,
    required this.value,
    required this.format,
    this.style,
  });

  final double value;

  /// How a value (in between ones too) is written, e.g. `rm`.
  final String Function(double value) format;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Semantics(
    label: format(value),
    excludeSemantics: true,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: AppMotion.of(context, AppMotion.count),
      curve: AppMotion.standard,
      builder: (context, v, _) => Text(format(v), style: style),
    ),
  );
}
