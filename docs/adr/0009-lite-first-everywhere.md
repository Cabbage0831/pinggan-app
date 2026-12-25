# ADR 0009: Flash-Lite first for every scan, with a time limit per model

- Status: accepted
- Date: 25 Dec 2026
- Context: PR `slow-model-fallback`. Replaces decision 3 of
  [ADR 0005](0005-lite-first-scans-own-key.md)

## Context

Scans with the user's own key asked Flash first, on the assumption that it
was more accurate. To check, the app's own meal request was sent to four free
models with the same 10 dishes from
[Nutrition5k](https://github.com/google-research-datasets/Nutrition5k), whose
ingredients were weighed.

| Model | Answered in 60 s | Average calorie error | Median time | Free scans a day |
| --- | --- | --- | --- | --- |
| Gemini 3.5 Flash-Lite | 10 of 10 | 30% | 1.9 s | 500 |
| Gemini 3.6 Flash | 10 of 10 | 34% | 15.8 s | 20 |
| Gemini Helium | 7 of 10 | 32% | 18.4 s | 20 |
| Gemini 3.8 Flash | 5 of 10 | 32% | 35.2 s | 20 |

Averages cover the dishes each model answered. Flash-Lite was closer than
3.6 Flash on 6 of 10, which is a tie. Helium was closer than 3.6 Flash on 2
of the 7 it answered.

The run also showed a gap: the next model was only tried after an error. A
model that didn't answer used up the scan's whole 60 seconds.

## Decisions

1. **Flash-Lite first with the user's own key too**, then 3.6 Flash. Equal
   accuracy, much faster, 25 times the quota.
2. **A model with another one behind it gets a limited time**: 20 s in the
   app, which includes uploading the photo, and 15 s in the Worker, which
   already has it. Flash-Lite's slowest answer was 4 s. The last model gets
   whatever is left of the 60 s.
3. **The "Lighter Model" tag is removed.** It marked a scan as rougher, which
   the measurements don't support.

## Options not taken

- **Helium or 3.8 Flash first:** no clear accuracy gain, and they missed the
  60 s limit on 3 and 5 of 10 dishes.
- **Retrying the same model with backoff:** suits background jobs. Here
  someone is waiting, and the other model can answer sooner.
- **Asking both models at once:** fastest, but every scan would spend one of
  Flash's 20 a day.

## Consequences

- An own key now means more scans, not a better model. Settings says so.
- On a very slow connection the photo may be uploaded twice.
- The test was small, on Californian food, on one busy day. Repeat it, with
  weighed Malaysian meals, before relying on the numbers for anything else.
