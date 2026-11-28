import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/reminders.dart';
import '../../app/version.dart';
import '../../data/backup.dart';
import '../../data/database.dart';
import '../../data/queries.dart';
import '../../data/settings_queries.dart';
import '../../domain/reminders.dart';
import '../../domain/splits.dart';
import '../../domain/targets.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../log_food/log_food_screen.dart';
import '../onboarding/about_you_screen.dart';
import '../onboarding/goal_screen.dart';
import '../shell/home_shell.dart';
import 'file_actions.dart';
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
    final profile = ref.watch(profileProvider).value;
    final goal = ref.watch(activeGoalProvider).value;
    final weight = ref.watch(latestWeightProvider).value;
    final myFoods = ref.watch(_myFoodsCountProvider).value ?? 0;
    final myPrices = ref.watch(personalPricesProvider).value?.length ?? 0;
    final range = ref.watch(setsRangeProvider).value ?? defaultSetsRange;
    final reminders = ref.watch(remindersProvider).value ?? const [];
    final pricesUpdated = ref.watch(pricesUpdatedProvider).value;
    final ownShop = ref.watch(_ownShopProvider).value;
    final shopCode = profile?.favouritePremiseCode;
    final shop = shopCode == null
        ? null
        : ref.watch(_shopProvider(shopCode)).value;
    if (profile == null || goal == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final db = ref.read(databaseProvider);

    void open(Widget page) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
        children: [
          Text('Settings', style: text.headlineLarge),
          const SizedBox(height: 18),
          SectionCard(
            dark: true,
            gap: 6,
            children: [
              Text(
                'Not signed in',
                style: text.titleSmall?.copyWith(color: AppColors.surface),
              ),
              Text(
                'Your data is only on this phone. Keep a copy with Export '
                'data below. Sign-in and sync come in a later version.',
                style: text.bodySmall?.copyWith(color: AppColors.onDarkMuted),
              ),
            ],
          ),
          _Section('Goal', [
            _Row(
              goalLabel(goal.type, goal.rateKgPerWeek),
              value: kcal(goal.kcalTarget),
              onTap: weight == null
                  ? null
                  : () => open(
                      GoalScreen(
                        body: BodyInput(
                          sex: profile.sex,
                          age: DateTime.now().year - profile.birthYear,
                          heightCm: profile.heightCm,
                          weightKg: weight.weightKg,
                          activity: profile.activityLevel,
                          trainingDays: profile.trainingDaysPerWeek,
                        ),
                        state: profile.state,
                        district: profile.district,
                        editing: true,
                      ),
                    ),
            ),
            _Row(
              'About you',
              value:
                  '${_trim(profile.heightCm)} cm · '
                  '${profile.trainingDaysPerWeek} training days',
              onTap: () => open(const AboutYouScreen(editing: true)),
            ),
          ]),
          _Section('Food', [
            _Row(
              'My foods',
              value: '$myFoods food${myFoods == 1 ? '' : 's'}',
              onTap: () =>
                  open(const LogFoodScreen(pushed: true, myFoods: true)),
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
                'Favourite shop',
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
                'My prices',
                value: '$myPrices food${myPrices == 1 ? '' : 's'}',
                onTap: () => open(const MyPricesScreen()),
              ),
              _Row(
                'Weekly food budget',
                value: profile.weeklyBudgetRm == null
                    ? 'None'
                    : rm(profile.weeklyBudgetRm!),
                onTap: () async {
                  final v = await showDialog<double>(
                    context: context,
                    builder: (_) =>
                        BudgetDialog(current: profile.weeklyBudgetRm),
                  );
                  if (v == null) return;
                  await db.saveBudget(v > 0 ? v : null);
                },
              ),
            ],
            footer: pricesUpdated == null
                ? 'Prices download when you\'re online.'
                : 'Price data updated ${shortDate(pricesUpdated)}.',
          ),
          _Section('Workout', [
            _Row(
              'Sets per muscle a week',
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
          _Section('Your data', [
            _Row(
              'Export data',
              value: 'JSON or CSV',
              onTap: () => _export(context, ref),
            ),
            _Row('Restore from a file', onTap: () => _restore(context, ref)),
            _Row(
              'Delete all data',
              color: AppColors.danger,
              onTap: () => _deleteAll(context, ref),
            ),
          ]),
          const SizedBox(height: 18),
          Text(
            'About Pinggan · version $appVersion',
            style: text.labelMedium?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 6),
          Text(
            'Prices: DOSM PriceCatcher (CC BY 4.0). Shop locations: © '
            'OpenStreetMap contributors (ODbL). Nutrition: USDA '
            'FoodData Central and SG FoodID (Health Promotion Board, '
            'Singapore). Pinggan gives general estimates, not medical '
            'advice.',
            style: text.labelSmall,
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => showLicensePage(
                context: context,
                applicationName: 'Pinggan',
                applicationVersion: appVersion,
              ),
              child: const Text('Licences'),
            ),
          ),
        ],
      ),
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
    final stamp = DateFormat('yyyy-MM-dd').format(DateTime.now());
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
      final now = DateTime.now();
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
    final when = _exportedAt(json);
    final ok = await _confirm(
      context,
      title: 'Restore this backup?',
      body:
          'Everything on this phone is replaced with the backup'
          '${when == null ? '' : ' from $when'}. This can\'t be undone.',
      action: 'Restore',
    );
    if (!ok || !context.mounted) return;
    try {
      await ref.read(databaseProvider).restoreBackup(json);
    } on BackupException catch (e) {
      if (context.mounted) _say(context, e.message);
      return;
    } on Exception {
      if (context.mounted) {
        _say(context, 'This backup couldn\'t be read. Nothing was changed.');
      }
      return;
    }
    // Loads the bundled foods and exercises again over the restored data.
    ref.invalidate(startupProvider);
    ref.invalidate(priceBookProvider);
    if (context.mounted) _say(context, 'Backup restored.');
  }

  static String? _exportedAt(String json) {
    try {
      final at = (jsonDecode(json) as Map)['exportedAt'] as String;
      return DateFormat('d MMM y').format(DateTime.parse(at));
    } on Object {
      return null;
    }
  }

  Future<void> _deleteAll(BuildContext context, WidgetRef ref) async {
    final ok = await _confirm(
      context,
      title: 'Delete all data?',
      body:
          'Your foods, logs, weights, splits, workouts and settings are '
          'deleted from this phone, and the app starts again from the '
          'beginning. Export a backup first if you might want them. This '
          'can\'t be undone.',
      action: 'Delete everything',
    );
    if (!ok || !context.mounted) return;
    // This screen goes away as soon as the profile is gone, so everything
    // it needs is read first and the provider container used after.
    final container = ProviderScope.containerOf(context, listen: false);
    final scheduler = container.read(reminderSchedulerProvider);
    final db = container.read(databaseProvider);
    container.read(homeTabProvider.notifier).show(HomeTab.today);
    await scheduler.cancelAll();
    await db.deleteAllData();
    container.invalidate(startupProvider);
  }

  static Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String body,
    required String action,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  static void _say(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.rows, {this.footer});
  final String title;
  final List<Widget> rows;
  final String? footer;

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
            style: text.labelMedium?.copyWith(color: AppColors.textMuted),
          ),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.border),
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
          if (footer != null) Text(footer!, style: text.labelSmall),
        ],
      ),
    );
  }
}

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
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
                if (color == null && onTap != null)
                  const Padding(
                    padding: EdgeInsets.only(left: 4),
                    child: Icon(
                      Icons.chevron_right,
                      color: AppColors.textMuted,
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
        'Budget alerts',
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
                              style: const TextStyle(
                                color: AppColors.textMuted,
                              ),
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
