/// The first things to try in the app, in the order the card lists them.
enum GettingStartedStep { logFood, snapMeal, finishWorkout, weighInAgain }

/// The Getting Started card on Today: a new user's first steps, ticked off
/// from what they have logged.
class GettingStarted {
  GettingStarted._(this.steps, this.done);

  /// The card for someone who has [done] these steps. Steps that don't
  /// apply are left out: a workout for someone who doesn't train ([trains]),
  /// a meal photo on a build without the scanner ([canSnap]).
  factory GettingStarted.of({
    required Set<GettingStartedStep> done,
    required bool trains,
    required bool canSnap,
  }) {
    final steps = [
      for (final s in GettingStartedStep.values)
        if (switch (s) {
          GettingStartedStep.logFood || GettingStartedStep.weighInAgain => true,
          GettingStartedStep.snapMeal => canSnap,
          GettingStartedStep.finishWorkout => trains,
        })
          s,
    ];
    return GettingStarted._(steps, done.intersection(steps.toSet()));
  }

  final List<GettingStartedStep> steps;
  final Set<GettingStartedStep> done;

  /// Nothing left to do, so the card has no more use.
  bool get finished => done.length == steps.length;
}
