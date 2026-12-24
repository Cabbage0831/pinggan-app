import 'package:clock/clock.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/gemini_key.dart';
import '../../app/haptics.dart';
import '../../app/motion.dart';
import '../../app/providers.dart';
import '../../app/reminders.dart';
import '../../app/theme_mode.dart';
import '../../app/version.dart';
import '../../data/backup.dart';
import '../../data/backup_restorer.dart';
import '../../data/adaptive_queries.dart';
import '../../data/database.dart';
import '../../data/plan_queries.dart';
import '../../data/meal_scan_queries.dart';
import '../../data/prices/price_sync.dart';
import '../../data/queries.dart';
import '../../data/settings_queries.dart';
import '../../domain/pricing.dart';
import '../../domain/reminders.dart';
import '../../domain/adaptive.dart';
import '../../domain/splits.dart';
import '../../theme/app_theme.dart';
import '../adaptive/adaptive_settings.dart';
import '../adaptive/check_in_history_screen.dart';
import '../common/load_state.dart';
import '../common/widgets.dart';
import '../log_food/log_food_screen.dart';
import '../onboarding/about_you_screen.dart';
import '../onboarding/goal_screen.dart';
import '../shell/home_shell.dart';
import 'about_screen.dart';
import 'drive_backup_sheet.dart';
import 'file_actions.dart';
import 'gemini_key_screen.dart';
import 'my_prices_screen.dart';
import 'settings_dialogs.dart';
import 'shop_sheet.dart';

final _shopProvider = StreamProvider.family<PcPremise?, int>(
  (ref, code) => ref.watch(databaseProvider).watchShop(code),
);

final _ownShopProvider = StreamProvider<String?>(
  (ref) => ref.watch(databaseProvider).watchOwnShopName(),
);

final _myFoodsCountProvider = StreamProvider<int>(
  (ref) => ref.watch(databaseProvider).watchMyFoodsCount(),
);

/// Settings (build item 8): goal and body details, area and prices,
/// workout range, reminders, and the user's data.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final profileState = ref.watch(profileProvider);
    final profile = profileState.value;
    final goalState = ref.watch(activeGoalProvider);
    final goal = goalState.value;
    final targets = ref.watch(targetsInForceProvider(null))?.targets;
    final myFoods = ref.watch(_myFoodsCountProvider).value ?? 0;
    final myPrices = ref.watch(personalPricesProvider).value?.length ?? 0;
    final range = ref.watch(setsRangeProvider).value ?? defaultSetsRange;
    final reminders = ref.watch(remindersProvider).value ?? const [];
    final pricesUpdated = ref.watch(pricesUpdatedProvider).value;
    final oldPriceDays = pricesUpdated == null
        ? null
        : oldPriceDataDays(newest: pricesUpdated, today: isoDay(clock.now()));
    final ownShop = ref.watch(_ownShopProvider).value;
    final drive = ref.watch(driveStatusProvider).value;
    final photoDays = ref.watch(photoAutoDeleteProvider).value;
    final theme = ref.watch(currentThemeChoiceProvider);
    final geminiKey = ref.watch(geminiKeyProvider);
    final shopCode = profile?.favouritePremiseCode;
    final shop = shopCode == null
        ? null
        : ref.watch(_shopProvider(shopCode)).value;
    final mode = ref.watch(adaptiveModeProvider).value ?? AdaptiveMode.ask;
    final checkInDay = ref.watch(checkInDayProvider).value ?? DateTime.monday;
    final pause = currentPause(ref.watch(pausesProvider).value ?? const []);
    final checkIns = ref.watch(checkInsProvider).value ?? const [];
    if (profile == null || goal == null || targets == null) {
      return LoadingOrFailed(
        'Your settings',
        states: [
          profileState,
          goalState,
          ref.watch(goalsProvider),
          ref.watch(checkInsProvider),
        ],
      );
    }
    final db = ref.read(databaseProvider);

    void open(Widget page) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));

    return TabPage(
      header: Text('Settings', style: text.headlineLarge),
      children: [
        _Section('Goal', [
          _Row(
            goalLabel(goal.type, goal.rateKgPerWeek),
            value: kcal(targets.kcal),
            onTap: goalEditor(context, ref),
          ),
          _Row(
            'About You',
            value:
                '${_trim(profile.heightCm)} cm · '
                '${profile.trainingDaysPerWeek} training days',
            onTap: () => open(const AboutYouScreen(editing: true)),
          ),
          SwitchRow(
            title: 'More on Training Days',
            subtitle: ref.watch(trainingWeekdaysProvider).isEmpty
                ? 'Give your split\'s days a weekday to use this.'
                : '10% more calories on training days, less on the '
                      'others. The week adds up the same.',
            padding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
            value: profile.moreOnTrainingDays,
            onChanged: (v) => db.setMoreOnTrainingDays(v),
          ),
        ]),
        _Section(
          'Adaptive Targets',
          [
            _Row(
              'Weekly Check-In',
              value: adaptiveModeLabel(mode),
              onTap: () => pickAdaptiveMode(context, db, mode),
            ),
            if (mode != AdaptiveMode.off) ...[
              _Row(
                'Check-In Day',
                value: weekdayName(checkInDay),
                onTap: () => pickCheckInDay(context, db, checkInDay),
              ),
              _Row(
                pause == null ? 'Pause' : 'Resume',
                value: pause == null
                    ? null
                    : 'Paused since ${shortDate(pause.startDate)}',
                onTap: () => pause == null
                    ? pauseAdaptiveTargets(context, db)
                    : db.resumeAdaptive(isoDay(clock.now())),
              ),
            ],
            if (checkIns.isNotEmpty)
              _Row(
                'Check-In History',
                value: '${checkIns.length}',
                onTap: () => open(const CheckInHistoryScreen()),
              ),
          ],
          footer:
              'Each week Pinggan compares what you ate with your weight '
              'trend, and offers a target that keeps you on your pace.',
        ),
        _Section('Food', [
          _Row(
            'My Foods',
            value: '$myFoods food${myFoods == 1 ? '' : 's'}',
            onTap: () => open(const LogFoodScreen(pushed: true, myFoods: true)),
          ),
          _Row(
            'Gemini Key',
            value: switch (geminiKey) {
              AsyncData(value: null) => 'Get Free Key',
              AsyncData() => 'Added',
              _ => null,
            },
            onTap: () => open(const GeminiKeyScreen()),
          ),
        ]),
        _Section(
          'Prices',
          [
            _Row(
              'Area',
              value: '${profile.district}, ${profile.state}',
              onTap: () async {
                final area = await showDialog<(String, String)>(
                  context: context,
                  builder: (_) => AreaDialog(
                    state: profile.state,
                    district: profile.district,
                  ),
                );
                if (area == null) return;
                await db.saveArea(area.$1, area.$2);
              },
            ),
            _Row(
              'Favourite Shop',
              value: shopCode == null
                  ? 'None'
                  : ownShop ?? shop?.premise ?? 'Shop $shopCode',
              onTap: () async {
                final choice = await showModalBottomSheet<ShopChoice>(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  builder: (_) => ShopSheet(
                    state: profile.state,
                    district: profile.district,
                    current: profile.favouritePremiseCode,
                    currentOwnName: ownShop,
                  ),
                );
                if (choice == null) return;
                await db.saveFavouriteShop(
                  choice.code,
                  ownName: choice.ownName,
                );
              },
            ),
            _Row(
              'My Prices',
              value: '$myPrices food${myPrices == 1 ? '' : 's'}',
              onTap: () => open(const MyPricesScreen()),
            ),
            _Row(
              'Weekly Food Budget',
              value: profile.weeklyBudgetRm == null
                  ? 'None'
                  : rm(profile.weeklyBudgetRm!),
              onTap: () async {
                final v = await showDialog<double>(
                  context: context,
                  builder: (_) => BudgetDialog(current: profile.weeklyBudgetRm),
                );
                if (v == null) return;
                await db.saveBudget(v > 0 ? v : null);
              },
            ),
            _Row(
              'Check for New Prices',
              onTap: () async {
                _say(context, 'Checking for new prices…');
                final result = await checkForNewPrices(ref);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                _say(context, switch (result) {
                  PriceSyncResult.updated => 'New prices downloaded.',
                  PriceSyncResult.failed =>
                    'Couldn\'t reach the price data. Try again when online.',
                  _ => 'You already have the newest prices.',
                });
              },
            ),
          ],
          footer: switch ((pricesUpdated, oldPriceDays)) {
            (null, _) => 'Prices download when you\'re online.',
            (final date?, null) => 'Price data updated ${shortDate(date)}.',
            (final date?, final days?) =>
              'Price data updated ${shortDate(date)}, $days days ago. '
                  'Food costs may be out of date.',
          },
          footerWarns: oldPriceDays != null,
        ),
        _Section('Workout', [
          _Row(
            'Sets per Muscle a Week',
            value: '${range.low}–${range.high}',
            onTap: () async {
              final r = await showDialog<SetsRange>(
                context: context,
                builder: (_) => SetsRangeDialog(current: range),
              );
              if (r != null) await db.saveSetsRange(r);
            },
          ),
        ]),
        _Section('Reminders', [
          for (final r in reminders)
            _ReminderRow(r, budgetSet: profile.weeklyBudgetRm != null),
        ]),
        _Section('App', [
          _Row(
            'Theme',
            value: _themeLabel(theme),
            onTap: () async {
              final choice = await showDialog<ThemeChoice>(
                context: context,
                builder: (context) => SimpleDialog(
                  title: const Text('Theme'),
                  children: [
                    for (final c in ThemeChoice.values)
                      ListTile(
                        // TalkBack says "selected" on the current one.
                        selected: c == theme,
                        title: Text(_themeLabel(c)),
                        subtitle: c == ThemeChoice.system
                            ? const Text('Follows your phone')
                            : null,
                        trailing: c == theme
                            ? const ExcludeSemantics(child: Icon(Icons.check))
                            : null,
                        onTap: () => Navigator.of(context).pop(c),
                      ),
                  ],
                ),
              );
              if (choice != null) await db.saveThemeChoice(choice);
            },
          ),
          SwitchRow(
            title: 'Haptics',
            subtitle:
                'Buzz when a set is saved, on a PR, when rest ends and when '
                'a scan is done.',
            padding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
            value: ref.watch(hapticsOnProvider).value ?? true,
            onChanged: db.saveHapticsOn,
          ),
          SwitchRow(
            title: 'Reduce Motion',
            subtitle:
                'Numbers and screens change without moving. Off follows '
                'your phone.',
            padding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
            value: ref.watch(currentReduceMotionProvider),
            onChanged: (on) => db.saveReduceMotion(on: on),
          ),
        ]),
        _Section('Your Data', [
          _Row(
            'Google Drive Backup',
            value: drive == null ? null : driveStatusLabel(drive),
            onTap: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              builder: (_) => const DriveBackupSheet(),
            ),
          ),
          _Row(
            'Export Data',
            value: 'JSON or CSV',
            onTap: () => _export(context, ref),
          ),
          _Row(
            'Auto-Delete Meal Photos',
            value: photoDays == null ? 'Never' : 'After $photoDays days',
            onTap: () async {
              final choice = await showDialog<(int?,)>(
                context: context,
                builder: (context) => SimpleDialog(
                  title: const Text('Auto-Delete Meal Photos'),
                  children: [
                    for (final d in photoAutoDeleteChoices)
                      ListTile(
                        selected: d == photoDays,
                        title: Text(d == null ? 'Never' : 'After $d days'),
                        trailing: d == photoDays
                            ? const ExcludeSemantics(child: Icon(Icons.check))
                            : null,
                        onTap: () => Navigator.of(context).pop((d,)),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                      child: Text(
                        'Photos from Snap Meal are kept on this phone. While '
                        'this is Never they\'re also backed up to Google Drive '
                        '(if it\'s connected). Turned on, old photos are '
                        'removed when you open the app; the meals stay.',
                        style: text.bodySmall,
                      ),
                    ),
                  ],
                ),
              );
              if (choice == null) return;
              await db.savePhotoAutoDeleteDays(choice.$1);
              // Apply it now rather than at the next start.
              await db.tidyMealPhotos(ref.read(mealPhotoStoreProvider));
            },
          ),
          _Row('Restore from a File', onTap: () => _restore(context, ref)),
          _Row(
            'Delete All Data',
            color: context.colors.danger,
            onTap: () => _deleteAll(context, ref),
          ),
        ]),
        if (ref.watch(devToolsProvider)) const _Section('Dev', [FakeDataRow()]),
        // Version, data credits and licences live on their own page.
        _Section('About', [
          _Row(
            'About App',
            value: versionLabel(),
            onTap: () => open(const AboutScreen()),
          ),
        ]),
      ],
    );
  }

  static String _trim(double v) =>
      v == v.roundToDouble() ? '${v.round()}' : '$v';

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final kind = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Backup (JSON)'),
              subtitle: const Text(
                'Everything, to restore on this or another phone.',
              ),
              onTap: () => Navigator.of(context).pop('json'),
            ),
            ListTile(
              title: const Text('Logs as CSV'),
              subtitle: const Text(
                'Food, weight and workouts for some dates, for a '
                'spreadsheet.',
              ),
              onTap: () => Navigator.of(context).pop('csv'),
            ),
          ],
        ),
      ),
    );
    if (kind == null || !context.mounted) return;
    final db = ref.read(databaseProvider);
    final share = ref.read(shareFilesProvider);
    final stamp = DateFormat('yyyy-MM-dd').format(clock.now());
    try {
      if (kind == 'json') {
        await share([
          (
            name: 'pinggan-backup-$stamp.json',
            text: await db.exportBackup(),
            mimeType: 'application/json',
          ),
        ], subject: 'Pinggan backup $stamp');
        return;
      }
      final now = clock.now();
      final range = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2020),
        lastDate: now,
        initialDateRange: DateTimeRange(
          start: DateTime(now.year, now.month, now.day - 29),
          end: now,
        ),
        helpText: 'Dates to export',
      );
      if (range == null) return;
      final files = await db.exportCsv(isoDay(range.start), isoDay(range.end));
      await share([
        for (final MapEntry(:key, :value) in files.entries)
          (name: key, text: value, mimeType: 'text/csv'),
      ], subject: 'Pinggan logs');
    } on Exception catch (e) {
      if (context.mounted) _say(context, 'Couldn\'t export: $e');
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final String? json;
    try {
      json = await ref.read(pickBackupProvider)();
    } on Exception catch (e) {
      if (context.mounted) _say(context, 'Couldn\'t open the file: $e');
      return;
    }
    if (json == null || !context.mounted) return;
    await confirmAndRestore(context, json);
  }

  /// Asks first, then replaces everything on the phone with [json] (a
  /// backup from a file or from Google Drive). True if it was restored.
  static Future<bool> confirmAndRestore(
    BuildContext context,
    String json,
  ) async {
    final when = BackupRestorer.exportedAt(json);
    final ok = await confirmDanger(
      context,
      title: 'Restore This Backup?',
      body:
          'Everything on this phone is replaced with the backup'
          '${when == null ? '' : ' from $when'}. This can\'t be undone.',
      action: 'Restore',
    );
    if (!ok || !context.mounted) return false;
    // Used after the restore, when this page may have closed.
    final providers = ProviderScope.containerOf(context, listen: false);
    try {
      await providers.read(backupRestorerProvider).restoreJson(json);
    } on BackupException catch (e) {
      if (context.mounted) _say(context, e.message);
      return false;
    }
    reloadAfterRestore(providers);
    if (context.mounted) _say(context, 'Backup restored.');
    return true;
  }

  Future<void> _deleteAll(BuildContext context, WidgetRef ref) async {
    final ok = await confirmDanger(
      context,
      title: 'Delete All Data?',
      body:
          'Your foods, logs, weights, splits, workouts, settings and Gemini '
          'key are deleted from this phone, and the app starts again from the '
          'beginning. Export a backup first if you might want them. This '
          'can\'t be undone.',
      action: 'Delete Everything',
    );
    if (!ok || !context.mounted) return;
    // This screen goes away as soon as the profile is gone, so everything
    // it needs is read first and the provider container used after.
    final container = ProviderScope.containerOf(context, listen: false);
    final scheduler = container.read(reminderSchedulerProvider);
    final db = container.read(databaseProvider);
    final photos = container.read(mealPhotoStoreProvider);
    // The key first: if the phone can't delete it, nothing else is deleted
    // either, so "deleted" is never only half true.
    try {
      await container.read(geminiKeyProvider.notifier).remove();
    } on PlatformException catch (_) {
      if (context.mounted) {
        _say(
          context,
          'Couldn\'t delete your Gemini key, so nothing was deleted. '
          'Try again.',
        );
      }
      return;
    }
    container.read(homeTabProvider.notifier).show(HomeTab.today);
    await scheduler.cancelAll();
    await db.deleteAllData();
    // No meal is left, so every meal photo goes too.
    await db.tidyMealPhotos(photos);
    container.invalidate(startupProvider);
  }

  static void _say(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
}

class _Section extends StatelessWidget {
  const _Section(
    this.title,
    this.rows, {
    this.footer,
    this.footerWarns = false,
  });
  final String title;
  final List<Widget> rows;
  final String? footer;

  /// Shows [footer] in the warning colour.
  final bool footerWarns;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(
            title,
            style: text.labelMedium?.copyWith(color: context.colors.textMuted),
          ),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: context.colors.surface,
              border: Border.all(color: context.colors.border),
              borderRadius: BorderRadius.circular(AppRadii.card),
            ),
            child: Column(
              children: [
                for (final (i, r) in rows.indexed) ...[
                  if (i > 0) const Divider(),
                  r,
                ],
              ],
            ),
          ),
          if (footer != null)
            Text(
              footer!,
              style: footerWarns
                  ? text.labelSmall?.copyWith(color: context.colors.warning)
                  : text.labelSmall,
            ),
        ],
      ),
    );
  }
}

/// The Theme setting's name, in the row and its dialog.
String _themeLabel(ThemeChoice c) => switch (c) {
  ThemeChoice.system => 'System',
  ThemeChoice.light => 'Light',
  ThemeChoice.dark => 'Dark',
};

/// A 56 dp row: label on the left, value and › on the right.
class _Row extends StatelessWidget {
  const _Row(this.label, {this.value, this.onTap, this.color});
  final String label;
  final String? value;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final labelText = Text(
      label,
      style: text.bodyLarge?.copyWith(
        color: color,
        fontWeight: color == null ? null : FontWeight.w600,
      ),
    );
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                // With a value, the label keeps its natural width (wrapping
                // past 60% of the row) and the value fills the rest, pushed
                // against the right edge.
                if (value == null)
                  Expanded(child: labelText)
                else
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth * 0.6),
                    child: labelText,
                  ),
                if (value != null) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      value!,
                      textAlign: TextAlign.right,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium?.copyWith(
                        color: context.colors.textMuted,
                      ),
                    ),
                  ),
                ],
                if (color == null && onTap != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Icon(
                      Icons.chevron_right,
                      color: context.colors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A reminder: tap the row to change its time, the switch to turn it on
/// or off (FR-NOTIF-4).
class _ReminderRow extends ConsumerWidget {
  const _ReminderRow(this.r, {required this.budgetSet});
  final ReminderSetting r;
  final bool budgetSet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final timed = r.kind != ReminderKind.budget;
    final (label, sub) = switch (r.kind) {
      ReminderKind.meal => (slotName(r.slot!), null),
      ReminderKind.workout => ('Workout', 'On your training days'),
      ReminderKind.budget => (
        'Budget Alerts',
        budgetSet
            ? 'At 80% and 100% of your weekly budget'
            : 'Set a weekly food budget first',
      ),
    };
    final db = ref.read(databaseProvider);

    Future<void> save({int? minute, bool? enabled}) => db.saveReminder(
      r.kind,
      r.slot,
      minuteOfDay: minute ?? r.minuteOfDay,
      enabled: enabled ?? r.enabled,
    );

    Future<void> toggle(bool on) async {
      if (on) {
        final allowed = await ref
            .read(reminderSchedulerProvider)
            .ensurePermission();
        if (!allowed) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Notifications are off for Pinggan. Turn them on in the '
                  'phone\'s settings to get reminders.',
                ),
              ),
            );
          }
          return;
        }
      }
      await save(enabled: on);
    }

    Future<void> pickTime() async {
      final t = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(
          hour: r.minuteOfDay ~/ 60,
          minute: r.minuteOfDay % 60,
        ),
      );
      if (t != null) await save(minute: t.hour * 60 + t.minute);
    }

    return InkWell(
      onTap: timed ? pickTime : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: label,
                        children: [
                          if (timed)
                            TextSpan(
                              text: ' · ${minuteLabel(r.minuteOfDay)}',
                              style: TextStyle(color: context.colors.textMuted),
                            ),
                        ],
                      ),
                      style: text.bodyLarge,
                    ),
                    if (sub != null) Text(sub, style: text.bodySmall),
                  ],
                ),
              ),
              Semantics(
                label: '$label reminder',
                child: Switch(
                  value: r.enabled,
                  onChanged: r.kind == ReminderKind.budget && !budgetSet
                      ? null
                      : toggle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
