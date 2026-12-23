import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Runs around every test file: no Gemini key saved, and no plugin needed to
/// find that out.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  FlutterSecureStorage.setMockInitialValues({});
  await testMain();
}
