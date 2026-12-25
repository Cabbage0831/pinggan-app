# ADR 0007: Reminders that skip what's done

- Status: accepted
- Date: 24 Dec 2026
- Context: PRs `reminders` and `reminder-wording` (plan: project file
  `plans/REMINDERS_PLAN.md`)

## Context

Reminders were repeating alarms: they came every day, even when the thing was
already logged, and tapping one only opened the app. Weigh-in and workout
reminders should come when there's still something to do, and open it.

## Decisions

1. **One-off notifications, booked 14 days ahead.** A repeating alarm can't skip a
   day. Every booking is worked out again when a weigh-in, workout, split or setting
   changes, and when the app comes back on a new day. There's no server and no
   background job.
2. **The list is a pure function** (`reminderBookings`) of settings, split, logs and the
   time. The scheduler only makes the phone match it.
3. **Text assumes nothing changed since booking.** Opening the app books everything
   again, so a notification is only seen if that's true.
4. **A date keeps its notification ID** (day number mod 14). Logging something can then
   clear today's reminder from the screen, and an unrelated change leaves it alone.
   Bookings are replaced, not cancelled first, because cancelling also clears a meal
   reminder that's showing.
5. **Exact alarms** for these two kinds. Android can deliver inexact ones an hour late,
   which is when the workout starts. If the phone refuses, inexact is used.
6. **One plugin set-up** (`notificationsProvider`). Setting the plugin up again replaces
   its tap callback, so the rest timer would have switched taps off.
7. **Differences by weekday are rows of their own** (`reminders.weekday`, schema 8). It's
   one added column, so existing reminders carry over as they are.
8. **Streaks are worked out, never stored** (`streaks.dart`). Each reminder's text is
   made for its own day as if nothing more is logged first, so a streak is only
   mentioned on the next day due. Deleting a wrong log also fixes the streak.
9. **The texts don't follow meals.** A check-in also needs full days of food logged, so
   the check-in reminder never says one is ready. In return, logging food rebooks
   nothing.
10. **Onboarding saves on its last step, Reminders.** The app opens as soon as there's a
    profile, so the goal step can't save it.
11. **High importance and a double buzz, on a new channel** (`reminders_double_buzz`). At
    the default importance a reminder didn't light up the screen (seen on a Galaxy S24
    Ultra). Android never lets an app raise a channel's importance or change its
    vibration, so each change needs a new channel, and the old ones are deleted. Their
    settings, such as muting one, don't carry over.

## Options not taken

- **Push messages (FCM):** needs a server that knows what was logged.
- **A daily background job** to decide each morning: Android delays or drops these on
  many phones, and the reminder has a set time.
- **A repeating alarm that checks before it shows:** the plugin can't run app code at
  that point.

## Consequences

- After two weeks without opening the app the reminders stop. The last notification
  says so.
- Past weeks of workouts are judged by today's split, because old ones aren't kept.
- `USE_EXACT_ALARM` is fine for GitHub releases, but Google Play restricts it to alarm
  and calendar apps. Review it before publishing there.
- A phone on schema 8 can't go back to an older version of the app.
