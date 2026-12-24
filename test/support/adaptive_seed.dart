import 'package:drift/drift.dart' show Value;
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/data/progress_queries.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/domain/adaptive.dart';
import 'package:pinggan_app/domain/nutrition.dart';

/// Four weeks into a half-a-kilo cut on 2,100 kcal that's going too
/// slowly: exactly 2,100 eaten a day for the first [loggedDays] days
/// (three meals of RM 5), losing 0.2 kg a week, a weigh-in every other
/// day. [swing] moves the weigh-ins off the line, for screenshots.
Future<void> seedCut(
  AppDatabase db, {
  required String today,
  int loggedDays = 28,
  double Function(int day)? swing,
  double Function(int day)? eats,
}) async {
  final from = addDays(today, -adaptiveWindowDays);
  await db.saveOnboarding(
    profile: ProfilesCompanion.insert(
      sex: Sex.male,
      birthYear: 2002,
      heightCm: 173,
      activityLevel: ActivityLevel.mostlySitting,
      trainingDaysPerWeek: 4,
      state: 'Selangor',
      district: 'Petaling',
    ),
    goal: GoalsCompanion.insert(
      type: GoalType.cut,
      rateKgPerWeek: 0.5,
      kcalTarget: 2100,
      proteinG: 150,
      carbG: 222,
      fatG: 68,
      startDate: from,
    ),
    weight: BodyMetricsCompanion.insert(date: from, weightKg: 75),
  );
  for (var i = 0; i <= adaptiveWindowDays; i += 2) {
    final kg = 75 - 0.2 / 7 * i + (swing?.call(i) ?? 0);
    await db.saveWeight(date: addDays(from, i), kg: kg);
  }
  final food = await db.addLabelFood(
    name: 'Nasi campur',
    values: const Per100g(kcal: 175, proteinG: 12, carbG: 18, fatG: 6),
  );
  for (var i = 0; i < loggedDays; i++) {
    for (final slot in mainMeals) {
      final kcal = (eats?.call(i) ?? 2100) / 3;
      await db
          .into(db.mealEntries)
          .insert(
            MealEntriesCompanion.insert(
              date: addDays(from, i),
              slot: slot,
              foodId: Value(food.id),
              name: food.name,
              grams: 400,
              kcal: kcal,
              proteinG: 48,
              carbG: 74,
              fatG: 23,
              costRm: const Value(5),
            ),
          );
    }
  }
}
