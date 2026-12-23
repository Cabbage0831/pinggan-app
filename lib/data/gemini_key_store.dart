import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The user's own Gemini key, encrypted with a key held by the Android
/// Keystore. It's never in the database, so no export or Drive backup has
/// it, and Android's own backup skips it (res/xml/data_extraction_rules.xml,
/// which names this plugin's default files: don't set a storage namespace).
class GeminiKeyStore {
  const GeminiKeyStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;
  static const _name = 'gemini_api_key';

  Future<String?> read() => _storage.read(key: _name);
  Future<void> write(String key) => _storage.write(key: _name, value: key);
  Future<void> delete() => _storage.delete(key: _name);
}
