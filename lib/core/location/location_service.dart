import 'package:geolocator/geolocator.dart';

enum LocationFailure { serviceOff, denied, deniedForever, timeout, error }

class LocationResult {
  const LocationResult.ok(Position this.position) : failure = null;
  const LocationResult.failed(LocationFailure this.failure) : position = null;

  final Position? position;
  final LocationFailure? failure;

  bool get ok => position != null;
}

/// "While using the app" location only. The app never asks for background location.
class LocationService {
  const LocationService();

  Future<LocationPermission> permission() async {
    try {
      return await Geolocator.checkPermission();
    } catch (_) {
      return LocationPermission.unableToDetermine;
    }
  }

  /// Whether the system prompt would still be shown (not yet asked / asked once).
  Future<bool> canAsk() async => await permission() == LocationPermission.denied;

  Future<bool> hasPermission() async {
    final p = await permission();
    return p == LocationPermission.whileInUse || p == LocationPermission.always;
  }

  /// Asks if needed, then reads one position.
  ///
  /// [maxAge]: a last-known fix younger than this is accepted when a fresh one
  /// does not arrive within [timeout].
  Future<LocationResult> current({
    Duration timeout = const Duration(seconds: 8),
    Duration? maxAge,
    bool request = true,
  }) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult.failed(LocationFailure.serviceOff);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && request) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        return const LocationResult.failed(LocationFailure.deniedForever);
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.unableToDetermine) {
        return const LocationResult.failed(LocationFailure.denied);
      }

      try {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: LocationSettings(accuracy: LocationAccuracy.high, timeLimit: timeout),
        );
        return LocationResult.ok(position);
      } catch (_) {
        if (maxAge != null) {
          final last = await Geolocator.getLastKnownPosition();
          if (last != null && DateTime.now().difference(last.timestamp) <= maxAge) {
            return LocationResult.ok(last);
          }
        }
        return const LocationResult.failed(LocationFailure.timeout);
      }
    } catch (_) {
      return const LocationResult.failed(LocationFailure.error);
    }
  }

  /// Straight-line distance in metres.
  double distanceBetween(double lat1, double lng1, double lat2, double lng2) =>
      Geolocator.distanceBetween(lat1, lng1, lat2, lng2);

  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
}
