import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/motion.dart';
import 'app/providers.dart';
import 'app/theme_mode.dart';
import 'data/database.dart';
import 'data/settings_queries.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _registerFontLicences();
  final db = AppDatabase();
  final theme = await _themeChoice(db);
  final reduceMotion = await _reduceMotion(db);
  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialThemeChoiceProvider.overrideWithValue(theme),
        initialReduceMotionProvider.overrideWithValue(reduceMotion),
      ],
      child: const PingganApp(),
    ),
  );
}

/// The Theme setting, read before the first frame so someone who picked
/// Light on a phone in dark mode doesn't see a dark loading screen first.
/// If the database can't be read, the app opens following the phone and
/// the start-up screen shows the same error ("Pinggan could not start").
Future<ThemeChoice> _themeChoice(AppDatabase db) async {
  try {
    return await db.readThemeChoice();
  } on Object {
    return ThemeChoice.system;
  }
}

/// The Reduce Motion setting, read before the first frame like the theme,
/// so the first screen doesn't count up for someone who turned it on. Off
/// (following the phone) if the database can't be read.
Future<bool> _reduceMotion(AppDatabase db) async {
  try {
    return await db.readReduceMotion();
  } on Object {
    return false;
  }
}

/// Adds the bundled fonts' SIL Open Font Licences to the app's licences page.
void _registerFontLicences() {
  LicenseRegistry.addLicense(() async* {
    for (final (family, file) in [
      ('Inter', 'assets/fonts/OFL-Inter.txt'),
      ('SpaceGrotesk', 'assets/fonts/OFL-SpaceGrotesk.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        family,
      ], await rootBundle.loadString(file));
    }
  });
}
