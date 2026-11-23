import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../domain/places.dart';

/// Why the phone's location couldn't be found, in words for the user.
class LocationProblem implements Exception {
  const LocationProblem(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Finds roughly where the phone is, asking permission the first time.
/// Used only to sort shops by distance; it's never stored or sent.
/// Throws [LocationProblem]. Tests override it.
final findMeProvider = Provider<Future<LatLng> Function()>((ref) => _findMe);

Future<LatLng> _findMe() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw const LocationProblem(
      'Location is off on this phone. Turn it on to sort by distance.',
    );
  }
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    throw const LocationProblem(
      'Pinggan isn\'t allowed to use your location. You can allow it in the '
      'phone\'s settings, or pick a shop from the list.',
    );
  }
  try {
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 20),
      ),
    );
    return (lat: p.latitude, lng: p.longitude);
  } on Exception {
    final last = await Geolocator.getLastKnownPosition();
    if (last != null) return (lat: last.latitude, lng: last.longitude);
    throw const LocationProblem(
      'Couldn\'t find where you are. Try again outside, or pick a shop from '
      'the list.',
    );
  }
}
