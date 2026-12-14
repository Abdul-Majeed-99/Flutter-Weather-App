import 'dart:async';

import 'package:geolocator/geolocator.dart';

class LocationAccessException implements Exception {
  final String message;

  const LocationAccessException(this.message);

  @override
  String toString() => message;
}

class LocationService {
  Future<Position> getCurrentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationAccessException(
        'Turn on location services and try again.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw const LocationAccessException(
        'Allow location permission to use your current location.',
      );
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationAccessException(
        'Enable location permission for this app in device settings.',
      );
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } on TimeoutException {
      throw const LocationAccessException(
        'Could not get your location in time. Try again.',
      );
    } on LocationServiceDisabledException {
      throw const LocationAccessException(
        'Turn on location services and try again.',
      );
    } on PermissionDeniedException {
      throw const LocationAccessException(
        'Allow location permission to use your current location.',
      );
    }
  }
}
