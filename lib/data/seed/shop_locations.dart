import 'dart:convert';

import 'package:flutter/services.dart';

/// PriceCatcher shops with where they are, by premise code, built by
/// `tool/build_shop_locations.py`. Covers Selangor, Kuala Lumpur and
/// Putrajaya, without shops that had stopped reporting prices.
const shopLocationsAsset = 'assets/data/shop_locations.json';

typedef ShopLocation = ({
  String name,
  String? type,
  String district,
  String state,
  double lat,
  double lng,
  String address,
});

Map<int, ShopLocation> parseShopLocations(Map<String, dynamic> data) => {
  for (final MapEntry(:key, :value)
      in (data['shops'] as Map).cast<String, Map<String, dynamic>>().entries)
    int.parse(key): (
      name: value['name'] as String,
      type: value['type'] as String?,
      district: value['district'] as String,
      state: value['state'] as String,
      lat: (value['lat'] as num).toDouble(),
      lng: (value['lng'] as num).toDouble(),
      address: value['address'] as String,
    ),
};

Future<Map<int, ShopLocation>> loadShopLocations({AssetBundle? bundle}) async =>
    parseShopLocations(
      jsonDecode(
        await (bundle ?? rootBundle).loadString(
          shopLocationsAsset,
          cache: false,
        ),
      ) as Map<String, dynamic>,
    );

Future<Map<int, ShopLocation>>? _cached;

/// [loadShopLocations], read once per run. Empty when the asset can't be
/// read (e.g. in tests without Flutter's asset bundle).
Future<Map<int, ShopLocation>> cachedShopLocations() => _cached ??=
    loadShopLocations().catchError((Object _) => <int, ShopLocation>{});
