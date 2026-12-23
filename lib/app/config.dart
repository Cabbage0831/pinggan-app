/// The "Pinggan Web" OAuth client from the Google Cloud project. Google
/// sign-in on Android needs it as the server client ID. Not a secret: it
/// ships inside every copy of the app. The Android OAuth client (package
/// my.pinggan.app + the signing key's SHA-1) has to exist in the same
/// project, or sign-in fails.
const googleWebClientId =
    '80189976846-qi478hqeibeso8dmlk7iec07g2ru9lmj.apps.googleusercontent.com';

/// The label scan Worker (`pinggan-scan-worker/`, roadmap item 10) and the
/// token it expects. They come from the git-ignored `scan.env.json`:
/// `flutter run --flavor dev --dart-define-from-file=scan.env.json`.
/// Without them the Scan button is hidden until the user adds their own
/// Gemini key. The shared key is never in the app: only the Worker has it.
const scanWorkerUrl = String.fromEnvironment('SCAN_URL');
const scanAppToken = String.fromEnvironment('SCAN_TOKEN');
