import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// Outcome of checking permissions and acquiring current GPS coordinates.
enum LocationStatus {
  success,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  error,
}

class LocationResult {
  final LocationStatus status;
  final double? latitude;
  final double? longitude;
  final String? message;

  const LocationResult({
    required this.status,
    this.latitude,
    this.longitude,
    this.message,
  });

  bool get isSuccess =>
      status == LocationStatus.success && latitude != null && longitude != null;
}

/// Handles foreground GPS permission checks and coordinate retrieval via Geolocator.
class LocationService {
  /// Obtains the device's current foreground latitude and longitude.
  ///
  /// Requests permission if [requestPermissionIfDenied] is true. Never crashes
  /// when GPS is disabled or permissions are denied.
  Future<LocationResult> getCurrentLocation({
    bool requestPermissionIfDenied = true,
  }) async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationResult(
          status: LocationStatus.serviceDisabled,
          message:
              'Location services are turned off. Enable GPS or search for a city manually.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied &&
          requestPermissionIfDenied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        return const LocationResult(
          status: LocationStatus.permissionDenied,
          message:
              'Allow location access to see weather conditions around you.',
        );
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(
          status: LocationStatus.permissionDeniedForever,
          message:
              'Location permission is permanently denied. Open app settings to allow access, or search for a city instead.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );

      return LocationResult(
        status: LocationStatus.success,
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } on TimeoutException {
      return const LocationResult(
        status: LocationStatus.error,
        message:
            'Unable to get your current GPS position in time. Try again or search for a city.',
      );
    } catch (_) {
      return const LocationResult(
        status: LocationStatus.error,
        message:
            'Unable to access your current location. You can search for a city instead.',
      );
    }
  }

  /// Returns a concise human-readable label for the current location state.
  Future<String> getPermissionLabel() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return 'GPS Off';

      final permission = await Geolocator.checkPermission();
      switch (permission) {
        case LocationPermission.always:
        case LocationPermission.whileInUse:
          return 'Allowed';
        case LocationPermission.denied:
          return 'Not Allowed';
        case LocationPermission.deniedForever:
          return 'Blocked in Settings';
        case LocationPermission.unableToDetermine:
          return 'Unknown';
      }
    } catch (_) {
      return 'Unavailable';
    }
  }

  Future<bool> openAppSettings() async {
    try {
      return await Geolocator.openAppSettings();
    } catch (_) {
      return false;
    }
  }

  Future<bool> openLocationSettings() async {
    try {
      return await Geolocator.openLocationSettings();
    } catch (_) {
      return false;
    }
  }
}
