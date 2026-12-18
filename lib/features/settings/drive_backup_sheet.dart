import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/drive_backup.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import 'settings_screen.dart';

/// "28 Nov, 10:20 pm".
String driveTime(DateTime t) => DateFormat('d MMM, h:mm a').format(t);

/// The Settings row's value for Drive backup.
String driveStatusLabel(DriveStatus s) => switch (s) {
  (account: null, auto: _, lastOk: _, lastError: _) => 'Off',
  (account: _, auto: _, lastOk: _, lastError: _?) => 'Couldn\'t Back Up',
  (account: _, auto: _, lastOk: final t?, lastError: null) =>
    'Backed Up ${driveTime(t)}',
  _ => 'Connected',
};

/// Google Drive backup: connect, back up now or daily, restore a kept
/// backup. Backups live in Drive's hidden app folder (only Pinggan sees
/// them); the last [keepDriveBackups] are kept.
class DriveBackupSheet extends ConsumerStatefulWidget {
  const DriveBackupSheet({super.key});

  @override
  ConsumerState<DriveBackupSheet> createState() => _DriveBackupSheetState();
}

class _DriveBackupSheetState extends ConsumerState<DriveBackupSheet> {
  bool _busy = false;
  String? _problem;
  List<DriveFile>? _backups;

  /// Runs [job] with the buttons disabled; a failure shows in the sheet.
  Future<void> _run(Future<void> Function() job) async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await job();
    } on Exception catch (e) {
      if (mounted) setState(() => _problem = _say(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static String _say(Exception e) => e is DriveBackupException
      ? e.message
      : 'Couldn\'t reach Google Drive. Check the connection and try again.';

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final db = ref.read(databaseProvider);
    final drive = ref.read(driveStoreProvider);
    final status = ref.watch(driveStatusProvider).value;
    final connected = status?.account != null;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            const CardTitle(Icons.add_to_drive_outlined, 'Google Drive Backup'),
            Text(
              'Backups go to a hidden Pinggan folder in your own Google '
              'Drive that only Pinggan can see. The last $keepDriveBackups '
              'are kept.',
              style: text.bodySmall,
            ),
            if (!connected)
              FilledButton.icon(
                onPressed: _busy
                    ? null
                    : () => _run(() => db.connectDrive(drive)),
                icon: const Icon(Icons.login),
                label: const Text('Connect Google Drive'),
              )
            else ...[
              Row(
                children: [
                  Icon(Icons.account_circle_outlined, color: scheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      status!.account!,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium,
                    ),
                  ),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => _run(() async {
                            await db.disconnectDrive(drive);
                            _backups = null;
                          }),
                    child: const Text('Disconnect'),
                  ),
                ],
              ),
              Text(
                switch (status) {
                  (lastError: _?, lastOk: _, account: _, auto: _) =>
                    'The last backup didn\'t go through. Try Back Up Now.',
                  (lastOk: final t?, lastError: null, account: _, auto: _) =>
                    'Last backed up ${driveTime(t)}.',
                  _ => 'No backup yet.',
                },
                style: text.bodySmall?.copyWith(
                  color: status.lastError != null
                      ? context.colors.danger
                      : null,
                ),
              ),
              FilledButton.icon(
                onPressed: _busy
                    ? null
                    : () => _run(() async {
                        await db.backUpToDrive(
                          drive,
                          photos: ref.read(mealPhotoStoreProvider),
                        );
                        _backups = null;
                      }),
                icon: const Icon(Icons.cloud_upload_outlined),
                label: const Text('Back Up Now'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Back Up Automatically'),
                subtitle: const Text('Once a day, when you open the app.'),
                value: status.auto,
                onChanged: _busy ? null : db.setAutoDriveBackup,
              ),
              OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () => _run(() async {
                        final files = await db.listDriveBackups(drive);
                        if (mounted) setState(() => _backups = files);
                      }),
                icon: const Icon(Icons.restore),
                label: const Text('Restore from Google Drive'),
              ),
              if (_backups case final files?)
                if (files.isEmpty)
                  Text('No backups in Drive yet.', style: text.bodySmall)
                else
                  for (final f in files)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.history, color: scheme.primary),
                      title: Text(driveTime(f.modified)),
                      subtitle: Text(
                        '${(f.bytes / 1024).ceil()} KB',
                        style: text.bodySmall,
                      ),
                      onTap: _busy ? null : () => _restore(f),
                    ),
            ],
            if (_busy) const LinearProgressIndicator(),
            if (_problem case final p?)
              Text(
                p,
                style: text.bodySmall?.copyWith(color: context.colors.danger),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _restore(DriveFile file) async {
    String? json;
    await _run(() async {
      json = await ref
          .read(databaseProvider)
          .downloadDriveBackup(ref.read(driveStoreProvider), file);
    });
    final backup = json;
    if (backup == null || !mounted) return;
    final restored = await SettingsScreen.confirmAndRestore(
      context,
      ref,
      backup,
    );
    if (!restored) return;
    // Meals with photos get them back from Drive (best effort: the meals
    // are restored either way).
    try {
      await ref
          .read(databaseProvider)
          .restorePhotosFromDrive(
            ref.read(driveStoreProvider),
            ref.read(mealPhotoStoreProvider),
          );
    } on Object catch (_) {}
    if (mounted) Navigator.of(context).pop();
  }
}
