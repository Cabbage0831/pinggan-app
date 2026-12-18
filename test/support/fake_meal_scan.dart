import 'dart:io';
import 'dart:typed_data';

import 'package:pinggan_app/data/meal_photos.dart';
import 'package:pinggan_app/data/meal_scanner.dart';
import 'package:pinggan_app/domain/meal_scan.dart';

/// Answers every meal scan with [result], or throws [error].
class FakeMealScanner implements MealScanner {
  FakeMealScanner({this.result, this.error, this.isAvailable = true});

  final MealScan? result;
  final MealScanException? error;
  String? lastNote;
  List<String> lastDishes = const [];
  bool? lastLiteOnly;

  @override
  final bool isAvailable;

  @override
  Future<MealScan> scan(
    Uint8List jpeg, {
    String? note,
    List<String> myDishes = const [],
    bool liteOnly = false,
  }) async {
    lastNote = note;
    lastDishes = myDishes;
    lastLiteOnly = liteOnly;
    if (error case final e?) throw e;
    return result!;
  }
}

/// Meal photos in memory.
class MemoryMealPhotoStore implements MealPhotoStore {
  final photos = <String, Uint8List>{};
  Directory? _dir;

  @override
  Future<void> save(String name, Uint8List bytes) async => photos[name] = bytes;

  /// A real file, so screens can show it.
  @override
  Future<File?> file(String name) async {
    final bytes = photos[name];
    if (bytes == null) return null;
    _dir ??= Directory.systemTemp.createTempSync('meal_photos');
    final f = File('${_dir!.path}/$name');
    f.writeAsBytesSync(bytes);
    return f;
  }

  @override
  Future<void> delete(String name) async => photos.remove(name);

  @override
  Future<List<String>> names() async => photos.keys.toList();
}

/// Nasi lemak with fried chicken, as Gemini might see it: 785 kcal.
MealScan nasiLemakScan({
  String? model,
  String confidence = 'medium',
  double sambalGrams = 30,
}) => MealScan.fromJson({
  'isFood': true,
  'dishName': 'Nasi lemak with fried chicken',
  'items': [
    {
      'name': 'Coconut rice',
      'grams': 200,
      'kcal': 380,
      'proteinG': 7,
      'carbG': 62,
      'fatG': 11,
    },
    {
      'name': 'Fried chicken drumstick',
      'grams': 120,
      'kcal': 300,
      'proteinG': 26,
      'carbG': 6,
      'fatG': 19,
    },
    {
      'name': 'Sambal',
      'grams': sambalGrams,
      'kcal': 105,
      'proteinG': 1,
      'carbG': 8,
      'fatG': 8,
    },
  ],
  'confidence': confidence,
  'notes': 'Sambal amount hard to see',
}, model: model);
