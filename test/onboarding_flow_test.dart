import 'dart:async';

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/app/reminders.dart';
import 'package:pinggan_app/data/backup.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/drive_backup.dart';
import 'package:pinggan_app/data/seed/areas.dart';
import 'package:pinggan_app/features/onboarding/restore_sheet.dart';
import 'package:pinggan_app/data/settings_queries.dart';
import 'package:pinggan_app/features/settings/file_actions.dart';
import 'package:pinggan_app/features/shell/home_shell.dart';

import 'support/fake_drive.dart';
import 'support/fake_meal_scan.dart';
import 'support/fake_prices.dart';
import 'support/fake_scheduler.dart';
import 'support/seed_profile.dart';

/// Item 18, PR 11: Welcome, four onboarding steps, restoring a backup
/// before setting anything up, and the same screens opened from Settings.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late FakeDrive drive;
  late FakeScheduler scheduler;
  String? pickedBackup;

  /// The file picker; by default it returns [pickedBackup].
  late Future<String?> Function() pickBackup;

  /// Areas for step 2; by default the bundled list.
  Future<List<StateAreas>> Function()? areas;

  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    drive = FakeDrive();
    scheduler = FakeScheduler();
    pickedBackup = null;
    pickBackup = () async => pickedBackup;
    areas = null;
  });

  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 200 && finder.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      // Fake time moves with real time, so slides and sheets finish.
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(finder, findsWidgets);
  }

  Future<void> settle(WidgetTester tester, [int frames = 10]) async {
    for (var i = 0; i < frames; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> start(
    WidgetTester tester,
    Finder until, {
    Size size = const Size(1080, 2340),
    double pixelRatio = 2.75,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = pixelRatio;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          httpClientProvider.overrideWithValue(offlineClient()),
          driveStoreProvider.overrideWithValue(drive),
          reminderSchedulerProvider.overrideWithValue(scheduler),
          mealPhotoStoreProvider.overrideWithValue(MemoryMealPhotoStore()),
          pickBackupProvider.overrideWithValue(() => pickBackup()),
          if (areas case final load?)
            areasProvider.overrideWith((ref) => load()),
        ],
        child: const PingganApp(),
      ),
    );
    await waitFor(tester, until);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  }

  Finder field(String label) => find.descendant(
    of: find
        .ancestor(of: find.text(label), matching: find.byType(Column))
        .first,
    matching: find.byType(TextFormField),
  );

  /// True if [finder]'s widget is inside the visible screen, above the
  /// bottom button.
  bool onScreen(WidgetTester tester, Finder finder) {
    final rect = tester.getRect(finder);
    final bottom = tester.getTopLeft(find.byType(FilledButton).last).dy;
    return rect.top >= 0 && rect.bottom <= bottom;
  }

  Future<void> fillAboutYou(WidgetTester tester) async {
    await tester.enterText(field('Age'), '26');
    await tester.enterText(field('Height'), '175');
    await tester.enterText(field('Weight'), '78');
    await tester.tap(find.text('Sitting and Standing'));
    // The chips are near the bottom, behind the Next bar on the test
    // screen: scroll to the end of the page first.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await settle(tester, 3);
    await tester.tap(find.widgetWithText(ChoiceChip, '4'));
    await settle(tester, 3);
  }

  Future<void> pick(WidgetTester tester, String hint, String item) async {
    await tester.tap(find.text(hint).first);
    await settle(tester, 5);
    await tester.tap(find.text(item).last);
    await settle(tester, 5);
  }

  /// From Your Goal to the last step.
  Future<void> toReminders(WidgetTester tester) async {
    await tester.tap(find.text('Next'));
    await settle(tester);
    expect(find.text('Step 4 of 4'), findsOneWidget);
    expect(await tester.runAsync(() => db.select(db.profiles).get()), isEmpty);
  }

  testWidgets('Welcome → four steps → Home, with the budget saved', (
    tester,
  ) async {
    await start(tester, find.text('Get Started'));
    expect(find.text('Sample Day'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await settle(tester);

    expect(find.text('Step 1 of 4'), findsOneWidget);
    expect(find.text('State'), findsNothing); // the area is step 2 now
    await fillAboutYou(tester);
    await tester.tap(find.text('Next'));
    await settle(tester);

    expect(find.text('Step 2 of 4'), findsOneWidget);
    // Back keeps what was typed in step 1.
    await tester.pageBack();
    await settle(tester);
    expect(find.text('26'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await settle(tester);

    // Nothing chosen: the errors show (and the budget may stay blank).
    await tester.tap(find.text('Next'));
    await settle(tester);
    expect(find.text('Choose your state'), findsOneWidget);
    await pick(tester, 'Choose', 'Selangor');
    await pick(tester, 'Choose', 'Petaling');
    await tester.enterText(field('Weekly Food Budget'), '0');
    await tester.tap(find.text('Next'));
    await settle(tester);
    expect(find.text('Enter an amount, or leave it blank'), findsOneWidget);
    await tester.enterText(field('Weekly Food Budget'), '150');
    await tester.tap(find.text('Next'));
    await settle(tester);

    expect(find.text('Step 3 of 4'), findsOneWidget);
    expect(find.text('Back'), findsNothing); // an app bar arrow instead
    await toReminders(tester);
    await tester.tap(find.text('Start Tracking'));
    await waitFor(tester, find.byType(HomeShell));

    final profile = await tester.runAsync(
      () => db.select(db.profiles).getSingle(),
    );
    expect(profile!.district, 'Petaling');
    expect(profile.weeklyBudgetRm, 150);
    // New users get their first steps on Today.
    await waitFor(tester, find.text('Getting Started'));
    expect(profile.activityLevel, ActivityLevel.onFeetSome);
    await close(tester);
  });

  Future<void> toGoal(WidgetTester tester, {String? days}) async {
    await tester.tap(find.text('Get Started'));
    await settle(tester);
    await fillAboutYou(tester);
    if (days != null) await tester.tap(find.widgetWithText(ChoiceChip, days));
    await tester.tap(find.text('Next'));
    await settle(tester);
    await pick(tester, 'Choose', 'Selangor');
    await pick(tester, 'Choose', 'Petaling');
    await tester.tap(find.text('Next'));
    await settle(tester);
  }

  testWidgets('reminders turned on in step 4 are saved with the rest', (
    tester,
  ) async {
    await start(tester, find.text('Get Started'));
    await toGoal(tester);
    await toReminders(tester);

    // Refused: the switch stays off.
    scheduler.allowed = false;
    await tester.tap(find.byType(Switch).first);
    await settle(tester);
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);
    expect(find.textContaining('Notifications are off'), findsOneWidget);

    scheduler.allowed = true;
    await tester.tap(find.byType(Switch).first);
    await settle(tester);
    await tester.tap(find.byType(Switch).last);
    await settle(tester);
    expect(find.text('7:30'), findsOneWidget);
    expect(find.text('19:00'), findsOneWidget);
    await tester.tap(find.text('Start Tracking'));
    await waitFor(tester, find.byType(HomeShell));

    final rows = await tester.runAsync(() => db.select(db.reminders).get());
    expect(rows!.map((r) => (r.kind, r.minuteOfDay, r.enabled)), [
      (ReminderKind.weighIn, 450, true),
      (ReminderKind.workout, 1080, true),
    ]);
    await close(tester);
  });

  testWidgets('a workout before 1:00 is refused, until it\'s switched off '
      '(BUG-078)', (tester) async {
    await start(tester, find.text('Get Started'));
    await toGoal(tester);
    await toReminders(tester);
    await tester.tap(find.byType(Switch).last);
    await settle(tester);
    await tester.tap(find.text('Workout Time'));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await settle(tester);
    final fields = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.first, '12');
    await tester.enterText(fields.last, '30');
    await tester.tap(find.text('AM'));
    await tester.tap(find.text('OK'));
    await settle(tester);
    final early = find.textContaining('Pick 1:00 or later');
    expect(early, findsOneWidget);
    await tester.tap(find.byType(Switch).last);
    await settle(tester);
    expect(early, findsNothing);
    await close(tester);
  });

  testWidgets('Back from step 4 keeps the goal, with nothing saved', (
    tester,
  ) async {
    await start(tester, find.text('Get Started'));
    await toGoal(tester);
    await tester.tap(find.text('0.25 kg'));
    await settle(tester);
    await toReminders(tester);
    await tester.pageBack();
    await settle(tester);
    expect(find.text('Step 3 of 4'), findsOneWidget);
    final pace = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, '0.25 kg'),
    );
    expect(pace.selected, isTrue);
    expect(await tester.runAsync(() => db.select(db.profiles).get()), isEmpty);
    await close(tester);
  });

  testWidgets('no training days: no workout reminder to ask about', (
    tester,
  ) async {
    await start(tester, find.text('Get Started'));
    await toGoal(tester, days: '0');
    await toReminders(tester);
    expect(find.byType(Switch), findsOneWidget);
    await close(tester);
  });

  /// A backup from another phone, with or without a reminder on.
  Future<String> backupWith(WidgetTester tester, {required bool reminder}) =>
      tester
          .runAsync(() async {
            final oldPhone = AppDatabase(NativeDatabase.memory());
            await seedProfile(oldPhone);
            if (reminder) {
              await oldPhone.saveReminder(
                ReminderKind.weighIn,
                null,
                minuteOfDay: 450,
                enabled: true,
              );
            }
            final json = await oldPhone.exportBackup();
            await oldPhone.close();
            return json;
          })
          .then((json) => json!);

  for (final reminder in [true, false]) {
    testWidgets('restoring ${reminder ? 'with' : 'without'} a reminder on '
        'asks to notify ${reminder ? 'once' : 'never'}', (tester) async {
      pickedBackup = await backupWith(tester, reminder: reminder);
      await start(tester, find.text('Get Started'));
      await tester.tap(find.text('I Have a Backup'));
      await settle(tester);
      await tester.tap(find.text('Restore from a File'));
      await waitFor(tester, find.text('Backup restored.'));
      await settle(tester);
      expect(scheduler.asked, reminder ? 1 : 0);

      // The same from Settings.
      await tester.tap(find.text('Settings').last);
      await settle(tester);
      final row = find.text('Restore from a File');
      await tester.scrollUntilVisible(
        row,
        300,
        scrollable: find.byType(Scrollable).hitTestable().first,
      );
      await tester.ensureVisible(row);
      await settle(tester);
      await tester.tap(row);
      await settle(tester);
      await tester.tap(find.text('Restore'));
      await settle(tester, 20);
      expect(scheduler.asked, reminder ? 2 : 0);
      await close(tester);
    });
  }

  testWidgets('a blank budget means no budget', (tester) async {
    await start(tester, find.text('Get Started'));
    await tester.tap(find.text('Get Started'));
    await settle(tester);
    await fillAboutYou(tester);
    await tester.tap(find.text('Next'));
    await settle(tester);
    await pick(tester, 'Choose', 'Selangor');
    await pick(tester, 'Choose', 'Petaling');
    await tester.tap(find.text('Next'));
    await settle(tester);
    await toReminders(tester);
    await tester.tap(find.text('Start Tracking'));
    await waitFor(tester, find.byType(HomeShell));

    final profile = await tester.runAsync(
      () => db.select(db.profiles).getSingle(),
    );
    expect(profile!.weeklyBudgetRm, isNull);
    await close(tester);
  });

  testWidgets('Next scrolls the first error into view', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await start(tester, find.text('Get Started'));
    await tester.tap(find.text('Get Started'));
    await settle(tester);

    // Scrolled to the bottom, with the age field far above.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000));
    await settle(tester);
    await tester.tap(find.text('Next'));
    await settle(tester);

    final error = find.text('Enter a number').first;
    expect(onScreen(tester, error), isTrue);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('restore a file from Welcome: straight to Home', (tester) async {
    final oldPhone = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      await seedProfile(oldPhone);
      pickedBackup = await oldPhone.exportBackup();
      await oldPhone.close();
    });
    await start(tester, find.text('Get Started'));

    await tester.tap(find.text('I Have a Backup'));
    await settle(tester);
    expect(find.text('Restore This Backup?'), findsNothing);
    await tester.tap(find.text('Restore from a File'));
    await waitFor(tester, find.text('Workout'));
    await settle(tester);

    expect(find.byType(RestoreSheet), findsNothing);
    expect(find.text('Backup restored.'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a file that isn\'t a backup stays on Welcome with a reason', (
    tester,
  ) async {
    pickedBackup = 'not a backup';
    await start(tester, find.text('Get Started'));
    await tester.tap(find.text('I Have a Backup'));
    await settle(tester);
    await tester.tap(find.text('Restore from a File'));
    await settle(tester);

    expect(find.byType(RestoreSheet), findsOneWidget);
    expect(find.textContaining('backup'), findsWidgets);
    expect(await tester.runAsync(() => db.select(db.profiles).get()), isEmpty);
    await close(tester);
  });

  testWidgets('restore from Google Drive on Welcome, without uploading', (
    tester,
  ) async {
    final oldPhone = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      await seedProfile(oldPhone);
      await oldPhone.backUpToDrive(drive, now: DateTime(2026, 12, 12, 9, 30));
      await oldPhone.close();
    });
    final uploads = drive.files.length;
    drive.account = null; // first they cancel signing in
    await start(tester, find.text('Get Started'));

    await tester.tap(find.text('I Have a Backup'));
    await settle(tester);
    await tester.tap(find.text('Restore from Google Drive'));
    await settle(tester);
    expect(find.byIcon(Icons.history), findsNothing);

    drive.account = 'me@example.com';
    await tester.tap(find.text('Restore from Google Drive'));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.history));
    await waitFor(tester, find.text('Workout'));
    // Home shows as soon as the profile is back; the sheet closes once the
    // photos are checked too.
    await waitFor(tester, find.text('Backup restored.'));
    await settle(tester);

    expect(find.byType(RestoreSheet), findsNothing);
    expect(drive.files, hasLength(uploads));
    await close(tester);
  });

  testWidgets('Drive errors show in the sheet', (tester) async {
    drive.failing = true;
    await start(tester, find.text('Get Started'));
    await tester.tap(find.text('I Have a Backup'));
    await settle(tester);
    await tester.tap(find.text('Restore from Google Drive'));
    await settle(tester);

    expect(find.textContaining('Couldn\'t reach Google Drive'), findsOneWidget);
    await close(tester);
  });

  testWidgets('from Settings: no step header, and the area is kept', (
    tester,
  ) async {
    await tester.runAsync(() => seedProfile(db));
    await start(tester, find.text('Settings'));
    await tester.tap(find.text('Settings').last);
    await settle(tester);

    await tester.tap(find.text('About You'));
    await settle(tester);
    expect(find.textContaining('Step'), findsNothing);
    expect(find.text('State'), findsNothing); // Settings' Area edits it
    await tester.tap(find.text('Next'));
    await settle(tester);

    expect(find.text('Your Goal'), findsOneWidget); // the app bar title
    expect(find.textContaining('Step'), findsNothing);
    await tester.tap(find.text('Save Goal'));
    await settle(tester);

    final profile = await tester.runAsync(
      () => db.select(db.profiles).getSingle(),
    );
    expect(profile!.district, 'Petaling');
    await close(tester);
  });

  testWidgets('the Settings goal row opens Your Goal without steps', (
    tester,
  ) async {
    await tester.runAsync(() => seedProfile(db));
    await start(tester, find.text('Settings'));
    await tester.tap(find.text('Settings').last);
    await settle(tester);

    await tester.tap(find.text('Maintain'));
    await settle(tester);
    expect(find.text('Your Goal'), findsOneWidget);
    expect(find.textContaining('Step'), findsNothing);
    await close(tester);
  });

  // ---- Gemini review, 21 Dec (BUG-048 to BUG-055) ----

  testWidgets('Welcome under Remove Animations: no setState in build '
      '(BUG-048)', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await start(tester, find.text('Get Started'));

    expect(tester.takeException(), isNull);
    expect(find.text('Sample Day'), findsOneWidget);
    await close(tester);
  });

  testWidgets('signed in with the wrong account: switch to another '
      '(BUG-049)', (tester) async {
    drive.account = 'wrong@example.com';
    await start(tester, find.text('Get Started'));
    await tester.tap(find.text('I Have a Backup'));
    await settle(tester);
    await tester.tap(find.text('Restore from Google Drive'));
    await settle(tester);
    expect(find.text('No backups in Drive yet.'), findsOneWidget);
    expect(find.text('wrong@example.com'), findsOneWidget);

    await tester.tap(find.text('Use Another Account'));
    await settle(tester);
    expect(find.text('wrong@example.com'), findsNothing);
    expect(find.text('No backups in Drive yet.'), findsNothing);

    // The other account has a backup.
    final oldPhone = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      await seedProfile(oldPhone);
      await oldPhone.backUpToDrive(drive);
      await oldPhone.close();
    });
    drive.account = 'right@example.com';
    await tester.tap(find.text('Restore from Google Drive'));
    await settle(tester);
    expect(find.text('right@example.com'), findsOneWidget);
    expect(find.byIcon(Icons.history), findsOneWidget);
    await close(tester);
  });

  Future<void> toWhereYouShop(WidgetTester tester) async {
    await tester.tap(find.text('Get Started'));
    await settle(tester);
    await fillAboutYou(tester);
    await tester.tap(find.text('Next'));
    await settle(tester);
  }

  testWidgets('Next waits for the list of areas (BUG-050)', (tester) async {
    final never = Completer<List<StateAreas>>();
    areas = () => never.future;
    await start(tester, find.text('Get Started'));
    await toWhereYouShop(tester);

    final next = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Next'),
    );
    expect(next.onPressed, isNull);
    await tester.tap(find.text('Next'));
    await settle(tester, 3);
    expect(tester.takeException(), isNull);
    expect(find.text('Step 2 of 4'), findsOneWidget);
    await close(tester);
  });

  testWidgets('areas that fail to load: a reason, and Next stays off '
      '(BUG-050)', (tester) async {
    areas = () => Future.error(Exception('asset missing'));
    await start(tester, find.text('Get Started'));
    await toWhereYouShop(tester);

    expect(find.textContaining('couldn\'t be loaded'), findsOneWidget);
    final next = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Next'),
    );
    expect(next.onPressed, isNull);
    await close(tester);
  });

  testWidgets('Drive restore: Home and the reload come before the photos '
      '(BUG-051)', (tester) async {
    final slow = _SlowPhotosDrive();
    drive = slow;
    final oldPhone = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      await seedProfile(oldPhone);
      await oldPhone.backUpToDrive(drive);
      await oldPhone.close();
    });
    await start(tester, find.text('Get Started'));
    await tester.tap(find.text('I Have a Backup'));
    await settle(tester);
    await tester.tap(find.text('Restore from Google Drive'));
    await settle(tester);
    slow.holdPhotos = true;
    await tester.tap(find.byIcon(Icons.history));
    await waitFor(tester, find.text('Backup restored.'));
    await settle(tester);

    // Photos are still coming, but the sheet is closed and Home is up.
    expect(slow.photosAsked, isTrue);
    expect(find.byType(RestoreSheet), findsNothing);
    expect(find.text('Workout'), findsWidgets);
    slow.release.complete();
    await settle(tester);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('a file picker error after the sheet closed is ignored '
      '(BUG-053)', (tester) async {
    final failing = Completer<String?>();
    pickBackup = () => failing.future;
    await start(tester, find.text('Get Started'));
    await tester.tap(find.text('I Have a Backup'));
    await settle(tester);
    await tester.tap(find.text('Restore from a File'));
    await settle(tester, 2);
    await tester.tapAt(const Offset(20, 40)); // close the sheet
    await settle(tester);
    expect(find.byType(RestoreSheet), findsNothing);

    failing.completeError(Exception('picker died'));
    await settle(tester, 3);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('a short phone at large text still checks every field '
      '(BUG-055)', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await start(
      tester,
      find.text('Get Started'),
      size: const Size(360, 600),
      pixelRatio: 1,
    );
    await tester.tap(find.text('Get Started'));
    await settle(tester);

    // From the very bottom, far below the empty age field.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -9000));
    await settle(tester);
    await tester.tap(find.text('Next'));
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Step 1 of 4'), findsOneWidget); // didn't move on
    expect(find.text('Enter a number'), findsNWidgets(3));
    await close(tester);
  });
}

/// Drive whose photo lookups wait for [release] once [holdPhotos] is set.
class _SlowPhotosDrive extends FakeDrive {
  bool holdPhotos = false;
  bool photosAsked = false;
  final release = Completer<void>();

  @override
  Future<List<DriveFile>> list() async {
    if (holdPhotos && downloaded) {
      photosAsked = true;
      await release.future;
    }
    return super.list();
  }

  bool downloaded = false;

  @override
  Future<List<int>> download(String id) async {
    downloaded = true;
    return super.download(id);
  }
}
