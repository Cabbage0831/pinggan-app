import 'package:drift/drift.dart';

import '../domain/getting_started.dart';
import 'database.dart';
import 'settings_queries.dart';

/// AppMeta key for the Getting Started card: "on" from the end of
/// onboarding until the user hides or finishes it. Absent for anyone who
/// set the app up before the card existed, so an update doesn't show it to
/// them.
const gettingStartedKey = 'getting_started';

extension GettingStartedQueries on AppDatabase {
  Future<void> saveGettingStartedOn(bool on) =>
      writeMeta(gettingStartedKey, on ? 'on' : null);

  /// The steps done so far, read from the logs themselves, or null when
  /// the card is off. Setup saves a first weight, so weighing in again
  /// takes a second day's.
  Stream<Set<GettingStartedStep>?> watchGettingStarted() =>
      customSelect(
        'SELECT '
        'EXISTS(SELECT 1 FROM app_meta WHERE "key" = ?1 AND value = \'on\') '
        'AS is_on, '
        'EXISTS(SELECT 1 FROM meal_entries WHERE deleted = 0) AS logged, '
        'EXISTS(SELECT 1 FROM meal_entries WHERE deleted = 0 '
        'AND input_method = ?2) AS snapped, '
        'EXISTS(SELECT 1 FROM workout_sessions WHERE deleted = 0 '
        'AND finished_at IS NOT NULL) AS trained, '
        '(SELECT COUNT(*) FROM body_metrics WHERE deleted = 0) > 1 AS weighed',
        variables: [
          const Variable(gettingStartedKey),
          Variable(InputMethod.photo.name),
        ],
        readsFrom: {appMeta, mealEntries, workoutSessions, bodyMetrics},
      ).watchSingle().map(
        (r) => r.read<bool>('is_on')
            ? {
                if (r.read<bool>('logged')) GettingStartedStep.logFood,
                if (r.read<bool>('snapped')) GettingStartedStep.snapMeal,
                if (r.read<bool>('trained')) GettingStartedStep.finishWorkout,
                if (r.read<bool>('weighed')) GettingStartedStep.weighInAgain,
              }
            : null,
      );
}
