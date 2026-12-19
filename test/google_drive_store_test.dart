import 'package:flutter_test/flutter_test.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:pinggan_app/data/google_drive_store.dart';

void main() {
  group('listAllPages', () {
    test('follows nextPageToken across pages', () async {
      final pages = {
        null: drive.FileList(
          files: [drive.File(id: 'a')],
          nextPageToken: 'p2',
        ),
        'p2': drive.FileList(
          files: [drive.File(id: 'b')],
          nextPageToken: 'p3',
        ),
        'p3': drive.FileList(files: [drive.File(id: 'c')], nextPageToken: null),
      };
      final asked = <String?>[];
      final files = await listAllPages((token) async {
        asked.add(token);
        return pages[token]!;
      });
      expect(files.map((f) => f.id), ['a', 'b', 'c']);
      expect(asked, [null, 'p2', 'p3']);
    });

    test('one page, no token: asks once', () async {
      final pages = {
        null: drive.FileList(files: [drive.File(id: 'a')], nextPageToken: null),
      };
      final asked = <String?>[];
      final files = await listAllPages((token) async {
        asked.add(token);
        return pages[token]!;
      });
      expect(files.map((f) => f.id), ['a']);
      expect(asked, [null]);
    });

    test('keeps going past an empty page that has a token', () async {
      final pages = {
        null: drive.FileList(
          files: [drive.File(id: 'a')],
          nextPageToken: 'p2',
        ),
        'p2': drive.FileList(files: [], nextPageToken: 'p3'),
        'p3': drive.FileList(files: [drive.File(id: 'c')]),
      };
      final asked = <String?>[];
      final files = await listAllPages((token) async {
        asked.add(token);
        return pages[token]!;
      });
      expect(files.map((f) => f.id), ['a', 'c']);
      expect(asked, [null, 'p2', 'p3']);
    });
  });
}
