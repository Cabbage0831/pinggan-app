# ADR 0006: Adaptive calorie targets

- Status: accepted
- Date: 24 Dec 2026
- Context: PR `adaptive-targets` (plan: project file
  `plans/ADAPTIVE_TARGETS_PLAN.md`). How the maths works and how well:
  [adaptive-targets.md](../adaptive-targets.md)

## Context

Targets came from a formula once, at onboarding, and stayed put. A formula can be
10% or more off for one person, and only their own data can tell.

## Decisions

1. **Average intake minus the weight trend**, over 28 days. It needs nothing the app
   didn't already have.
2. **Blend, then cap.** Each check-in moves at most halfway to the month's
   measurement, and the target at most 200 kcal. Halfway damps noise in the
   estimate; the cap keeps a week's change easy to follow.
3. **A history table, not an edited goal.** `target_adjustments` (schema 7) holds each
   check-in's inputs, old and new targets and outcome. `targetsOn(date)` gives the
   target for any day, so Undo is a change of outcome and old charts stay true.
4. **Missing days are missing, not zero.** Only complete days count, `day_marks` holds
   Skipped meals and "Didn't Log Everything", and `adaptive_pauses` holds breaks.
   After a pause the window starts again, because a trend can't run across days
   whose meals are left out.
5. **Ask by default.** Automatic is opt-in, has Undo, and still asks when the measurement
   is over 30% away from the formula.
6. **A new goal keeps the learned burn.** Changing from a cut to a bulk doesn't change
   what the body burns. Estimates over 90 days old are dropped, and so is one more
   than 30% off the formula, unless the user went with it.
7. **The maths is pure functions**, tested on simulated people whose burn is known.

## Options not taken

- **A Kalman filter** over daily weight and intake: a better use of the data, but hard to
  explain on a "How did we get this?" screen, and the simulation is already within a
  few percent.
- **Correcting for under-logging:** can't be told apart from a lower burn, and
  doesn't need to be, since the target is in logged calories too.
- **Counting half-logged days** by scaling them up: invents data.

## Consequences

- A big change takes a few check-ins to arrive.
- People who rarely log dinner, or never weigh in, never get a check-in. Today's card
  tells them what's missing.
- Backups carry the new tables, and older app versions can't restore them.
