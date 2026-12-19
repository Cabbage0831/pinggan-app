# ADR 0002: Dev APK built by GitHub Actions, installed from a rolling pre-release

- Status: accepted
- Date: 19 Dec 2026
- Context: branch `dev-apk-builds`, workflow `.github/workflows/dev-apk.yml`

## Context

The dev app ("Pinggan Dev", `my.pinggan.app.dev`) reached the phone only
through `flutter run` over wireless adb, which needs the PC and the phone on
the same Wi-Fi. Changes merged while away from home (for example from a
Claude thread) couldn't be tried on the phone until getting back.

Constraints: zero budget, no card on file, and the new build must install
over the existing dev app without losing its data.

## Options

1. **GitHub Actions + a GitHub pre-release.** The repo is already on GitHub.
   GitHub Free gives a private repo 2,000 Linux minutes a month with no card;
   with no payment method, jobs stop at the limit instead of billing.
   Release files don't count against storage. The phone downloads the APK
   from the release page in a browser signed in to GitHub.
2. **Firebase App Distribution.** Free and made for testers, with an app
   that notifies on new builds. But it adds a Firebase project, a service
   account key as a secret, a third-party upload action, and the tester app.
   More moving parts for one tester.
3. **Codemagic / Bitrise free tiers.** Flutter-aware CI, but another account
   and another place that holds the signing key, and their free minutes are
   smaller than GitHub's.

## Decision

Option 1. When run by hand (`workflow_dispatch`, on any branch), the workflow builds
`flutter build apk --release --flavor dev --target-platform android-arm64`
with Flutter pinned to 3.50.1 (tarball checked against its published SHA-256)
and updates the `dev-latest` pre-release in place: it replaces the APK,
the notes and the tag, and never deletes the release, so a run cancelled
by a newer one can't leave the download link without a release (BUG-030).
Only GitHub's own actions are used; the release is made with the `gh` CLI that the runner already has.

- **Signing.** Android installs an update only if it's signed with the same
  key as the installed app. The dev flavor signs with the debug key, so the
  PC's `~/.android/debug.keystore` is stored as the secret
  `DEBUG_KEYSTORE_BASE64`. The workflow fails if the secret is missing,
  rather than letting Gradle make a fresh debug key, and checks that the APK's
  signer matches the restored key. The SHA-1 (public) goes in the release notes.
- **Scan config.** `scan.env.json` (Worker URL and token) is the secret
  `SCAN_ENV_JSON`, written to disk only for the build, as on the PC.
- **Release mode, arm64 only.** A release-mode build is about a fifth of the
  size of a debug one and starts faster; arm64 covers the test phone.
  Release vs debug mode doesn't affect whether it installs over the app.
- **Minutes.** Builds run only when the owner starts one (changed 20 Dec
  2026: at first every push to `master` built, and PRs that changed this
  workflow built without publishing). Pushes, merges and PRs cost no
  minutes. A newer run, on any branch, cancels a running one, so
  only one build ever writes `dev-latest`.

## Consequences

- Each build takes about 10 minutes, so roughly 200 builds a month fit in the
  free minutes.
- The debug keystore now also lives in GitHub secrets. It only signs the dev
  app; the prod release key is not involved.
- The token inside `SCAN_ENV_JSON` ends up in the APK, as it does in every
  local build. The Worker's per-phone limits still apply.
- Tests are not run by this workflow; they still run before merge.
