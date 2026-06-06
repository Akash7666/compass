import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../data/models/location_model.dart';
import '../domain/entities/location.dart';

/// Wraps geolocator: permission flow, service checks, one-shot + streaming
/// position. All failures surface as typed [AppException]s.
class LocationService {
  StreamSubscription<Position>? _sub;

  /// Ensures service is on and permission granted, throwing the appropriate
  /// typed exception otherwise.
  Future<void> ensureReady() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationServiceDisabledException();
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const PermissionDeniedException(
        permanentlyDenied: true,
        message: 'Location permission permanently denied. Enable it in Settings.',
      );
    }
    if (permission == LocationPermission.denied) {
      throw const PermissionDeniedException();
    }
  }

  Future<GeoLocation> getCurrent() async {
    await ensureReady();
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
    return LocationModel.fromPosition(pos);
  }

  Future<GeoLocation?> lastKnown() async {
    final pos = await Geolocator.getLastKnownPosition();
    return pos == null ? null : LocationModel.fromPosition(pos);
  }

  /// Continuous updates. `distanceFilter` throttles emissions to meaningful
  /// movement which directly reduces battery + recompute churn.
  Stream<GeoLocation> positionStream() async* {
    await ensureReady();
    yield* Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: AppConstants.locationDistanceFilterMeters,
      ),
    ).map(LocationModel.fromPosition);
  }

  Future<bool> openAppSettings() => Geolocator.openAppSettings();
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  void dispose() => _sub?.cancel();
}
