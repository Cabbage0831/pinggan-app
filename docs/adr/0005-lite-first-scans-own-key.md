# ADR 0005: Flash-Lite on the shared key, Flash on the user's own

- Status: accepted; decision 3 replaced by [ADR 0009](0009-lite-first-everywhere.md)
- Date: 23 Dec 2026
- Context: PRs `lite-first-scans` and `own-gemini-key` (plan: project file
  `plans/LITE_FIRST_AND_OWN_KEY_PLAN.md`)

## Context

Label and meal scans go through a Cloudflare Worker that holds one free
Gemini key for everybody. Meal scans tried Flash first, but Flash's free
quota is about 20 requests a day for the whole key, so a handful of users
emptied it. Flash-Lite's is about 500. There is no budget for a paid tier.

## Decisions

1. **The shared key uses Flash-Lite first, Flash as the backup.** The order
   lives in the Worker's config, so it can change without an app release.
2. **One cap of 20 scans a day per phone**, counted in the app. It is a
   courtesy limit, not security: the key's own quota is the real one.
3. **Users can add their own free key**, and then Flash goes first, because
   its quota is all theirs. Those scans go straight from the phone to
   Google and skip the cap.
4. **One interface, `GeminiTransport`.** `WorkerTransport` and
   `OwnKeyTransport` send a finished request body, `CappedTransport` adds
   the cap and `RoutedTransport` picks per scan. Prompts, answer schemas
   and parsing live once in the scanners and don't know the route.
5. **The key is kept in `flutter_secure_storage`** (AES-GCM, wrapped by an
   Android Keystore key). It isn't in the database, so no export or Drive
   backup has it, and Android's own backup excludes its files.
6. **Google decides whether a key is good.** A one-word Flash-Lite request
   tests it before it's saved. The prefix only decides whether to offer
   what's on the clipboard: keys made since 28 May 2026 start with `AQ.`,
   older ones with `AIza`.
7. **A rejected key is reported**, not silently swapped for the shared one.

## Options not taken

- **Own keys only:** most casual users won't make one, so nobody could try
  a scan first.
- **Google sign-in per user:** needs a paid Gemini plan (tested 12 Dec).
- **Sending the user's key through the Worker:** one code path, but the
  Worker would then handle other people's secrets.
- **Falling back to the shared key when the user's is used up:** hides
  whose quota is being spent, for a case (about 520 scans a day) that
  hardly happens.

## Consequences

- With an own key the model names are in the app, so a retired model needs
  a release. A missing model (404) falls through to the next one meanwhile.
- When Flash is used up, each own-key scan sends its photo twice (Flash
  refuses, then Flash-Lite answers).
- The clipboard is read only after the user opened Google's page from the
  app, and Android shows its usual "pasted from clipboard" notice.
