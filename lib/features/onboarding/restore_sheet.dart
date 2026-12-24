import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/reminders.dart';
import '../../data/backup.dart';
import '../../data/backup_restorer.dart';
import '../../data/drive_backup.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../settings/drive_backup_sheet.dart' show driveTime;
import '../settings/file_actions.dart';

/// "I Have a Backup" on the Welcome screen: restore from a file or from
/// Google Drive before setting anything up. Nothing is on the phone yet,
/// so there's no "replace everything?" warning, and no Back Up button (an
/// empty backup would push a real one out of the few Drive keeps).
class RestoreSheet extends ConsumerStatefulWidget {
  const RestoreSheet({super.key});

  @override
  ConsumerState<RestoreSheet> createState() => _RestoreSheetState();
}

class _RestoreSheetState extends ConsumerState<RestoreSheet> {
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
    } on BackupException catch (e) {
      if (mounted) setState(() => _problem = e.message);
    } on DriveBackupException catch (e) {
      if (mounted) setState(() => _problem = e.message);
    } on Exception {
      if (mounted) {
        setState(
          () => _problem =
              'Couldn\'t reach Google Drive. Check the connection and try '
              'again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Restores the backup [backup] gives, then closes everything above the
  /// start screen, which shows Home by itself once the restored profile
  /// is read. The reload and the close happen as soon as the data is back
  /// (BUG-051); a Drive backup's meal photos follow after. What's needed
  /// afterwards is read first: this sheet is gone by then.
  Future<void> _restore(
    Future<String> Function(BackupRestorer restorer) backup, {
    bool photosFromDrive = false,
  }) => _run(() async {
    final providers = ProviderScope.containerOf(context, listen: false);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final restorer = providers.read(backupRestorerProvider);
    await restorer.restoreJson(await backup(restorer));
    reloadAfterRestore(providers);
    navigator.popUntil((r) => r.isFirst);
    messenger.showSnackBar(const SnackBar(content: Text('Backup restored.')));
    await allowRestoredReminders(providers);
    if (photosFromDrive && !await restorer.restorePhotos()) {
      messenger.showSnackBar(
        const SnackBar(content: Text(BackupRestorer.photosMissing)),
      );
    }
  });

  Future<void> _fromFile() async {
    final String? json;
    try {
      json = await ref.read(pickBackupProvider)();
    } on Exception catch (e) {
      if (mounted) setState(() => _problem = 'Couldn\'t open the file: $e');
      return;
    }
    if (json == null || !mounted) return;
    final backup = json;
    await _restore((_) async => backup);
  }

  Future<void> _fromDrive(DriveFile file) =>
      _restore((r) => r.download(file), photosFromDrive: true);

  Future<void> _listDrive() => _run(() async {
    final files = await ref.read(backupRestorerProvider).driveBackups();
    // Null: they cancelled signing in.
    if (files != null && mounted) setState(() => _backups = files);
  });

  /// For someone who signed in with the account that has no backups.
  Future<void> _switchAccount() => _run(() async {
    await ref.read(backupRestorerProvider).signOutOfDrive();
    if (mounted) setState(() => _backups = null);
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final account = ref.watch(driveStatusProvider).value?.account;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            const CardTitle(Icons.restore, 'Restore a Backup'),
            Text(
              'Pick up where you left off: your foods, logs, weights, '
              'workouts and settings come back as they were.',
              style: text.bodySmall,
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : _fromFile,
              icon: const Icon(Icons.file_open_outlined),
              label: const Text('Restore from a File'),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : _listDrive,
              icon: const Icon(Icons.add_to_drive_outlined),
              label: const Text('Restore from Google Drive'),
            ),
            if (account != null)
              Row(
                children: [
                  Icon(Icons.account_circle_outlined, color: scheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      account,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium,
                    ),
                  ),
                  TextButton(
                    onPressed: _busy ? null : _switchAccount,
                    child: const Text('Use Another Account'),
                  ),
                ],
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
                    onTap: _busy ? null : () => _fromDrive(f),
                  ),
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
}
