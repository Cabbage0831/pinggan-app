import 'package:clock/clock.dart';
import 'package:drift/drift.dart';

import '../domain/splits.dart';
import 'database.dart';
import 'progress_queries.dart';
import 'queries.dart';

/// AppMeta key for the sets-per-muscle range, stored as "10-20".
const setsRangeKey = 'sets_per_week';

/// AppMeta key for the user's own shop's name (see [saveFavouriteShop]).
const ownShopKey = 'own_shop_name';

/// AppMeta key for the last budget alert sent, "YYYY-MM-DD:80" (the week's
/// Monday and the level), so each level alerts once a week.
const budgetAlertKey = 'budget_alert_sent';

/// AppMeta key for haptics: "off" when turned off, absent when on.
const hapticsKey = 'haptics';

/// AppMeta key for the theme: "light" or "dark", absent to follow the phone.
const themeKey = 'theme_mode';

/// AppMeta key for the app's own Reduce Motion: "on" when turned on,
/// absent to follow the phone.
const reduceMotionKey = 'reduce_motion';

/// The stored value of [reduceMotionKey] as on/off; anything but "on"
/// follows the phone.
bool parseReduceMotion(String? v) => v == 'on';

/// [on] as stored under [reduceMotionKey]; null (no row) when off.
String? reduceMotionValue({required bool on}) => on ? 'on' : null;

/// The Theme setting (Settings → App).
enum ThemeChoice { system, light, dark }

/// The stored value of [themeKey] as a [ThemeChoice]; anything else
/// (absent, or from a newer app) follows the phone.
ThemeChoice parseThemeChoice(String? v) => switch (v) {
  'light' => ThemeChoice.light,
  'dark' => ThemeChoice.dark,
  _ => ThemeChoice.system,
};

/// [c] as stored under [themeKey]; null (no row) for System.
String? themeChoiceValue(ThemeChoice c) => switch (c) {
  ThemeChoice.system => null,
  ThemeChoice.light => 'light',
  ThemeChoice.dark => 'dark',
};

extension SettingsQueries on AppDatabase {
  Stream<String?> watchMeta(String key) => (select(
    appMeta,
  )..where((m) => m.key.equals(key))).watchSingleOrNull().map((m) => m?.value);

  Future<String?> readMeta(String key) => (select(
    appMeta,
  )..where((m) => m.key.equals(key))).getSingleOrNull().then((m) => m?.value);

  /// Sets [key] to [value]; null removes it.
  Future<void> writeMeta(String key, String? value) async {
    if (value == null) {
      await (delete(appMeta)..where((m) => m.key.equals(key))).go();
    } else {
      await into(
        appMeta,
      ).insertOnConflictUpdate(AppMetaCompanion.insert(key: key, value: value));
    }
  }

  /// The sets-per-muscle range (FR-SPLIT-5), 10–20 until changed.
  Stream<SetsRange> watchSetsRange() =>
      watchMeta(setsRangeKey).map(parseSetsRange);

  Future<void> saveSetsRange(SetsRange r) => writeMeta(
    setsRangeKey,
    r == defaultSetsRange ? null : '${r.low}-${r.high}',
  );

  /// Whether the phone buzzes when a set is saved and rest ends. On until
  /// turned off.
  Stream<bool> watchHapticsOn() => watchMeta(hapticsKey).map((v) => v != 'off');

  Future<void> saveHapticsOn(bool on) =>
      writeMeta(hapticsKey, on ? null : 'off');

  /// The Theme setting, System until changed.
  Stream<ThemeChoice> watchThemeChoice() =>
      watchMeta(themeKey).map(parseThemeChoice);

  Future<ThemeChoice> readThemeChoice() =>
      readMeta(themeKey).then(parseThemeChoice);

  Future<void> saveThemeChoice(ThemeChoice c) =>
      writeMeta(themeKey, themeChoiceValue(c));

  /// The app's own Reduce Motion, off (following the phone) until turned
  /// on.
  Stream<bool> watchReduceMotion() =>
      watchMeta(reduceMotionKey).map(parseReduceMotion);

  Future<bool> readReduceMotion() =>
      readMeta(reduceMotionKey).then(parseReduceMotion);

  Future<void> saveReduceMotion({required bool on}) =>
      writeMeta(reduceMotionKey, reduceMotionValue(on: on));

  Future<void> _updateProfile(ProfilesCompanion values) =>
      (update(profiles)..where((p) => p.id.equals(1))).write(
        values.copyWith(updatedAt: Value(clock.now())),
      );

  /// The weekly food budget (FR-COST-12); null for none.
  Future<void> saveBudget(double? rm) =>
      _updateProfile(ProfilesCompanion(weeklyBudgetRm: Value(rm)));

  /// Where the user buys food (FR-ACC-7). The favourite shop stays: its
  /// prices download from its own state wherever the user lives.
  Future<void> saveArea(String state, String district) => _updateProfile(
    ProfilesCompanion(state: Value(state), district: Value(district)),
  );

  /// The shop whose PriceCatcher prices come first (FR-COST-3); null for
  /// none. With [ownName], the user's own shop, which PriceCatcher doesn't
  /// visit, takes its prices from [premiseCode] (e.g. another branch of
  /// the same chain).
  Future<void> saveFavouriteShop(int? premiseCode, {String? ownName}) =>
      transaction(() async {
        await _updateProfile(
          ProfilesCompanion(favouritePremiseCode: Value(premiseCode)),
        );
        final name = ownName?.trim();
        await writeMeta(
          ownShopKey,
          premiseCode == null || name == null || name.isEmpty ? null : name,
        );
      });

  /// The user's own shop's name, when the favourite shop stands in for it.
  Stream<String?> watchOwnShopName() => watchMeta(ownShopKey);

  /// PriceCatcher shops with recent prices, by name: the user's state's,
  /// and the favourite shop's state's when it's another.
  Stream<List<PcPremise>> watchShops() => (select(
    pcPremises,
  )..orderBy([(p) => OrderingTerm.asc(p.premise)])).watch();

  /// One PriceCatcher shop, or null when the price download no longer
  /// has it.
  Stream<PcPremise?> watchShop(int premiseCode) => (select(
    pcPremises,
  )..where((p) => p.premiseCode.equals(premiseCode))).watchSingleOrNull();

  /// The user's own foods (FR-LOG-11), for the count in Settings.
  Stream<int> watchMyFoodsCount() {
    final n = foods.id.count();
    return (selectOnly(foods)
          ..addColumns([n])
          ..where(
            foods.source.equalsValue(FoodSource.custom) &
                foods.deleted.equals(false),
          ))
        .map((r) => r.read(n) ?? 0)
        .watchSingle();
  }

  /// The user's standing prices (FR-COST-8) with their foods, by name.
  Stream<List<(PriceOverride, Food)>> watchPersonalPrices() {
    final q =
        select(priceOverrides)
            .join([innerJoin(foods, foods.id.equalsExp(priceOverrides.foodId))])
          ..where(priceOverrides.deleted.equals(false))
          ..orderBy([OrderingTerm.asc(foods.name)]);
    return q.watch().map(
      (rows) => [
        for (final r in rows) (r.readTable(priceOverrides), r.readTable(foods)),
      ],
    );
  }

  /// Drops a standing price, so the food goes back to PriceCatcher
  /// (kept as a tombstone for sync).
  Future<void> removePersonalPrice(String foodId) =>
      (update(priceOverrides)..where((o) => o.foodId.equals(foodId))).write(
        PriceOverridesCompanion(
          deleted: const Value(true),
          updatedAt: Value(clock.now()),
        ),
      );

  /// Saves edited body details, area and goal from Settings (FR-ACC-3, 4).
  /// A goal changed on the day it started replaces it; otherwise it starts
  /// a new goal from today and the old one stays in the history.
  Future<void> saveProfileAndGoal({
    required ProfilesCompanion profile,
    required GoalsCompanion goal,
    required double weightKg,
  }) => transaction(() async {
    final today = isoDay(clock.now());
    await _updateProfile(profile.copyWith(id: const Value.absent()));
    final active = await watchActiveGoal().first;
    if (active != null && active.startDate == today) {
      await (update(goals)..where((g) => g.id.equals(active.id))).write(
        goal.copyWith(
          id: const Value.absent(),
          startDate: Value(today),
          updatedAt: Value(clock.now()),
        ),
      );
    } else {
      await into(goals).insert(goal.copyWith(startDate: Value(today)));
    }
    await saveWeight(date: today, kg: weightKg);
  });

  /// Reminder rows as stored (FR-NOTIF-1, 2, 3, 4).
  Stream<List<Reminder>> watchReminders() => select(reminders).watch();

  /// Saves one reminder, or how it differs on [weekday] (1 = Monday). Rows
  /// are found by kind, slot and weekday: SQLite lets several NULL slots
  /// past the unique key, so this never inserts twice.
  Future<void> saveReminder(
    ReminderKind kind,
    MealSlot? slot, {
    int? weekday,
    required int minuteOfDay,
    required bool enabled,
  }) => transaction(() async {
    final existing = await (select(
      reminders,
    )..where((r) => _isReminder(r, kind, slot, weekday))).getSingleOrNull();
    final values = RemindersCompanion(
      minuteOfDay: Value(minuteOfDay),
      enabled: Value(enabled),
    );
    if (existing == null) {
      await into(reminders).insert(
        values.copyWith(
          kind: Value(kind),
          slot: Value(slot),
          weekday: Value(weekday),
        ),
      );
    } else {
      await (update(
        reminders,
      )..where((r) => r.id.equals(existing.id))).write(values);
    }
  });

  /// Turns off weigh-in reminders on [weekday], unless it's the last day
  /// on: checked here, since fast taps come before a screen has rebuilt.
  Future<void> turnOffWeighInDay(int weekday, {required int minuteOfDay}) =>
      transaction(() async {
        final otherDaysOff =
            await (select(reminders)..where(
                  (r) =>
                      r.kind.equalsValue(ReminderKind.weighIn) &
                      r.weekday.isNotNull() &
                      r.weekday.equals(weekday).not() &
                      r.enabled.equals(false),
                ))
                .get();
        if (otherDaysOff.length >= 6) return;
        await saveReminder(
          ReminderKind.weighIn,
          null,
          weekday: weekday,
          minuteOfDay: minuteOfDay,
          enabled: false,
        );
      });

  /// Puts [weekday] back to the reminder's usual time and switch.
  Future<void> clearReminderDay(ReminderKind kind, int weekday) => (delete(
    reminders,
  )..where((r) => _isReminder(r, kind, null, weekday))).go();

  Expression<bool> _isReminder(
    $RemindersTable r,
    ReminderKind kind,
    MealSlot? slot,
    int? weekday,
  ) =>
      r.kind.equalsValue(kind) &
      (slot == null ? r.slot.isNull() : r.slot.equalsValue(slot)) &
      (weekday == null ? r.weekday.isNull() : r.weekday.equals(weekday));
}

/// "12-18" → (low: 12, high: 18); anything unreadable is the default.
SetsRange parseSetsRange(String? s) {
  final parts = s?.split('-');
  if (parts == null || parts.length != 2) return defaultSetsRange;
  final low = int.tryParse(parts[0]);
  final high = int.tryParse(parts[1]);
  if (low == null || high == null) return defaultSetsRange;
  final r = (low: low, high: high);
  return isValidSetsRange(r) ? r : defaultSetsRange;
}
