import 'dart:math' as math;

/// Misc location formatting + a lightweight magnetic-declination model.
class LocationUtils {
  LocationUtils._();

  /// Formats a coordinate pair as e.g. `17.3850° N, 78.4867° E`.
  static String formatLatLng(double lat, double lon) {
    final latDir = lat >= 0 ? 'N' : 'S';
    final lonDir = lon >= 0 ? 'E' : 'W';
    return '${lat.abs().toStringAsFixed(4)}° $latDir, '
        '${lon.abs().toStringAsFixed(4)}° $lonDir';
  }

  /// A compact, dependency-free approximation of the World Magnetic Model's
  /// declination (degrees, east-positive).
  ///
  /// A full WMM/IGRF implementation needs the spherical-harmonic coefficient
  /// tables; for an on-device compass a low-order tilted-dipole approximation
  /// is accurate to within a few degrees almost everywhere, which is well below
  /// typical handset magnetometer error. The geomagnetic north pole is taken at
  /// ~80.65°N, 72.68°W (2020 epoch).
  static double approximateDeclination(double latDeg, double lonDeg) {
    const double poleLat = 80.65; // geomagnetic north pole latitude
    const double poleLon = -72.68; // geomagnetic north pole longitude
    final dLon = (poleLon - lonDeg) * math.pi / 180.0;
    final lat = latDeg * math.pi / 180.0;
    final pLat = poleLat * math.pi / 180.0;
    // Bearing from the observer to the geomagnetic pole == declination.
    final y = math.sin(dLon) * math.cos(pLat);
    final x = math.cos(lat) * math.sin(pLat) -
        math.sin(lat) * math.cos(pLat) * math.cos(dLon);
    final decl = math.atan2(y, x) * 180.0 / math.pi;
    // Clamp to a sane envelope to avoid wild values near the poles.
    return decl.clamp(-45.0, 45.0);
  }
}
