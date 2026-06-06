import '../entities/location.dart';

abstract interface class LocationRepository {
  /// One-shot current position. Throws typed [AppException]s on failure.
  Future<GeoLocation> getCurrent();

  /// Continuous high-accuracy position stream.
  Stream<GeoLocation> positionStream();

  /// Last known cached location (may be null), used as an offline fallback.
  Future<GeoLocation?> lastKnown();

  void dispose();
}
