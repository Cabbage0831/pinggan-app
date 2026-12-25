# Pinggan

**A calorie, budget and strength-training tracker for Malaysian gym-goers on a budget.**
It knows what your food costs, so it can tell you how much protein each ringgit buys
and plan the cheapest week of meals that still hits your targets.

Free, no ads, no account. Android only. Data stays on the phone, with an optional
Google Drive backup.

[Download the latest APK](https://github.com/Cabbage0831/pinggan-releases/releases/latest)

<table>
  <tr>
    <td><img src="test/goldens/screens/welcome.png" width="200" alt="Welcome screen with a sample day receipt"></td>
    <td><img src="test/goldens/screens/today.png" width="200" alt="Today: calories, macros and money spent"></td>
    <td><img src="test/goldens/screens/log_food_best_value.png" width="200" alt="Log Food with Best Value foods"></td>
    <td><img src="test/goldens/screens/add_from_label_filled.png" width="200" alt="Nutrition label filled in from a photo"></td>
  </tr>
  <tr>
    <td><img src="test/goldens/screens/plan_meals.png" width="200" alt="Cheapest meal plan for the week"></td>
    <td><img src="test/goldens/screens/plan_shopping_dark.png" width="200" alt="Shopping list in dark mode"></td>
    <td><img src="test/goldens/screens/session.png" width="200" alt="Workout session with rest timer"></td>
    <td><img src="test/goldens/screens/progress.png" width="200" alt="Weight trend and protein per ringgit"></td>
  </tr>
</table>

The screenshots come from the golden tests in `test/goldens/`, so they're
regenerated from the real widgets and can't drift from the app.

## The problem

Calorie trackers treat food as numbers. A student trying to gain muscle on
RM 150 a week cares about something else too: what that chicken costs, and
whether tempeh would be cheaper for the same protein. The big trackers
(MyFitnessPal, Cronometer, MacroFactor) don't know any prices, don't know
Malaysian shops, and lock the useful features behind a subscription.

## What makes it different

- **It prices every meal.** Prices come from OpenDOSM PriceCatcher, the
  government's daily price survey of shops across Malaysia. You pick your shop,
  and Pinggan uses the nearest shop within 15 km that sells an item, then the
  district, state and national averages. Your own receipt prices override all of them.
- **It ranks food by protein per ringgit.** Log Food's Best Value filter ranks
  the foods that are at least 20% protein by grams of protein per RM, and the
  top quarter get a Good Value pill. Today shows what you spent and the protein
  it bought.
- **It plans the cheapest week that hits your targets.** An on-device
  linear-programming solver (simplex) picks foods and amounts for a 7-day plan
  that meets calories and protein for the least money. It gives more calories on
  training days and turns the plan into a shopping list grouped by shop.
- **It learns what you really burn.** Every week it compares what you ate with
  what your weight trend did, and offers a new calorie target that keeps you on
  your planned rate, with the working shown and the cost in RM a day. It runs on
  the phone, for free ([how it works and how well](docs/adaptive-targets.md)).
- **It's a strength-training log as well.** You get splits, sessions, a rest timer
  and progressive-overload suggestions with deloads, next to your food.
- **It has AI scanning that costs nothing.** You can photograph a nutrition label,
  or a plate of food, and Gemini fills in the numbers for you to review. It runs on
  free-tier quota through a proxy (see below).
- **It logs packs you know by barcode, offline.** Scan a pack once and tie it to its
  food; after that the barcode opens the food, ready to log, with no signal needed.
- **It's built for local food.** There are 297 foods, including local ones like
  kembung, tempeh and teh tarik, and search understands Malay names and typos
  ("ayam" finds chicken).

## Architecture

```mermaid
flowchart LR
  subgraph Phone["Android app (Flutter)"]
    UI["Screens<br/>lib/features"] --> State["Riverpod providers"]
    State --> Domain["Pure Dart logic<br/>lib/domain<br/>(simplex, targets, pricing, search)"]
    State --> Data["Drift / SQLite<br/>lib/data"]
  end

  subgraph GitHub["GitHub (free)"]
    Job["pinggan-prices<br/>nightly Python job<br/>(GitHub Actions, 5 AM MYT)"] --> Pages["GitHub Pages<br/>per-state price JSON"]
  end

  DOSM["OpenDOSM<br/>PriceCatcher parquet"] --> Job
  Pages -- "price sync every 20 h" --> Data

  Data -- "label / meal photo" --> Worker["Cloudflare Worker<br/>(holds the shared key)"]
  Worker -- "Flash-Lite first" --> Gemini["Gemini API<br/>free tier"]
  Data -- "with the user's own key" --> Gemini

  Data -- "optional backup" --> Drive["Google Drive<br/>app data folder"]
```

**Key decisions**

| Decision | Why | Trade-off |
| --- | --- | --- |
| **Offline-first, on-device SQLite (Drift)** instead of a backend | No server to pay for or secure; works in a pasar with no signal; no account needed | Sync across devices is a manual Drive backup, not live |
| **Price job as a separate repo publishing static JSON** | The full PriceCatcher dataset is cleaned once a night on free CI; phones only download small per-state files | Prices are up to a day old |
| **Gemini behind a Cloudflare Worker** | The API key never ships in the APK. Per-user Google sign-in was tested first, but it needed a paid Gemini plan | One shared free quota, so scans use Flash-Lite first (about 500 a day, against Flash's 20) and the app caps them at 20 a phone per day |
| **Optional bring-your-own Gemini key** | Each user's own free quota, kept in the Android Keystore; heavy users stop competing for the shared one | Two ways to reach Gemini, kept behind one `GeminiTransport` so the prompts exist once ([ADR 0005](docs/adr/0005-lite-first-scans-own-key.md)) |
| **Flash-Lite first for every scan, chosen by measuring four models** | As accurate as Flash on 10 weighed dishes and about 8 times faster, with 25 times the free quota | A small test on non-Malaysian food, to be repeated ([ADR 0009](docs/adr/0009-lite-first-everywhere.md)) |
| **Simplex solver written in Dart** | The planner runs offline in milliseconds, with no paid optimisation API | It's a plain LP with rounding afterwards, not a full integer solver |
| **Adaptive targets move halfway to each month's measurement**, by at most 200 kcal a week | One bad month can't swing the target; checked against simulated people whose real burn is known | Takes a few weeks to settle ([ADR 0006](docs/adr/0006-adaptive-targets.md)) |
| **Reminders are booked 14 days ahead and rebuilt when anything is logged** | They skip what's already done, with no server or background job | They stop after two weeks without opening the app, and the last one says so ([ADR 0007](docs/adr/0007-reminders.md)) |
| **Barcodes are read on the phone and matched only to the user's own foods** | Works in a shop with no signal, and never shows a stranger's wrong numbers | Each product has to be set up once, and the built-in reader makes the app bigger ([ADR 0008](docs/adr/0008-barcode-scanning.md)) |
| **Business logic in `lib/domain`, out of widgets** | Pure functions are fast to unit-test, and screens only render state | More files than a widget-only app |

Longer write-ups live in [`docs/adr/`](docs/adr/): design tokens and golden
tests, dev APK builds, dark mode, motion, how scans reach Gemini, adaptive
targets, reminders, barcode scanning, and choosing the scan model.

## Tech stack

- **App:** Flutter 3.50, Dart, Riverpod 3 (state), Drift (SQLite), fl_chart,
  Material 3 with a custom `ThemeExtension` (light and dark)
- **Data:** OpenDOSM PriceCatcher (CC BY 4.0), USDA FoodData Central, Singapore
  HPB SG FoodID; the nightly job is in Python and pandas
  ([pinggan-prices](https://github.com/Cabbage0831/pinggan-prices))
- **AI:** Gemini (Flash-Lite and Flash) through a Cloudflare Worker, or directly
  with the user's own key
- **Cloud (all free tiers):** GitHub Actions, GitHub Pages, Cloudflare Workers,
  Google Drive API
- **Quality:** 750+ unit, widget and golden tests, `flutter analyze` with
  zero issues, `dart format` enforced, accessibility checks (48 dp targets,
  200% text-size goldens, reduced motion)

## Run it

You need Flutter 3.50.1 and an Android phone or emulator.

```sh
flutter pub get
flutter run --flavor dev
```

That gives you the whole app except scanning. To turn on label and meal scans,
deploy your own Worker, copy `scan.env.example.json` to `scan.env.json`
(git-ignored), fill in its URL and token, and run:

```sh
flutter run --flavor dev --dart-define-from-file=scan.env.json
```

There are two flavors: `dev` ("Pinggan Dev", `my.pinggan.app.dev`) and `prod`
("Pinggan"). They install side by side.

**Checks, all expected to pass before a merge:**

```sh
dart format --set-exit-if-changed .
flutter analyze
flutter test
```

Golden tests run on Linux only, because font rendering differs between platforms.

### Dev builds on the phone

Run the **Dev APK** workflow by hand (Actions tab > Dev APK > Run workflow,
pick a branch). It builds the dev app on GitHub Actions and updates the
**dev-latest** pre-release. Nothing builds on push or merge. On the phone, open
<https://github.com/Cabbage0831/pinggan-app/releases/tag/dev-latest> and tap
`pinggan-dev.apk`. It installs over the existing dev app and keeps its data.

It needs two repository secrets, `DEBUG_KEYSTORE_BASE64` and `SCAN_ENV_JSON`.
For why and how, see [ADR 0002](docs/adr/0002-dev-apk-ci.md) and the comments at the
top of `.github/workflows/dev-apk.yml`.

## How it was built

Designed and built by Law Jia Chin as a portfolio project. I set the
requirements, the architecture and every product decision, and wrote a plan
for each feature before any code. I built it with an AI coding agent (Claude)
as a pair programmer, and Gemini runs as an independent code and plan
reviewer. Each change went through a plan, review, fix and regression-review
loop, so the commit history shows Claude as a co-author on many commits.

## Data credits

- Prices: [OpenDOSM PriceCatcher](https://open.dosm.gov.my/data-catalogue/pricecatcher),
  Department of Statistics Malaysia, CC BY 4.0
- Nutrition: USDA FoodData Central (public domain) and
  [SG FoodID](https://pphtpc.hpb.gov.sg/web/sgfoodid), Health Promotion Board
  Singapore, used under its [terms of use](https://file.go.gov.sg/termsofuse-hpbsgfoodid.pdf)
- Shop locations: © OpenStreetMap contributors (ODbL)
