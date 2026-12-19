# pinggan_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Dev builds on the phone

Run the **Dev APK** workflow by hand (Actions tab > Dev APK > Run workflow,
pick a branch) to build the dev app ("Pinggan Dev") on GitHub Actions and
update the **dev-latest** pre-release. Nothing builds on push or merge. On the phone, open
<https://github.com/Cabbage0831/pinggan-app/releases/tag/dev-latest> in a
browser signed in to GitHub and tap `pinggan-dev.apk`. It installs over the
existing dev app and keeps its data.

It needs two repository secrets, `DEBUG_KEYSTORE_BASE64` and `SCAN_ENV_JSON`.
Why and how: [ADR 0002](docs/adr/0002-dev-apk-ci.md) and the comments at the
top of `.github/workflows/dev-apk.yml`.
