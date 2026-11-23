import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// A file to hand to another app: its name, text and type.
typedef OutFile = ({String name, String text, String mimeType});

/// Hands files to the phone's share sheet (save to Files or Drive, send
/// by email…). Tests override it.
final shareFilesProvider =
    Provider<Future<void> Function(List<OutFile> files, {String? subject})>(
      (ref) => _share,
    );

/// Lets the user pick a backup file; its text, or null if cancelled.
/// Tests override it.
final pickBackupProvider = Provider<Future<String?> Function()>(
  (ref) => _pickBackup,
);

Future<void> _share(List<OutFile> files, {String? subject}) async {
  final dir = await getTemporaryDirectory();
  final out = <XFile>[];
  for (final f in files) {
    final path = p.join(dir.path, f.name);
    await File(path).writeAsString(f.text, encoding: utf8);
    out.add(XFile(path, mimeType: f.mimeType, name: f.name));
  }
  await SharePlus.instance.share(ShareParams(files: out, subject: subject));
}

Future<String?> _pickBackup() async {
  final file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: ['json'],
  );
  if (file == null) return null;
  return utf8.decode(await file.readAsBytes(), allowMalformed: true);
}
