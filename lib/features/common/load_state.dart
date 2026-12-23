import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

/// Stands in for content that has no value yet: a spinner, or [LoadFailed]
/// once any of [states] has an error.
///
/// Riverpod retries a failed load, and until it gives up the state is an
/// `AsyncLoading` with the error kept. So this asks for `hasError`;
/// matching `AsyncError()` would show the spinner the whole time.
class LoadingOrFailed extends StatelessWidget {
  const LoadingOrFailed(this.what, {super.key, required this.states});

  /// What is loading, to start the sentence: "Your split".
  final String what;
  final List<AsyncValue<Object?>> states;

  @override
  Widget build(BuildContext context) => Center(
    child: states.any((s) => s.hasError)
        ? Padding(
            padding: const EdgeInsets.all(16),
            child: LoadFailed(what, textAlign: TextAlign.center),
          )
        : const CircularProgressIndicator(),
  );
}

/// Says that [what] couldn't be loaded.
class LoadFailed extends StatelessWidget {
  const LoadFailed(this.what, {super.key, this.textAlign});
  final String what;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
    '$what couldn\'t be loaded. Close and open Pinggan to try again.',
    textAlign: textAlign,
    style: Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: context.colors.danger),
  );
}
