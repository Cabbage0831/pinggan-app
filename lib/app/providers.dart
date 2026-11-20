import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../data/food_queries.dart';
import '../data/queries.dart';
import '../data/seed/areas.dart';
import '../data/seed/bundled_foods.dart';

/// The app's database. Set in main() (and in tests) with an override.
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

/// One-off start-up work: load the bundled foods if they're newer.
final startupProvider = FutureProvider<void>((ref) async {
  await ensureBundledFoods(ref.watch(databaseProvider));
});

final profileProvider = StreamProvider<Profile?>(
  (ref) => ref.watch(databaseProvider).watchProfile(),
);

final activeGoalProvider = StreamProvider<Goal?>(
  (ref) => ref.watch(databaseProvider).watchActiveGoal(),
);

final latestWeightProvider = StreamProvider<BodyMetric?>(
  (ref) => ref.watch(databaseProvider).watchLatestWeight(),
);

final areasProvider = FutureProvider<List<StateAreas>>((ref) => loadAreas());

/// A day's logged entries, keyed by 'YYYY-MM-DD'.
final entriesForDayProvider = StreamProvider.family<List<MealEntry>, String>(
  (ref, day) => ref.watch(databaseProvider).watchEntriesForDay(day),
);
