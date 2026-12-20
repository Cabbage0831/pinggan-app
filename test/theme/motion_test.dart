import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/theme/app_theme.dart';

void main() {
  test('exits run at about 70% of their entrance', () {
    expect(
      AppMotion.exitFor(const Duration(milliseconds: 150)),
      const Duration(microseconds: 105000),
    );
  });

  Future<Duration> timings(
    WidgetTester tester, {
    required bool reduced,
    required Duration Function(BuildContext) read,
  }) async {
    late Duration result;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: Builder(
          builder: (context) {
            result = read(context);
            return const SizedBox();
          },
        ),
      ),
    );
    return result;
  }

  testWidgets('every timing is zero when motion is reduced', (tester) async {
    for (final reduced in [false, true]) {
      final enter = await timings(
        tester,
        reduced: reduced,
        read: (c) => AppMotion.of(c, AppMotion.base),
      );
      final exit = await timings(
        tester,
        reduced: reduced,
        read: (c) => AppMotion.exitOf(c, AppMotion.base),
      );
      expect(enter, reduced ? Duration.zero : AppMotion.base);
      expect(
        exit,
        reduced ? Duration.zero : const Duration(microseconds: 175000),
      );
    }
  });

  test('screens take timings from AppMotion, and never wait on a guess', () {
    // A hand-picked delay ("wait 250 ms for the sheet to close") breaks as
    // soon as the animation's length changes, and ignores reduced motion.
    // Wait for the animation itself (e.g. a route's `completed`) instead,
    // and take durations from the tokens so they stay in step.
    final offenders = <String>[];
    for (final f in Directory('lib/features').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final src = f.readAsStringSync();
      if (src.contains('.delayed(') || src.contains('Duration(milliseconds')) {
        offenders.add(f.path);
      }
    }
    expect(offenders, isEmpty);
  });
}
