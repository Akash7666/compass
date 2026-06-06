import 'destination.dart';
import 'location.dart';

/// Immutable snapshot of the full compass engine, consumed by the UI.
class CompassData {
  /// Smoothed device heading relative to TRUE north, [0,360).
  final double heading;

  /// Raw (unsmoothed) sensor heading — useful for debugging / accuracy display.
  final double rawHeading;

  /// Magnetic declination applied at the current location (deg, east+).
  final double declination;

  /// Sensor accuracy in degrees if reported by the platform (lower is better).
  final double? sensorAccuracy;

  /// Whether a usable compass sensor exists.
  final bool sensorAvailable;

  /// True bearing from the user to the active destination, [0,360).
  /// null when no destination is selected.
  final double? targetBearing;

  /// On-screen relative direction to the destination = target − heading.
  final double? relativeDirection;

  /// Distance to destination in metres.
  final double? distanceMeters;

  final GeoLocation? currentLocation;
  final Destination? destination;

  /// True when the user is physically facing the destination (within threshold).
  final bool onTarget;

  const CompassData({
    this.heading = 0,
    this.rawHeading = 0,
    this.declination = 0,
    this.sensorAccuracy,
    this.sensorAvailable = true,
    this.targetBearing,
    this.relativeDirection,
    this.distanceMeters,
    this.currentLocation,
    this.destination,
    this.onTarget = false,
  });

  CompassData copyWith({
    double? heading,
    double? rawHeading,
    double? declination,
    double? sensorAccuracy,
    bool? sensorAvailable,
    double? targetBearing,
    double? relativeDirection,
    double? distanceMeters,
    GeoLocation? currentLocation,
    Destination? destination,
    bool? onTarget,
    bool clearDestination = false,
  }) {
    return CompassData(
      heading: heading ?? this.heading,
      rawHeading: rawHeading ?? this.rawHeading,
      declination: declination ?? this.declination,
      sensorAccuracy: sensorAccuracy ?? this.sensorAccuracy,
      sensorAvailable: sensorAvailable ?? this.sensorAvailable,
      targetBearing: clearDestination ? null : (targetBearing ?? this.targetBearing),
      relativeDirection:
          clearDestination ? null : (relativeDirection ?? this.relativeDirection),
      distanceMeters: clearDestination ? null : (distanceMeters ?? this.distanceMeters),
      currentLocation: currentLocation ?? this.currentLocation,
      destination: clearDestination ? null : (destination ?? this.destination),
      onTarget: onTarget ?? this.onTarget,
    );
  }

  bool get hasDestination => destination != null;
}
