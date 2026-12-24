// Enums stored in the database.
//
// They are stored by NAME (Drift `textEnum`), so reordering values is safe but
// RENAMING one breaks existing rows. To rename, add a migration.

enum Sex { male, female }

/// Activity outside the gym, as asked on the onboarding screen.
enum ActivityLevel { mostlySitting, onFeetSome, onFeetMost }

enum UnitSystem { metric, imperial }

enum GoalType { bulk, cut, maintain, recomp }

/// FR-LOG-5.
enum MealSlot { breakfast, lunch, dinner, snack, preWorkout, postWorkout }

/// sgFoodId: Singapore Food Insights Database (HPB), credited under its terms.
enum FoodSource { usda, myfcd, sgFoodId, custom }

/// A dish (e.g. chicken rice) is costed from the price paid, not ingredients.
enum FoodKind { ingredient, packaged, dish }

/// Starter-list groups (SRS 7.7). Cheaper protein is suggested within a
/// group (FR-COST-11).
enum FoodGroup {
  poultryEggs,
  redMeat,
  fishSeafood,
  packagedProtein,
  plantProtein,
  dairy,
  carbs,
  vegetables,
  fruit,
  fatsExtras,
  hawker,
}

/// Where an entry's price came from (FR-COST-4), in FR-COST-3 order.
enum PriceLevel {
  personal,
  receipt,
  premise,

  /// The shop nearest the favourite one that has the item (item 13).
  nearbyShop,
  district,
  state,
  national,
  mealPrice,
}

/// Area level of a PriceCatcher median in the nightly price files.
enum SnapshotLevel { premise, district, state, national }

enum CostMethod { ingredients, mealPrice }

/// photo: estimated from a meal photo by Gemini (Snap Meal, item 11).
enum InputMethod { manual, savedMeal, photo }

enum ReceiptStatus { draft, saved }

enum Muscle {
  chest,
  back,
  shoulders,
  biceps,
  triceps,
  forearms,
  quads,
  hamstrings,
  glutes,
  calves,
  abs,
}

enum Equipment {
  barbell,
  dumbbell,
  cable,
  machine,
  bodyweight,
  kettlebell,
  band,
  other,
}

/// Stored by name. [workoutFollowUp] and [weighIn] came with schema 8.
enum ReminderKind { meal, workout, budget, workoutFollowUp, weighIn }

/// What the user did with a weekly check-in (item 16). Only [accepted] and
/// [auto] change the targets.
enum CheckInOutcome { accepted, kept, skipped, auto, undone }

/// Why a check-in's result isn't simply "what the estimate says".
enum CheckInReason {
  /// Too few weigh-ins or complete days for an estimate.
  notEnoughData,

  /// The change was cut to the most a week allows.
  stepLimit,

  /// The target was held at the lowest safe calories.
  calorieFloor,

  /// The estimate is far from the formula: probably a logging problem.
  oddEstimate,
}

/// Why adaptive targets are paused.
enum PauseReason { injury, sick, travel, other }
