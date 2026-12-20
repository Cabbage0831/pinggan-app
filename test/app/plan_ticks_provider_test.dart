import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/plan_queries.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test(
    'reopening the shopping list after Monday drops last week\'s ticks',
    () async {
      final db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      addTearDown(db.close);
      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);
      const id = 'plan-1';

      Future<Set<String>> openList() async {
        final sub = container.listen(planTicksProvider(id), (_, _) {});
        final ticks = await container.read(planTicksProvider(id).future);
        sub.close();
        // Let the auto-dispose run once nothing listens.
        await Future<void>.delayed(Duration.zero);
        return ticks;
      }

      await withClock(Clock.fixed(DateTime(2026, 12, 13, 22)), () async {
        await db.setPlanTicks(id, {'eggs'});
        expect(await openList(), {'eggs'});
      });
      // Sunday night to Monday morning, the app never killed: no database
      // write, so only a fresh read can notice the new week.
      await withClock(Clock.fixed(DateTime(2026, 12, 14, 8)), () async {
        expect(await openList(), isEmpty);
      });
    },
  );
}
