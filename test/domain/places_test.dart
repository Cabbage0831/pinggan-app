import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/seed/shop_locations.dart';
import 'package:pinggan_app/domain/places.dart';

void main() {
  test('distance between two points', () {
    // Mydin Selayang to Pasar Selayang Baru: about 1.4 km.
    const mydin = (lat: 3.241501, lng: 101.652571);
    const pasar = (lat: 3.244127, lng: 101.665281);
    expect(distanceKm(mydin, pasar), closeTo(1.44, 0.02));
    expect(distanceKm(mydin, mydin), 0);
    // One degree of latitude is about 111 km.
    expect(
      distanceKm((lat: 3, lng: 101), (lat: 4, lng: 101)),
      closeTo(111.2, 0.1),
    );
  });

  test('distance labels', () {
    expect(distanceLabel(0.424), '420 m');
    expect(distanceLabel(3.24), '3.2 km');
    expect(distanceLabel(15.6), '16 km');
  });

  test('nearest first, places left out', () {
    const here = (lat: 3.0, lng: 101.5);
    final out = nearest(
      ['far', 'none', 'near'],
      here,
      (s) => switch (s) {
        'near' => (lat: 3.01, lng: 101.5),
        'far' => (lat: 3.2, lng: 101.5),
        _ => null,
      },
      limit: 5,
    );
    expect(out.map((e) => e.$1), ['near', 'far']);
    expect(nearest(['far', 'near'], here, (_) => here, limit: 1), hasLength(1));
  });

  test('the bundled shop locations', () {
    final data = jsonDecode(
      File('assets/data/shop_locations.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final shops = parseShopLocations(data);
    expect(shops, hasLength(331));
    for (final s in shops.values) {
      expect(s.lat, inInclusiveRange(2.5, 3.9));
      expect(s.lng, inInclusiveRange(100.9, 102));
      expect(s.address, isNotEmpty);
    }
    // Giant Batu Caves priced nothing since 6 Nov, so it's left out.
    expect(shops.containsKey(3318), isFalse);
    expect(shops[5179]!.lat, 3.241501);
  });
}
