import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/app/haptics.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/settings_queries.dart';

import '../support/haptics.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('each moment gets its own buzz', (tester) async {
    final calls = recordHaptics(tester);
    const on = Haptics(on: true);
    await on.play(Buzz.setSaved);
    await on.play(Buzz.personalRecord);
    await on.play(Buzz.restOver);
    await on.play(Buzz.scanDone);
    await on.play(Buzz.planSaved);
    await on.play(Buzz.foodLogged);
    expect(calls, [
      'HapticFeedbackType.lightImpact',
      'HapticFeedbackType.mediumImpact',
      null,
      'HapticFeedbackType.lightImpact',
      'HapticFeedbackType.mediumImpact',
      'HapticFeedbackType.lightImpact',
    ]);
  });

  testWidgets('turned off, nothing buzzes', (tester) async {
    final calls = recordHaptics(tester);
    const off = Haptics(on: false);
    for (final b in Buzz.values) {
      await off.play(b);
    }
    expect(calls, isEmpty);
  });

  test('haptics are on until turned off', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(await db.watchHapticsOn().first, isTrue);
    await db.saveHapticsOn(false);
    expect(await db.watchHapticsOn().first, isFalse);
    expect(await db.readMeta(hapticsKey), 'off');
    await db.saveHapticsOn(true);
    expect(await db.watchHapticsOn().first, isTrue);
    expect(await db.readMeta(hapticsKey), isNull);
  });
}
