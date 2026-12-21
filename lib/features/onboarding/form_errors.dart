import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

/// Validates [form]. If anything fails, scrolls the failing field that's
/// highest on screen into view, so its error is never hidden below the
/// fold or under the bottom button. True if everything is valid.
bool validateAndReveal(FormState form) {
  final failed = form.validateGranularly();
  if (failed.isEmpty) return true;
  double top(FormFieldState<Object?> f) {
    final box = f.context.findRenderObject();
    return box is RenderBox && box.attached
        ? box.localToGlobal(Offset.zero).dy
        : double.infinity;
  }

  final first = failed.reduce((a, b) => top(b) < top(a) ? b : a);
  Scrollable.ensureVisible(
    first.context,
    alignment: 0.2,
    duration: AppMotion.of(first.context, AppMotion.base),
    curve: AppMotion.standard,
  );
  return false;
}
