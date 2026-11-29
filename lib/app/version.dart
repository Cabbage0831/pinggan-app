import 'package:flutter/services.dart' show appFlavor;

/// The app's version as shown in Settings. Keep it equal to `version:` in
/// pubspec.yaml (a test checks).
const appVersion = '1.0.0';

/// "Version 1.0.0", or "Version 1.0.0 (Dev)" in the dev build
/// (`flutter run --flavor dev`), so the two apps can't be mixed up.
String versionLabel({String? flavor = appFlavor}) =>
    'Version $appVersion${flavor == 'dev' ? ' (Dev)' : ''}';

/// True in the dev build. Unfinished features show only here.
const isDevBuild = appFlavor == 'dev';
