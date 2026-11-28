/// The "Pinggan Web" OAuth client from the Google Cloud project. Google
/// sign-in on Android needs it as the server client ID. Not a secret: it
/// ships inside every copy of the app. The Android OAuth client (package
/// my.pinggan.app + the signing key's SHA-1) has to exist in the same
/// project, or sign-in fails.
const googleWebClientId =
    '80189976846-qi478hqeibeso8dmlk7iec07g2ru9lmj.apps.googleusercontent.com';
