# ADR 0004: Motion, one reduced-motion flag, predictive back kept

- Status: accepted
- Date: 20 Dec 2026
- Context: item 18 redesign, PR 10 `motion-polish` (plan: project file
  `plans/MOTION_POLISH_PLAN.md`); builds on ADR 0001's `AppMotion` tokens

## Context

ADR 0001 added motion tokens (`AppMotion`) and `AnimatedFill`, which
already jumps when the phone's Remove animations is on. The rest of the
app had no motion polish and three problems:

- Only two widgets read the phone's setting, and there was no in-app
  Reduce Motion. Every new animation would need its own check.
- Pushed screens use Flutter's default on Android,
  `PredictiveBackPageTransitionsBuilder`: on Android 14+ the back swipe
  shows the previous screen peeking in. The redesign plan had proposed
  shared-axis transitions from the `animations` package for every push.
- The Ate Out sheet waited a guessed 250 ms for itself to close before
  Snap Meal opened its sheet.

## Decisions

1. **One flag at the root.** `MaterialApp.builder` folds the app's Reduce
   Motion into `MediaQuery.disableAnimations` (`motionMediaQuery`). Every
   animation, ours through `AppMotion.of` / `exitOf` / `reduced` and
   Flutter's own, reads that one flag. The setting can only turn motion
   down: when the phone asks for less, the app never asks for more.
2. **Keep predictive back for pushed screens.** Replacing it with
   shared-axis would remove the system back-swipe peek. When motion is
   reduced, `withMotionTransitions` swaps in a 150 ms fade.
3. **Swipe between the five tabs** (Law, 20 Dec, replacing a tab fade).
   The tabs are a `PageView` of kept-alive pages, so each keeps its scroll
   and data as the `IndexedStack` did. Each page gets its own tab colour,
   so a page sliding in isn't drawn in the old tab's colour until the
   swipe passes halfway. Tapping a tab further than one away jumps to its
   neighbour and slides one page, so the tabs in between never flash past.
   When motion is reduced, a tap jumps straight to the tab, but a swipe
   still follows the finger (it's direct manipulation). Sheets and pushed
   screens sit above the pages, so nothing swipes under them. Material's
   bottom-navigation guidance advises against sideways motion between
   tabs; Law chose it anyway. The clashes are handled: chart tooltips show
   on a tap or long press only (`ChartTip`), so a drag across a chart
   switches the tab instead of flashing a tooltip, and the chip rows scroll
   first.
   `animations` (Flutter team, BSD, 150/160 pub points, RM 0) is used only
   for the in-place fade-through on Today's Logged / Plan card.
4. **Count-ups only on the two receipts** (`CountUp`, `ReceiptLine.counting`).
   They never apply to numbers the user types. Screen readers hear only the
   final value. Added in PR 11 (onboarding): the Daily Target on Your Goal
   counts as the goal or pace changes, since it's the number that step
   exists to show.
5. **One celebration:** `ReceiptPrint` plays when a plan is saved. The
   buzz fires when the receipt lands, and the screen clears a pending flag
   there, so a rebuild in the middle of the print still plays it exactly
   once. Added in PR 11: the Welcome screen's sample receipt prints once,
   with no buzz (nothing was done yet to celebrate). Changed 21 Dec 2026:
   the rubber stamp (SAVED, SAMPLE) that landed after the print was
   removed at Law's request; the print slide stays.
6. **No guessed waits.** Ate Out awaits its sheet route's `completed`
   future. A test bans `.delayed(` and raw millisecond durations in
   `lib/features`, so timings stay in the tokens.

## Consequences

- A new animation picks up reduced motion for free if it takes its
  duration from `AppMotion.of`. Code that builds a controller itself must
  check `AppMotion.reduced` (as `TabFadeIn` and `ReceiptPrint` do).
- Bottom sheets and dialogs keep Flutter's own slide, even when motion is
  reduced. They're short, and replacing them would mean wrapping every
  `showModalBottomSheet` call.
- Widget tests that wait for something to appear must advance fake time
  while they wait (the shared `waitFor` helpers pump 50 ms a loop), or a
  tab slide never finishes. A tab is built only when it's first shown, so
  a test can't find another tab's widgets without opening it. A vertical
  drag over the tabs now loses touch slop to the page swipe, which moved
  `progress_scrolled.png` 20 dp.
- Widget tests that read a counted number need to pump `AppMotion.count`
  (or settle) first. Golden tests settle, so the goldens show final values
  and didn't change.
