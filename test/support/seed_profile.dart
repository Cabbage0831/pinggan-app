import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/queries.dart';

/// A finished onboarding: a profile in Selangor, a maintain goal and one
/// weigh-in on [day] ("2026-12-12").
Future<void> seedProfile(AppDatabase db, {String day = '2026-12-12'}) =>
    db.saveOnboarding(
      profile: ProfilesCompanion.insert(
        sex: Sex.female,
        birthYear: 1999,
        heightCm: 160,
        activityLevel: ActivityLevel.onFeetSome,
        trainingDaysPerWeek: 3,
        state: 'Selangor',
        district: 'Petaling',
      ),
      goal: GoalsCompanion.insert(
        type: GoalType.maintain,
        rateKgPerWeek: 0,
        kcalTarget: 2000,
        proteinG: 120,
        carbG: 230,
        fatG: 65,
        startDate: day,
      ),
      weight: BodyMetricsCompanion.insert(date: day, weightKg: 60),
    );
