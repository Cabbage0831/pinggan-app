import 'dart:math';

/// A point on the map, in degrees.
typedef LatLng = ({double lat, double lng});

/// Great-circle distance in km (haversine). Good to a few metres at the
/// distances between shops.
double distanceKm(LatLng a, LatLng b) {
  const r = 6371.0088; // mean Earth radius, km
  double rad(double d) => d * pi / 180;
  final dLat = rad(b.lat - a.lat);
  final dLng = rad(b.lng - a.lng);
  final h =
      pow(sin(dLat / 2), 2) +
      cos(rad(a.lat)) * cos(rad(b.lat)) * pow(sin(dLng / 2), 2);
  return 2 * r * asin(sqrt(h));
}

/// 0.42 → "420 m", 3.24 → "3.2 km", 15.6 → "16 km".
String distanceLabel(double km) {
  if (km < 1) return '${(km * 1000 / 10).round() * 10} m';
  if (km < 10) return '${km.toStringAsFixed(1)} km';
  return '${km.round()} km';
}

/// The [limit] nearest of [items] to [here], nearest first, with their
/// distances. Items without a place are left out.
List<(T, double)> nearest<T>(
  Iterable<T> items,
  LatLng here,
  LatLng? Function(T) placeOf, {
  int limit = 30,
}) {
  final out = [
    for (final i in items)
      if (placeOf(i) case final p?) (i, distanceKm(here, p)),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  return out.take(limit).toList();
}
