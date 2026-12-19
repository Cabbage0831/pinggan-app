import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;

import '../app/config.dart';
import 'drive_backup.dart';

/// Fetches every page of a Drive file list, in order, by passing each
/// page's `nextPageToken` to [fetchPage] until Drive sends none.
@visibleForTesting
Future<List<drive.File>> listAllPages(
  Future<drive.FileList> Function(String? pageToken) fetchPage,
) async {
  final all = <drive.File>[];
  String? token;
  do {
    final page = await fetchPage(token);
    all.addAll(page.files ?? []);
    token = page.nextPageToken;
  } while (token?.isNotEmpty ?? false);
  return all;
}

/// Backups in the user's own Google Drive, in its hidden app folder (scope
/// drive.appdata: Pinggan can't see the rest of their Drive, and they
/// don't see these files in it).
class GoogleDriveStore implements DriveStore {
  GoogleDriveStore({GoogleSignIn? signIn})
    : _signIn = signIn ?? GoogleSignIn.instance;

  final GoogleSignIn _signIn;
  static const _scopes = [drive.DriveApi.driveAppdataScope];
  static const _folder = 'appDataFolder';
  Future<void>? _ready;

  /// The signed-in account, kept for this run of the app so each Drive call
  /// doesn't ask Android to sign in again (which can show a prompt).
  GoogleSignInAccount? _account;

  Future<void> _init() =>
      _ready ??= _signIn.initialize(serverClientId: googleWebClientId);

  @override
  Future<String?> connect() async {
    await _init();
    try {
      final account = await _signIn.authenticate(scopeHint: _scopes);
      // Only ask for Drive access if this account hasn't already given it.
      final granted = await account.authorizationClient.authorizationForScopes(
        _scopes,
      );
      if (granted == null) {
        await account.authorizationClient.authorizeScopes(_scopes);
      }
      _account = account;
      return account.email;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      throw DriveBackupException(_explain(e));
    }
  }

  @override
  Future<void> disconnect() async {
    await _init();
    try {
      _account = null;
      await _signIn.disconnect();
    } on GoogleSignInException {
      // Already signed out: nothing to undo.
    }
  }

  /// Runs [job] with Drive access, without asking the user (so it works
  /// for the automatic backup). An expired token is dropped and fetched
  /// again once.
  Future<T> _withDrive<T>(Future<T> Function(drive.DriveApi api) job) async {
    await _init();
    for (var attempt = 0; ; attempt++) {
      final account = _account ??= await _signIn
          .attemptLightweightAuthentication();
      final authz =
          await (account?.authorizationClient ?? _signIn.authorizationClient)
              .authorizationForScopes(_scopes);
      if (authz == null) {
        throw const DriveBackupException(
          'Google Drive needs you to connect again. Disconnect, then '
          'Connect Google Drive.',
        );
      }
      final client = authz.authClient(scopes: _scopes);
      try {
        return await job(drive.DriveApi(client));
      } on drive.DetailedApiRequestError catch (e) {
        if (e.status == 401 && attempt == 0) {
          await _signIn.authorizationClient.clearAuthorizationToken(
            accessToken: authz.accessToken,
          );
          continue;
        }
        rethrow;
      } finally {
        client.close();
      }
    }
  }

  @override
  Future<void> upload(String name, List<int> bytes) => _withDrive(
    (api) => api.files.create(
      drive.File(name: name, parents: [_folder]),
      uploadMedia: drive.Media(
        Stream.value(bytes),
        bytes.length,
        contentType: 'application/gzip',
      ),
    ),
  );

  @override
  Future<List<DriveFile>> list() => _withDrive((api) async {
    final result = await listAllPages(
      (token) => api.files.list(
        spaces: _folder,
        orderBy: 'modifiedTime desc',
        pageSize: 1000,
        $fields: 'nextPageToken,files(id,name,modifiedTime,size)',
        pageToken: token,
      ),
    );
    return [
      for (final f in result)
        if (f.id != null)
          (
            id: f.id!,
            name: f.name ?? '',
            modified: (f.modifiedTime ?? DateTime(0)).toLocal(),
            bytes: int.tryParse(f.size ?? '') ?? 0,
          ),
    ];
  });

  @override
  Future<List<int>> download(String id) => _withDrive((api) async {
    final media = await api.files.get(
      id,
      downloadOptions: drive.DownloadOptions.fullMedia,
    ) as drive.Media;
    final bytes = <int>[];
    await for (final chunk in media.stream) {
      bytes.addAll(chunk);
    }
    return bytes;
  });

  @override
  Future<void> delete(String id) => _withDrive((api) => api.files.delete(id));

  static String _explain(GoogleSignInException e) => switch (e.code) {
    GoogleSignInExceptionCode.clientConfigurationError ||
    GoogleSignInExceptionCode.providerConfigurationError =>
      'Google sign-in isn\'t set up for this build of the app (check the '
          'Android OAuth client\'s package name and SHA-1).',
    GoogleSignInExceptionCode.interrupted =>
      'Sign-in was interrupted. Try again.',
    _ => 'Couldn\'t sign in to Google: ${e.description ?? e.code.name}',
  };
}
