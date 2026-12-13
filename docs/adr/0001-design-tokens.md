# ADR 0001: Design tokens in a ThemeExtension, screenshots as golden tests

- Status: accepted
- Date: 13 Dec 2026
- Context: the redesign plan (item 18, `REDESIGN_PLAN.md`), first PR `design-tokens`

## Context

Screens took colours straight from `AppColors`, a class of light-only
constants: 167 uses across `lib/features`, plus three raw hex values. That
blocked dark mode (every screen would need an `isDark` check) and let
colours drift. Material widgets also borrowed `ColorScheme.secondary`, which
was set to carbs blue, so the Logged/Plan toggle on Today turned carbs blue,
and the plan screen drew calories in blue while Progress drew them in teal.

We also had no way to see a screen without a phone, so visual regressions
could only be caught by hand.

## Options

1. **Keep `AppColors` and add `AppColorsDark`**, picking one with
   `Theme.of(context).brightness`. This is the smallest change, but every
   call site needs a branch, and nothing stops a new screen from using the
   wrong one.
2. **Map everything onto Material's `ColorScheme`.** This needs no new type,
   but the scheme has no slots for macros, receipts, price badges or the
   highlight card, so meanings would be squeezed into `tertiary`,
   `surfaceContainer…` and so on, and the names would stop saying what they
   are for.
3. **A `ThemeExtension<PingganColors>`** with named tokens (`kcal`,
   `protein`, `warning`, `userPriceBg`…), a light and a dark instance, read
   through `context.colors`. *(chosen)*

## Decision

Option 3, plus:

- **`ColorScheme.secondary` is the tab accent.** Macro colours only come
  from tokens, so no Material widget can pick up carbs blue.
- **`AppSpacing`, `AppMotion`, `AppIconSizes`** live beside the colours.
  `AppMotion.of(context, …)` returns zero when the phone asks for less
  motion, and the fill bars use it.
- **Tabular figures** on every text style, so numbers don't change width as
  they update.
- **`clock`** (dart.dev, already in the lock file through `flutter_test`) is
  now a direct dependency, and `clock.now()` replaces `DateTime.now()`, so
  tests can fix "today" with `withClock`.
- **Golden tests** (`test/goldens/`) render the main screens with the real
  fonts and a fixed date. Fonts render slightly differently on Windows,
  macOS and Linux, so they run on Linux only (CI and cloud), and are skipped
  elsewhere. Refresh them with `flutter test --update-goldens test/goldens`.

## Consequences

- Dark mode (PR `dark-mode`) only has to finish `PingganColors.dark` and
  switch `themeMode`. `test/theme/tokens_test.dart` already checks every
  text token at 4.5:1 in both palettes.
- A test fails if `lib/features` uses `AppColors.` or `Color(0x…)`, so the
  rule doesn't depend on reviewers remembering it.
- `context.colors` needs a `BuildContext`, so a few `const` widgets lost
  `const`. That costs a rebuild of a small subtree, which is negligible here.
- Golden PNGs change whenever a screen changes on purpose. That is the
  point: the PR diff shows the visual change.
