# Adaptive calorie targets

A formula guesses how many calories you burn from your sex, age, height, weight
and activity. For any one person it can easily be 10% off, which is enough to
halve or double a slow cut. After a few weeks of logging, Pinggan doesn't need
the guess: what you ate and what your weight did say what you burn.

## The idea

Body weight is stored energy, about 7,700 kcal a kilogram. So over a month:

```
burn = average calories eaten − weight change a day × 7,700
```

Someone who ate 2,100 kcal a day and lost 0.2 kg a week took
0.2 / 7 × 7,700 = 220 kcal a day from their body, so they burn about 2,320.

If you forget to log 15% of your food, the answer is 15% of your food too low.
That's fine: the target is in the same logged calories, so it still leads to the
planned rate. What matters is logging the same way each week.

## What a check-in does

The maths is in [`lib/domain/adaptive.dart`](../lib/domain/adaptive.dart), as pure
functions.

1. **Take the last 28 days**, or fewer if the goal is newer or a pause ended.
   Four weeks covers a menstrual cycle.
2. **Average the complete days only.** A complete day has breakfast, lunch and
   dinner logged, or marked Skipped. A half-logged day would look like a small one.
3. **Fit a line through the weigh-ins.** One far off the line counts for less, so
   a salty dinner doesn't bend the trend.
4. **Move part of the way**, at most half, from the last estimate to this month's
   measurement. Less data means a smaller move. The first check-in starts from the
   formula.
5. **Work out the target** for the planned rate, then limit the change to 200 kcal.
   It never goes below the safety floor on its own. Protein follows the trend
   weight and only moves in steps of 5 g or more.

It needs 14 days into the goal, 6 weigh-ins over at least 10 days, and 10 complete
days. With less it changes nothing and says what's missing. A measurement more
than 30% away from the formula is probably a logging problem, so Automatic mode
asks first.

Each check-in is saved with its inputs and result, and each day keeps the target
that applied then, so old charts don't change.

## Does it work?

I can't know a real person's true burn, so the test uses made-up people whose burn
is known ([`test/support/adaptive_sim.dart`](../test/support/adaptive_sim.dart)).
Their scale swings by up to 1 kg of water, they weigh in on 70% of days, log 75%
of days, miss their target by about 8% a day, and accept every check-in for 12
weeks.

![Simulated burn estimates closing in on the real burn](adaptive-targets.svg)

200 people for each row:

| Goal | Real burn vs formula | Logs | Estimate off by (typical) | 9 in 10 people within | Real rate, kg a week (typical) |
| --- | --- | --- | --- | --- | --- |
| Cut 0.5 kg | −12% | everything | 2.8% | 7.1% | −0.46 |
| Cut 0.5 kg | −12% | 85% | 3.0% | 8.0% | −0.44 |
| Cut 0.5 kg | +12% | everything | 2.2% | 5.8% | −0.47 |
| Cut 0.5 kg | +12% | 85% | 2.7% | 7.1% | −0.46 |
| Bulk 0.25 kg | −12% | everything | 2.7% | 6.7% | 0.24 |
| Bulk 0.25 kg | −12% | 85% | 3.3% | 8.7% | 0.24 |
| Bulk 0.25 kg | +12% | everything | 2.1% | 5.5% | 0.23 |
| Bulk 0.25 kg | +12% | 85% | 2.7% | 7.1% | 0.24 |
| Maintain | −12% | everything | 2.5% | 6.9% | 0.01 |
| Maintain | −12% | 85% | 3.2% | 8.3% | 0.01 |
| Maintain | +12% | everything | 2.1% | 5.4% | 0.00 |
| Maintain | +12% | 85% | 2.6% | 6.9% | 0.01 |

"Off by" compares the last estimate with the real burn over the last four weeks.
The rate is the last four weeks too.

**What this doesn't show.** The simulation uses the same 7,700 kcal a kilogram as
the maths, so it tests how well noise is handled, not whether that number suits
everybody. Real people are less tidy: they skip logging on the days they eat most,
which makes the estimate too low, and the first weeks of a cut lose extra water.
It hasn't been checked against real users.

`flutter test tool/adaptive_chart_test.dart` redraws the chart and prints the table.
`test/domain/adaptive_sim_test.dart` runs 40 people per case with every test run.
