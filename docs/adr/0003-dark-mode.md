# ADR 0003: Dark mode, two accent shades per tab, setting in AppMeta

- Status: accepted
- Date: 20 Dec 2026
- Context: item 18 redesign, PR 9 `dark-mode` (plan: project file
  `plans/DARK_MODE_PLAN.md`); builds on ADR 0001

## Context

ADR 0001 put every screen colour behind `PingganColors`, with a dark
instance already written and contrast-tested, but the app forced
`ThemeMode.light`. Three things were still light-only:

- The five **tab accents** were tuned for white. On the dark card
  (`#171C1B`) their text is only 2.3 to 3.3:1.
- The theme set every `onPrimary` / `onError` to white, and 17 places in
  `lib/features` used `Colors.white` for text on the tab-coloured cards.
- Nothing stored a theme choice.

## Options for the accents

1. **Keep the deep accents in dark.** No new colours, but text, chips and
   nav icons fail 4.5:1 on every tab.
2. **Use light accents everywhere in dark** (Material 3's usual rule:
   light `primary`, dark `onPrimary`). Every pair passes, but the big
   Workout and label cards become bright slabs at night.
3. **Split by size** *(chosen)*: small things (text, icons, chips,
   outlines, filled buttons) use a light shade with dark ink on it; the
   big accent cards keep the deep colour with white text in both themes.

## Decision

Option 3.

- `TabAccent` has a dark trio (`darkColor`, `darkSoft`, `darkLight`), and
  `shades(brightness)` gives the right set. `buildAppTheme(accent,
  brightness)` builds both themes from it.
- The deep card colour is `ColorScheme.primaryFixed` with
  `onPrimaryFixed` text, so the cards ask the scheme instead of checking
  brightness. `accentCardGradient` is built from it.
- New tokens `onAccentCard`, `onDanger`, `onHighlight`, `highlightBorder`
  replace the white literals. The highlight card gets an edge in dark,
  where it would otherwise match the page.
- **Setting:** AppMeta key `theme_mode` (`light` / `dark`, absent =
  System), backed up like Haptics. No schema change, no new package.
- **No wrong-theme flash:** `main()` reads the setting once before
  `runApp` and seeds `initialThemeChoiceProvider`; the live stream takes
  over once it arrives.
- **Status bar:** an `AnnotatedRegion<SystemUiOverlayStyle>` in
  `MaterialApp.builder`, because the home tabs have no `AppBar`.

## Consequences

- Each tab has two accent shades to keep in step. `test/theme_test.dart`
  checks every pair for both themes, so a new shade that fails contrast
  fails the build.
- `test/theme/tokens_test.dart` now also fails on `Colors.white` or
  `Colors.black` in `lib/features`. Screens use a token or the scheme's
  `onPrimary` / `onPrimaryFixed`.
- 10 dark golden screenshots (`*_dark.png`) sit beside the light ones.
  The other light shots (scrolled, large text, empty) have no dark copy:
  layout doesn't change with the theme, and doubling every shot would
  double the PNGs each UI PR updates.
- Reading the setting before `runApp` adds one small query before the first
  frame. If that read fails, the app follows the phone, and the start-up
  screen shows the database error as before.
