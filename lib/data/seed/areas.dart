import 'dart:convert';

import 'package:flutter/services.dart';

/// States and districts as named in PriceCatcher, built by
/// `tool/build_areas.py`.
const areasAsset = 'assets/data/areas.json';

class StateAreas {
  const StateAreas(this.name, this.districts);
  final String name;
  final List<String> districts;
}

Future<List<StateAreas>> loadAreas({AssetBundle? bundle}) async {
  final data = jsonDecode(
    await (bundle ?? rootBundle).loadString(areasAsset, cache: false),
  ) as Map<String, dynamic>;
  return [
    for (final s in (data['states'] as List).cast<Map<String, dynamic>>())
      StateAreas(s['name'] as String, (s['districts'] as List).cast<String>()),
  ];
}
