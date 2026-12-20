import 'package:clock/clock.dart';
import 'package:drift/drift.dart';

import '../domain/meal_planner.dart';
import '../domain/pricing.dart';
import '../domain/splits.dart';
import '../domain/targets.dart';
import 'database.dart';
import 'food_queries.dart';
import 'queries.dart';
import 'settings_queries.dart';

/// AppMeta key for foods the planner must leave out, comma-separated IDs
/// (item 14). A setting: it goes in backups.
const planLeaveOutKey = 'plan_leave_out';

/// AppMeta key prefix for a plan's ticked shopping-list foods:
/// `plan_ticks:<plan ID>` holds `<Monday>|id,id` (item 18, PR 8). Ticks
/// belong to one week's shop, so they clear when a new week starts, and
/// they stay on the phone (not in backups).
const planTicksKeyPrefix = 'plan_ticks:';

/// Ate Out meals needed before their average replaces the placeholder
/// for a meal eaten out (Law, 12 Dec, C1).
const eatingOutMinMeals = 3;

/// Saved meal plans and what the planner works from (roadmap item 14).
extension PlanQueries on AppDatabase {
  /// Saved plans, newest first.
  Stream<List<MealPlan>> watchPlans() =>
      (select(mealPlans)
            ..where((p) => p.deleted.equals(false))
            ..orderBy([(p) => OrderingTerm.desc(p.createdAt)]))
          .watch();

  /// The plan being followed, or null.
  Stream<MealPlan?> watchFollowedPlan() =>
      (select(mealPlans)
            ..where((p) => p.deleted.equals(false) & p.followed.equals(true))
            ..limit(1))
          .watchSingleOrNull();

  Stream<List<MealPlanItem>> watchPlanItems(String planId) =>
      (select(mealPlanItems)
            ..where((i) => i.planId.equals(planId))
            ..orderBy([
              (i) => OrderingTerm.asc(i.weekday),
              (i) => OrderingTerm.asc(i.position),
            ]))
          .watch();

  /// Saves [plan] under [name]; with [follow], it becomes the plan
  /// followed. Returns the new plan's ID.
  Future<String> savePlan(String name, WeekPlan plan, {bool follow = false}) =>
      transaction(() async {
        if (follow) await _unfollowAll();
        final row = await into(mealPlans).insertReturning(
          MealPlansCompanion.insert(name: name, followed: Value(follow)),
        );
        await _writeItems(row.id, plan);
        return row.id;
      });

  /// Puts [plan] in place of a saved plan's meals (after a swap).
  Future<void> replacePlanItems(String planId, WeekPlan plan) => transaction(
    () async {
      await (delete(mealPlanItems)..where((i) => i.planId.equals(planId))).go();
      await _writeItems(planId, plan);
      await _touch(planId);
    },
  );

  Future<void> _writeItems(String planId, WeekPlan plan) async {
    await batch((b) {
      for (final day in plan.days) {
        for (final MapEntry(key: slot, value: items) in day.meals.entries) {
          for (final (i, item) in items.indexed) {
            final out = item.eatingOut;
            b.insert(
              mealPlanItems,
              MealPlanItemsCompanion.insert(
                planId: planId,
                weekday: day.weekday,
                slot: slot,
                position: Value(i),
                foodId: Value(item.food?.id),
                grams: item.grams,
                eatingOutKcal: Value(out?.kcal),
                eatingOutProteinG: Value(out?.proteinG),
                eatingOutPriceRm: Value(out?.priceRm),
              ),
            );
          }
        }
      }
    });
  }

  Future<void> _touch(String planId) =>
      (update(mealPlans)..where((p) => p.id.equals(planId))).write(
        MealPlansCompanion(updatedAt: Value(clock.now())),
      );

  Future<void> _unfollowAll() =>
      (update(mealPlans)..where((p) => p.followed.equals(true))).write(
        MealPlansCompanion(
          followed: const Value(false),
          updatedAt: Value(clock.now()),
        ),
      );

  /// Follows [planId] (B9: one at a time), or none when null.
  Future<void> followPlan(String? planId) => transaction(() async {
    await _unfollowAll();
    if (planId == null) return;
    await (update(mealPlans)..where((p) => p.id.equals(planId))).write(
      MealPlansCompanion(
        followed: const Value(true),
        updatedAt: Value(clock.now()),
      ),
    );
  });

  Future<void> renamePlan(String planId, String name) =>
      (update(mealPlans)..where((p) => p.id.equals(planId))).write(
        MealPlansCompanion(name: Value(name), updatedAt: Value(clock.now())),
      );

  /// Deletes a plan (kept as a tombstone for sync, like other records),
  /// and its shopping-list ticks.
  Future<void> deletePlan(String planId) => transaction(() async {
    await (update(mealPlans)..where((p) => p.id.equals(planId))).write(
      MealPlansCompanion(
        deleted: const Value(true),
        followed: const Value(false),
        updatedAt: Value(clock.now()),
      ),
    );
    await setPlanTicks(planId, const {});
  });

  /// Every food the planner may use, priced with [book]: plannable foods
  /// that have a price, each with its first natural serving.
  Future<List<PlanFood>> planFoods(PriceBook book) async {
    final all = await (select(
      foods,
    )..where((f) => f.deleted.equals(false))).get();
    final servings = await select(foodServings).get();
    final firstServing = <String, FoodServing>{};
    for (final s in servings) {
      firstServing.putIfAbsent(s.foodId, () => s);
    }
    return [
      for (final f in all)
        if (plannable(f))
          if (book.quoteFor(f) case final q?)
            PlanFood(food: f, quote: q, serving: firstServing[f.id]),
    ];
  }

  /// Logs the planned foods of one meal on [day] (Today's Plan view).
  /// Meals eaten out aren't logged here: what was eaten is logged as usual.
  Future<int> logPlannedMeal(
    String day,
    MealSlot slot,
    List<PlanItem> items,
    PriceBook book,
  ) async {
    var n = 0;
    await transaction(() async {
      for (final i in items) {
        final f = i.food;
        if (f == null) continue;
        await logFood(
          food: f.food,
          day: day,
          slot: slot,
          grams: i.grams,
          book: book,
        );
        n++;
      }
    });
    return n;
  }

  /// What a meal eaten out is expected to be: the average of the Ate Out
  /// meals of the last 4 weeks (a meal with a dish eaten out, or with a
  /// price paid), or the placeholder with fewer than [eatingOutMinMeals]
  /// (C1).
  Future<EatingOut> eatingOutAverage({DateTime? today}) async {
    final now = today ?? clock.now();
    final from = isoDay(DateTime(now.year, now.month, now.day - 27));
    final to = isoDay(now);
    final entries =
        await (select(mealEntries)..where(
              (e) => e.deleted.equals(false) & e.date.isBetweenValues(from, to),
            ))
            .get();
    final payments = {
      for (final p
          in await (select(mealPayments)..where(
                (p) =>
                    p.deleted.equals(false) & p.date.isBetweenValues(from, to),
              ))
              .get())
        (p.date, p.slot): p,
    };
    final dishes = {
      for (final f in await (select(
        foods,
      )..where((f) => f.kind.equalsValue(FoodKind.dish))).get())
        f.id,
    };
    final meals = <(String, MealSlot), List<MealEntry>>{};
    for (final e in entries) {
      final key = (e.date, e.slot);
      final paid = payments[key]?.id;
      final out =
          (e.foodId != null && dishes.contains(e.foodId) && e.costRm != null) ||
          (paid != null && e.mealPaymentId == paid);
      if (out) meals.putIfAbsent(key, () => []).add(e);
    }
    if (meals.length < eatingOutMinMeals) return EatingOut.placeholder;
    var kcal = 0.0, protein = 0.0, price = 0.0;
    for (final MapEntry(key: key, value: list) in meals.entries) {
      kcal += list.fold(0.0, (a, e) => a + e.kcal);
      protein += list.fold(0.0, (a, e) => a + e.proteinG);
      price +=
          payments[key]?.priceRm ??
          list.fold(0.0, (a, e) => a + (e.costRm ?? 0));
    }
    final n = meals.length;
    return EatingOut(
      kcal: (kcal / n / 10).round() * 10,
      proteinG: (protein / n).roundToDouble(),
      priceRm: (price / n * 10).round() / 10,
    );
  }

  /// Foods the planner leaves out.
  Stream<Set<String>> watchPlanLeaveOut() =>
      watchMeta(planLeaveOutKey).map(_parseIds);

  Future<Set<String>> readPlanLeaveOut() async =>
      _parseIds(await readMeta(planLeaveOutKey));

  Future<void> setPlanLeaveOut(Set<String> ids) =>
      writeMeta(planLeaveOutKey, ids.isEmpty ? null : ids.join(','));

  /// The foods ticked off [planId]'s shopping list this week.
  Stream<Set<String>> watchPlanTicks(String planId) =>
      watchMeta('$planTicksKeyPrefix$planId').map(_thisWeeksTicks);

  /// Ticks [ids] off [planId]'s shopping list for this week; none clears
  /// them.
  Future<void> setPlanTicks(String planId, Set<String> ids) => writeMeta(
    '$planTicksKeyPrefix$planId',
    ids.isEmpty ? null : '${_thisMonday()}|${ids.join(',')}',
  );

  /// Ticks [id] off [planId]'s shopping list this week, or unticks it. It
  /// starts from what's stored, not from a set the screen holds, so last
  /// week's ticks can't be saved again as this week's.
  Future<void> togglePlanTick(String planId, String id) =>
      transaction(() async {
        final ticks = _thisWeeksTicks(
          await readMeta('$planTicksKeyPrefix$planId'),
        );
        await setPlanTicks(
          planId,
          ticks.contains(id) ? ticks.difference({id}) : {...ticks, id},
        );
      });

  /// "More on Training Days" (Goal setting, C3).
  Future<void> setMoreOnTrainingDays(bool on) =>
      (update(profiles)..where((p) => p.id.equals(1))).write(
        ProfilesCompanion(
          moreOnTrainingDays: Value(on),
          updatedAt: Value(clock.now()),
        ),
      );
}

String _thisMonday() => isoDay(mondayOf(clock.now()));

/// The IDs in a stored `<Monday>|id,id`, or none when they're from an
/// earlier week.
Set<String> _thisWeeksTicks(String? stored) {
  if (stored == null) return {};
  final bar = stored.indexOf('|');
  if (bar < 0 || stored.substring(0, bar) != _thisMonday()) return {};
  return _parseIds(stored.substring(bar + 1));
}

Set<String> _parseIds(String? s) =>
    s == null || s.isEmpty ? {} : s.split(',').toSet();

/// Builds a [WeekPlan] from saved rows: every weekday, with each day's
/// meals in order.
WeekPlan planFromRows(
  List<MealPlanItem> rows,
  Map<String, PlanFood> foods,
  DayTargets Function(int weekday) targets,
) {
  final days = <PlanDay>[];
  for (var w = 1; w <= 7; w++) {
    final meals = <MealSlot, List<PlanItem>>{};
    for (final r in rows.where((r) => r.weekday == w)) {
      final list = meals.putIfAbsent(r.slot, () => []);
      if (r.foodId case final id?) {
        final f = foods[id];
        if (f != null) list.add(PlanItem.food(food: f, grams: r.grams));
      } else {
        list.add(
          PlanItem.eatingOut(
            EatingOut(
              kcal: r.eatingOutKcal ?? 0,
              proteinG: r.eatingOutProteinG ?? 0,
              priceRm: r.eatingOutPriceRm ?? 0,
            ),
          ),
        );
      }
    }
    final ordered = {
      for (final s in planSlots)
        if (meals.containsKey(s)) s: meals[s]!,
    };
    days.add(PlanDay(weekday: w, targets: targets(w), meals: ordered));
  }
  return WeekPlan(days);
}
