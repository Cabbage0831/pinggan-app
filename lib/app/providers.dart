import 'dart:io' show Directory;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../data/adaptive_queries.dart';
import '../data/backup_restorer.dart';
import '../data/database.dart';
import '../data/label_photo_picker.dart';
import '../data/label_scanner.dart';
import '../data/meal_photos.dart';
import '../data/meal_scan_queries.dart';
import '../data/meal_scanner.dart';
import '../data/plan_queries.dart';
import '../data/drive_backup.dart';
import '../data/google_drive_store.dart';
import '../data/food_queries.dart';
import '../data/gemini_transport.dart';
import '../data/getting_started_queries.dart';
import '../data/price_queries.dart';
import '../data/progress_queries.dart';
import '../data/prices/price_sync.dart';
import '../data/queries.dart';
import '../data/scan_quota.dart';
import '../data/seed/areas.dart';
import '../data/seed/bundled_exercises.dart';
import '../data/seed/bundled_foods.dart';
import '../data/seed/shop_locations.dart';
import '../data/session_queries.dart';
import '../data/settings_queries.dart';
import '../data/workout_queries.dart';
import '../domain/adaptive.dart';
import '../domain/getting_started.dart';
import '../domain/meal_planner.dart';
import '../domain/pricing.dart';
import '../domain/progress.dart';
import '../domain/splits.dart';
import '../domain/targets.dart';
import 'config.dart';
import 'gemini_key.dart';
import 'version.dart';

/// The app's database. Set in main() (and in tests) with an override.
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

/// One-off start-up work: load the bundled foods and exercises if they're
/// newer.
final startupProvider = FutureProvider<void>((ref) async {
  final db = ref.watch(databaseProvider);
  await ensureBundledFoods(db);
  await ensureBundledExercises(db);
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

/// Getting Started steps done, or null when the card is off.
final gettingStartedDoneProvider = StreamProvider<Set<GettingStartedStep>?>(
  (ref) => ref.watch(databaseProvider).watchGettingStarted(),
);

/// Today's Getting Started card, or null when it's off.
final gettingStartedProvider = Provider<GettingStarted?>((ref) {
  final done = ref.watch(gettingStartedDoneProvider).value;
  final profile = ref.watch(profileProvider).value;
  if (done == null || profile == null) return null;
  return GettingStarted.of(
    done: done,
    trains: profile.trainingDaysPerWeek > 0,
    canSnap: ref.watch(mealScannerProvider).isAvailable,
  );
});

/// Weigh-ins from the first day to the last, oldest first.
final weightsBetweenProvider =
    StreamProvider.family<List<BodyMetric>, (String, String)>(
      (ref, range) =>
          ref.watch(databaseProvider).watchWeightsBetween(range.$1, range.$2),
    );

/// Sets from finished sessions since a day, for the 1RM trend.
final setsSinceProvider = StreamProvider.family<List<DatedSet>, String>(
  (ref, from) => ref.watch(databaseProvider).watchSetsSince(from),
);

/// Finished workouts with their sets, newest first.
final workoutHistoryProvider = StreamProvider<List<SessionLog>>(
  (ref) => ref.watch(databaseProvider).watchWorkoutHistory(),
);

final areasProvider = FutureProvider<List<StateAreas>>((ref) => loadAreas());

/// Where PriceCatcher shops are, by premise code (Klang Valley for now).
/// Empty, never an error, when the bundled file can't be read: prices wait
/// for this, and they still work without it.
final shopLocationsProvider = FutureProvider<Map<int, ShopLocation>>(
  (ref) => cachedShopLocations(),
);

/// A day's logged entries, keyed by 'YYYY-MM-DD'.
final entriesForDayProvider = StreamProvider.family<List<MealEntry>, String>(
  (ref, day) => ref.watch(databaseProvider).watchEntriesForDay(day),
);

/// Entries from the first day to the last, both included.
final entriesBetweenProvider =
    StreamProvider.family<List<MealEntry>, (String, String)>(
      (ref, range) =>
          ref.watch(databaseProvider).watchEntriesBetween(range.$1, range.$2),
    );

/// Prices paid for meals eaten out, first day to last (FR-COST-13).
final paymentsBetweenProvider =
    StreamProvider.family<List<MealPayment>, (String, String)>(
      (ref, range) =>
          ref.watch(databaseProvider).watchPaymentsBetween(range.$1, range.$2),
    );

/// IDs of dishes eaten out, whose entries show a portion instead of grams.
final dishIdsProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(databaseProvider).watchDishIds(),
);

/// The exercise library by ID (FR-SPLIT-3).
final exercisesProvider = StreamProvider<Map<String, Exercise>>(
  (ref) => ref.watch(databaseProvider).watchExercises(),
);

/// The split in use, or null before one is picked (FR-SPLIT-1, 2).
final activeSplitProvider = StreamProvider<SplitDraft?>(
  (ref) => ref.watch(databaseProvider).watchActiveSplit(),
);

/// The workout session not finished yet, if any (FR-WLOG-1).
final openSessionProvider = StreamProvider<WorkoutSession?>(
  (ref) => ref.watch(databaseProvider).watchOpenSession(),
);

/// Finished sessions, first day to last (both 'YYYY-MM-DD').
final finishedSessionsProvider =
    StreamProvider.family<List<WorkoutSession>, (String, String)>(
      (ref, range) =>
          ref.watch(databaseProvider).watchFinishedSessions(range.$1, range.$2),
    );

/// Every session started, finished or not (see [reminderSyncProvider]).
final allSessionsProvider = StreamProvider<List<DoneSession>>(
  (ref) => ref.watch(databaseProvider).watchAllSessions(),
);

/// Every weigh-in, newest first.
final allWeightsProvider = StreamProvider<List<BodyMetric>>(
  (ref) => ref.watch(databaseProvider).watchAllWeights(),
);

/// The sets-per-muscle range (FR-SPLIT-5), 10–20 until changed.
final setsRangeProvider = StreamProvider<SetsRange>(
  (ref) => ref.watch(databaseProvider).watchSetsRange(),
);

/// For downloading price files. Tests override it.
final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

/// This phone's daily scan count (scan_quota.dart), shared by label scans
/// and meal scans.
final scanQuotaProvider = Provider<ScanQuota>(
  (ref) => ScanQuota(ref.watch(databaseProvider)),
);

/// Scans left today, read fresh each time a scan screen opens (so it's
/// right again after midnight). Null with the user's own key, which has no
/// daily limit in the app. It only reads the count; [CappedTransport] books.
final scansLeftProvider = FutureProvider.autoDispose<int?>((ref) async {
  final quota = ref.watch(scanQuotaProvider);
  if (await ref.watch(geminiKeyProvider.future) != null) return null;
  return scansLeft(await quota.usedToday());
});

const _hasScanWorker = scanWorkerUrl != '' && scanAppToken != '';

/// How scans reach Gemini: the user's own key, or the shared Worker within
/// the daily limit.
final geminiTransportProvider = Provider<GeminiTransport>((ref) {
  final client = ref.watch(httpClientProvider);
  return RoutedTransport(
    // Read for each scan, so one never starts before the key has loaded.
    readKey: () => ref.read(geminiKeyProvider.future),
    own: (key) => OwnKeyTransport(client: client, apiKey: key),
    shared: _hasScanWorker
        ? CappedTransport(
            WorkerTransport(
              client: client,
              url: scanWorkerUrl,
              token: scanAppToken,
            ),
            ref.watch(scanQuotaProvider),
          )
        : null,
  );
});

/// Whether scans can be made at all: this build has the Worker, or the user
/// added a key.
final _canScanProvider = Provider<bool>(
  (ref) => _hasScanWorker || ref.watch(geminiKeyProvider).value != null,
);

/// Reads nutrition labels from photos. Tests override it.
final labelScannerProvider = Provider<LabelScanner>(
  (ref) => GeminiLabelScanner(
    ref.watch(geminiTransportProvider),
    isAvailable: ref.watch(_canScanProvider),
  ),
);

/// Snap Meal (roadmap item 11): estimates a meal from a photo. Tests
/// override it.
final mealScannerProvider = Provider<MealScanner>(
  (ref) => GeminiMealScanner(
    ref.watch(geminiTransportProvider),
    isAvailable: ref.watch(_canScanProvider),
  ),
);

/// Camera or gallery for Snap Meal: smaller photos than labels, since
/// they're kept. Tests override it.
final mealPhotoPickerProvider = Provider<LabelPhotoPicker>(
  (ref) => const ImagePickerLabelPhotoPicker(maxSide: 1280, quality: 80),
);

/// Where meal photos are kept: the app's own documents folder. Tests
/// override it with a temporary folder.
final mealPhotoStoreProvider = Provider<MealPhotoStore>(
  (ref) => FolderMealPhotoStore(
    () async => Directory(
      '${(await getApplicationDocumentsDirectory()).path}/meal_photos',
    ),
  ),
);

/// "Auto-delete meal photos": days to keep them, or null for Off.
final photoAutoDeleteProvider = StreamProvider<int?>(
  (ref) => ref.watch(databaseProvider).watchPhotoAutoDeleteDays(),
);

/// Run once when the app opens: auto-delete and unused photo files (see
/// [MealScanQueries.tidyMealPhotos]). Never throws.
final mealPhotoTidyProvider = FutureProvider<void>(
  (ref) => ref
      .watch(databaseProvider)
      .tidyMealPhotos(ref.watch(mealPhotoStoreProvider)),
);

/// Camera or gallery, for Scan. Tests override it.
final labelPhotoPickerProvider = Provider<LabelPhotoPicker>(
  (ref) => const ImagePickerLabelPhotoPicker(),
);

/// Fetches new price files for the user's state once they're set up, and
/// again whenever the state or the favourite shop's state changes. Never
/// throws: offline, the prices on the phone are used.
final priceSyncProvider = FutureProvider<PriceSyncResult>((ref) async {
  final state = ref.watch(profileProvider.select((p) => p.value?.state));
  final shop = ref.watch(
    profileProvider.select((p) => p.value?.favouritePremiseCode),
  );
  if (state == null) return PriceSyncResult.notDue;
  // A shop in another state (e.g. a KL branch for someone in Selangor)
  // needs that state's file for its prices.
  final shopState = shop == null
      ? null
      : (await ref.watch(shopLocationsProvider.future))[shop]?.state;
  return PriceSync(
    ref.watch(databaseProvider),
    ref.watch(httpClientProvider),
  ).refresh(state: state, shopState: shopState);
});

/// Looks for new price files now, even if the app checked recently
/// (Settings, "Check for New Prices"). Never throws.
Future<PriceSyncResult> checkForNewPrices(WidgetRef ref) async {
  final profile = ref.read(profileProvider).value;
  final state = profile?.state;
  if (profile == null || state == null) return PriceSyncResult.notDue;
  final shop = profile.favouritePremiseCode;
  final shopState = shop == null
      ? null
      : (await ref.read(shopLocationsProvider.future))[shop]?.state;
  final result = await PriceSync(
    ref.read(databaseProvider),
    ref.read(httpClientProvider),
  ).refresh(state: state, shopState: shopState, force: true);
  if (result == PriceSyncResult.updated) ref.invalidate(priceBookProvider);
  return result;
}

/// The user's Google Drive, for backups. Tests override it with a fake.
final driveStoreProvider = Provider<DriveStore>((ref) => GoogleDriveStore());

/// Puts a backup back (Settings and the Welcome screen).
final backupRestorerProvider = Provider<BackupRestorer>(
  (ref) => BackupRestorer(
    ref.watch(databaseProvider),
    drive: ref.watch(driveStoreProvider),
    photos: ref.watch(mealPhotoStoreProvider),
  ),
);

/// After a restore: loads the bundled foods and exercises again over the
/// restored data, and prices for its area. Takes the container, not a
/// widget's ref, because the screen that restored may be gone by now.
void reloadAfterRestore(ProviderContainer providers) => providers
  ..invalidate(startupProvider)
  ..invalidate(priceBookProvider);

/// Drive backup on/off, account, last backup and last error.
final driveStatusProvider = StreamProvider<DriveStatus>(
  (ref) => ref.watch(databaseProvider).watchDriveStatus(),
);

/// The automatic daily backup, run once when the app opens (see
/// [DriveBackups.autoBackUpToDrive]). Never throws.
final driveAutoBackupProvider = FutureProvider<bool>(
  (ref) => ref
      .watch(databaseProvider)
      .autoBackUpToDrive(
        ref.watch(driveStoreProvider),
        photos: ref.watch(mealPhotoStoreProvider),
      ),
);

/// Today's prices for the user's area. Refreshed after a download; screens
/// that change a price invalidate it.
final priceBookProvider = FutureProvider<PriceBook>((ref) async {
  await ref.watch(priceSyncProvider.future);
  ref.watch(profileProvider);
  return ref.watch(databaseProvider).loadPriceBook();
});

/// The newest PriceCatcher date in the files on the phone, or null before
/// the first download.
final pricesUpdatedProvider = StreamProvider<String?>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.appMeta)..where((m) => m.key.equals(windowToKey)))
      .watchSingleOrNull()
      .map((m) => m?.value);
});

// --- Targets by day (items 14 and 16) --------------------------------------

/// Weekdays (1 = Monday) with a training day in the split.
final trainingWeekdaysProvider = Provider<Set<int>>((ref) {
  final split = ref.watch(activeSplitProvider).value;
  return {
    for (final d in split?.days ?? const <DayDraft>[])
      if (!d.isRest && d.weekday != null) d.weekday!,
  };
});

/// Every goal, current and past.
final goalsProvider = StreamProvider<List<Goal>>(
  (ref) => ref.watch(databaseProvider).watchGoals(),
);

/// Every weekly check-in, newest first.
final checkInsProvider = StreamProvider<List<TargetAdjustment>>(
  (ref) => ref.watch(databaseProvider).watchCheckIns(),
);

/// The goal and targets on a day ('YYYY-MM-DD'), or now when null: the
/// goal's, or the last check-in's (item 16). Null while loading and before
/// a goal.
final targetsInForceProvider = Provider.family<TargetsInForce?, String?>((
  ref,
  day,
) {
  final goals = ref.watch(goalsProvider).value;
  final checkIns = ref.watch(checkInsProvider).value;
  return goals == null || checkIns == null
      ? null
      : targetsOn(day, goals, checkIns);
});

/// [t] for a weekday: as it is, or raised and lowered by training day with
/// "More on Training Days" on (C3).
DayTargets _forWeekday(Ref ref, DayTargets t, int weekday) => targetsForDay(
  kcal: t.kcal,
  proteinG: t.proteinG,
  carbG: t.carbG,
  fatG: t.fatG,
  weekday: weekday,
  trainingWeekdays: ref.watch(trainingWeekdaysProvider),
  moreOnTrainingDays:
      ref.watch(profileProvider).value?.moreOnTrainingDays ?? false,
);

/// Today's targets for a weekday, for planning. Null before a goal.
final dayTargetsProvider = Provider.family<DayTargets?, int>((ref, weekday) {
  final now = ref.watch(targetsInForceProvider(null));
  return now == null ? null : _forWeekday(ref, now.targets, weekday);
});

/// The targets that applied on a day ('YYYY-MM-DD').
final dayTargetsOnProvider = Provider.family<DayTargets?, String>((ref, day) {
  final then = ref.watch(targetsInForceProvider(day));
  return then == null
      ? null
      : _forWeekday(ref, then.targets, DateTime.parse(day).weekday);
});

// --- Adaptive targets (item 16) --------------------------------------------

final adaptiveModeProvider = StreamProvider<AdaptiveMode>(
  (ref) => ref.watch(databaseProvider).watchAdaptiveMode(),
);

/// The check-in's weekday, 1 = Monday.
final checkInDayProvider = StreamProvider<int>(
  (ref) => ref.watch(databaseProvider).watchCheckInDay(),
);

final pausesProvider = StreamProvider<List<AdaptivePause>>(
  (ref) => ref.watch(databaseProvider).watchPauses(),
);

/// Skipped meals and "Didn't Log Everything", first day to last.
final dayMarksProvider = StreamProvider.family<List<DayMark>, (String, String)>(
  (ref, range) => ref.watch(databaseProvider).watchDayMarks(range.$1, range.$2),
);

final _lastLoggedDayProvider = StreamProvider.family<String?, String>(
  (ref, today) => ref.watch(databaseProvider).watchLastLoggedDay(today),
);

final _metaProvider = StreamProvider.family<String?, String>(
  (ref, key) => ref.watch(databaseProvider).watchMeta(key),
);

/// The burn learned from check-ins, as of a day; null before the first one
/// and with adaptive targets off.
final learnedBurnProvider = Provider.family<double?, String>((ref, today) {
  final mode = ref.watch(adaptiveModeProvider).value;
  return mode == null || mode == AdaptiveMode.off
      ? null
      : learnedBurn(ref.watch(checkInsProvider).value ?? const [], today);
});

/// The check-in as it stands on a day ('YYYY-MM-DD', today), whether or
/// not it's due. Null while loading.
final checkInProvider = Provider.autoDispose.family<CheckIn?, String>((
  ref,
  today,
) {
  final now = ref.watch(targetsInForceProvider(null));
  final profile = ref.watch(profileProvider).value;
  final pauses = ref.watch(pausesProvider).value;
  final checkIns = ref.watch(checkInsProvider).value;
  if (now == null || profile == null || pauses == null || checkIns == null) {
    return null;
  }
  final from = windowStart(
    today: today,
    goalStart: now.goal.startDate,
    resumed: resumedOn(pauses),
  );
  final range = (from, today);
  final weights = ref.watch(weightsBetweenProvider(range)).value;
  final entries = ref.watch(entriesBetweenProvider(range)).value;
  final marks = ref.watch(dayMarksProvider(range)).value;
  if (weights == null || entries == null || marks == null) return null;
  return workOutCheckIn(
    CheckInInput(
      today: today,
      from: from,
      weighIns: [for (final w in weights) (date: w.date, kg: w.weightKg)],
      days: intakeDays(entries, marks, from: from, to: today),
      body: BodyInput(
        sex: profile.sex,
        age: DateTime.parse(today).year - profile.birthYear,
        heightCm: profile.heightCm,
        weightKg: weights.lastOrNull?.weightKg ?? 0,
        activity: profile.activityLevel,
        trainingDays: profile.trainingDaysPerWeek,
      ),
      goal: GoalInput(
        type: now.goal.type,
        rateKgPerWeek: now.goal.rateKgPerWeek,
        overrideAck: now.goal.limitOverrideAck,
      ),
      current: now.targets,
      previousBurn: learnedBurn(checkIns, today),
    ),
  );
});

/// Whether this week's check-in still waits for an answer.
final checkInDueProvider = Provider.autoDispose.family<bool, String>((
  ref,
  today,
) {
  final mode = ref.watch(adaptiveModeProvider).value;
  final weekday = ref.watch(checkInDayProvider).value;
  final now = ref.watch(targetsInForceProvider(null));
  final pauses = ref.watch(pausesProvider).value;
  final checkIns = ref.watch(checkInsProvider).value;
  if (mode == null ||
      mode == AdaptiveMode.off ||
      weekday == null ||
      now == null ||
      pauses == null ||
      checkIns == null) {
    return false;
  }
  return checkInDue(
    today: today,
    weekday: weekday,
    goalStart: now.goal.startDate,
    lastCheckIn: checkIns
        .where((a) => a.goalId == now.goal.id)
        .firstOrNull
        ?.date,
    resumed: resumedOn(pauses),
    paused: currentPause(pauses) != null,
  );
});

/// In Automatic mode, applies this week's check-in once it's due and has
/// enough data. An odd estimate is left for the user to look at.
final autoCheckInProvider = FutureProvider.autoDispose.family<void, String>((
  ref,
  today,
) async {
  if (ref.watch(adaptiveModeProvider).value != AdaptiveMode.automatic) return;
  if (!ref.watch(checkInDueProvider(today))) return;
  final c = ref.watch(checkInProvider(today));
  final goal = ref.watch(targetsInForceProvider(null))?.goal;
  if (goal == null || c?.estimate == null) return;
  if (c!.reason == CheckInReason.oddEstimate) return;
  await ref
      .watch(databaseProvider)
      .recordCheckIn(
        c,
        goalId: goal.id,
        today: today,
        outcome: CheckInOutcome.auto,
      );
});

/// Whether Settings shows the tools for testing the app ([isDevBuild]).
final devToolsProvider = Provider<bool>((ref) => isDevBuild);

/// What Today says about adaptive targets, one thing at a time.
sealed class AdaptiveNote {
  const AdaptiveNote();
}

/// The check-in can be answered.
class CheckInReady extends AdaptiveNote {
  const CheckInReady();
}

/// The check-in is due, but there's too little data.
class CheckInWaiting extends AdaptiveNote {
  const CheckInWaiting(this.checkIn);
  final CheckIn checkIn;
}

/// Automatic mode changed the targets.
class TargetsUpdated extends AdaptiveNote {
  const TargetsUpdated(this.adjustment);
  final TargetAdjustment adjustment;
}

/// Nothing logged since [since].
class SuggestPause extends AdaptiveNote {
  const SuggestPause(this.since);
  final String since;
}

/// Paused, asked about once a week on the check-in day.
class StillPaused extends AdaptiveNote {
  const StillPaused(this.pause);
  final AdaptivePause pause;
}

final adaptiveNoteProvider = Provider.autoDispose.family<AdaptiveNote?, String>(
  (ref, today) {
    final mode = ref.watch(adaptiveModeProvider).value;
    if (mode == null || mode == AdaptiveMode.off) return null;

    if (ref.watch(checkInDueProvider(today))) {
      final c = ref.watch(checkInProvider(today));
      if (c == null) return null;
      if (c.estimate == null) return CheckInWaiting(c);
      // Otherwise Automatic is about to apply it.
      if (mode == AdaptiveMode.ask || c.reason == CheckInReason.oddEstimate) {
        return const CheckInReady();
      }
      return null;
    }

    final pauses = ref.watch(pausesProvider).value ?? const [];
    final pause = currentPause(pauses);
    if (pause != null) {
      final weekday = ref.watch(checkInDayProvider).value;
      return weekday == DateTime.parse(today).weekday &&
              pause.startDate.compareTo(today) < 0
          ? StillPaused(pause)
          : null;
    }

    final a = ref.watch(targetsInForceProvider(null))?.adjustment;
    if (a != null &&
        a.outcome == CheckInOutcome.auto &&
        (a.kcalTarget != a.oldKcal || a.proteinG != a.oldProteinG) &&
        daysBetween(a.date, today) < 7) {
      final seen = ref.watch(_metaProvider(seenUpdateKey));
      if (seen.hasValue && seen.value != a.id) return TargetsUpdated(a);
    }

    final since = emptySince(
      ref.watch(_lastLoggedDayProvider(today)).value,
      today,
      resumed: resumedOn(pauses),
    );
    if (since != null) {
      final seen = ref.watch(_metaProvider(seenPauseNudgeKey));
      if (seen.hasValue && seen.value != since) return SuggestPause(since);
    }
    return null;
  },
);

// --- Meal plans ------------------------------------------------------------

/// Saved meal plans, newest first.
final plansProvider = StreamProvider<List<MealPlan>>(
  (ref) => ref.watch(databaseProvider).watchPlans(),
);

final followedPlanProvider = StreamProvider<MealPlan?>(
  (ref) => ref.watch(databaseProvider).watchFollowedPlan(),
);

final planItemsProvider = StreamProvider.family<List<MealPlanItem>, String>(
  (ref, planId) => ref.watch(databaseProvider).watchPlanItems(planId),
);

/// Foods ticked off a saved plan's shopping list this week. Auto-disposed,
/// so opening the list again after Monday starts re-checks the week (the
/// stored row doesn't change at midnight, so the stream wouldn't).
final planTicksProvider = StreamProvider.autoDispose
    .family<Set<String>, String>(
      (ref, planId) => ref.watch(databaseProvider).watchPlanTicks(planId),
    );

final planLeaveOutProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(databaseProvider).watchPlanLeaveOut(),
);

/// Foods the planner can use, with today's prices.
final planFoodsProvider = FutureProvider<List<PlanFood>>((ref) async {
  final book = await ref.watch(priceBookProvider.future);
  return ref.watch(databaseProvider).planFoods(book);
});

/// A saved plan with today's prices and targets.
final weekPlanProvider = FutureProvider.family<WeekPlan, String>((
  ref,
  planId,
) async {
  final rows = await ref.watch(planItemsProvider(planId).future);
  final foods = await ref.watch(planFoodsProvider.future);
  final byId = {for (final f in foods) f.id: f};
  final missing = {
    for (final r in rows)
      if (r.foodId case final id? when !byId.containsKey(id)) id,
  };
  if (missing.isNotEmpty) {
    final book = await ref.watch(priceBookProvider.future);
    final db = ref.watch(databaseProvider);
    for (final f in await (db.select(
      db.foods,
    )..where((f) => f.id.isIn(missing))).get()) {
      // No price today: planned, but not costed.
      byId[f.id] = PlanFood(
        food: f,
        quote:
            book.quoteFor(f) ??
            const PriceQuote(
              level: PriceLevel.personal,
              rm: 0,
              unitGrams: 1000,
              unitLabel: 'kg',
              date: '1970-01-01',
            ),
      );
    }
  }
  return planFromRows(
    rows,
    byId,
    (w) =>
        ref.watch(dayTargetsProvider(w)) ??
        const DayTargets(kcal: 0, proteinG: 0, carbG: 0, fatG: 0),
  );
});

/// The states behind a saved plan, for telling a failed load from a slow
/// one. [weekPlanProvider] alone isn't enough: while something it awaits is
/// being retried, that provider's `.future` stays pending, so the plan only
/// shows as loading.
List<AsyncValue<Object?>> watchWeekPlanLoad(WidgetRef ref, String planId) => [
  ref.watch(weekPlanProvider(planId)),
  ref.watch(planItemsProvider(planId)),
  ref.watch(planFoodsProvider),
  ref.watch(priceBookProvider),
];
