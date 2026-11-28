import 'package:pinggan_app/data/drive_backup.dart';

/// Google Drive in memory: an app folder of files, and a switch to make the
/// next calls fail like a dropped connection.
class FakeDrive implements DriveStore {
  FakeDrive({this.account = 'me@example.com'});

  /// Who signs in; null acts like the user cancelling.
  String? account;
  bool failing = false;
  bool connected = false;
  final files = <String, (String name, List<int> bytes, DateTime at)>{};
  var _n = 0;

  /// Upload times: each file is a minute after the last.
  DateTime clock = DateTime(2026, 11, 1, 9);

  void _check() {
    if (failing) throw Exception('no connection');
  }

  @override
  Future<String?> connect() async {
    _check();
    connected = account != null;
    return account;
  }

  @override
  Future<void> disconnect() async => connected = false;

  @override
  Future<void> upload(String name, List<int> bytes) async {
    _check();
    clock = clock.add(const Duration(minutes: 1));
    files['f${_n++}'] = (name, bytes, clock);
  }

  @override
  Future<List<DriveFile>> list() async {
    _check();
    return [
      for (final MapEntry(key: id, value: (name, bytes, at)) in files.entries)
        (id: id, name: name, modified: at, bytes: bytes.length),
    ]..sort((a, b) => b.modified.compareTo(a.modified));
  }

  @override
  Future<List<int>> download(String id) async {
    _check();
    return files[id]!.$2;
  }

  @override
  Future<void> delete(String id) async {
    _check();
    files.remove(id);
  }
}
