import 'package:geolocator/geolocator.dart';
import '../../domain/entities/location.dart';

/// Adapts a geolocator [Position] into the domain [GeoLocation].
class LocationModel {
  static GeoLocation fromPosition(Position p) => GeoLocation(
        latitude: p.latitude,
        longitude: p.longitude,
        accuracy: p.accuracy,
        altitude: p.altitude,
        speed: p.speed,
        timestamp: p.timestamp,
      );
}
