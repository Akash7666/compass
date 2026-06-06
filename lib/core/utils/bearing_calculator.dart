import 'dart:math' as math;
import 'angle_utils.dart';

/// Spherical-Earth geographic calculations.
///
/// All inputs are in decimal degrees. The maths uses the standard great-circle
/// formulae which are inherently correct across the International Date Line
/// (Δλ is normalised) and near the poles (atan2 is well-defined there).
class BearingCalculator {
  BearingCalculator._();

  /// Mean Earth radius in metres (WGS-84 authalic radius).
  static const double earthRadiusMeters = 6371008.8;

  /// Initial great-circle bearing (forward azimuth) from point 1 to point 2,
  /// measured clockwise from TRUE north, normalised to [0, 360).
  ///
  ///   θ = atan2( sin Δλ · cos φ2,
  ///              cos φ1 · sin φ2 − sin φ1 · cos φ2 · cos Δλ )
  static double bearing(
      double lat1, double lon1, double lat2, double lon2) {
    final phi1 = AngleUtils.toRadians(lat1);
    final phi2 = AngleUtils.toRadians(lat2);
    // Normalise the longitude difference into (-180,180] => date-line safe.
    final dLon = AngleUtils.toRadians(AngleUtils.normalize180(lon2 - lon1));

    final y = math.sin(dLon) * math.cos(phi2);
    final x = math.cos(phi1) * math.sin(phi2) -
        math.sin(phi1) * math.cos(phi2) * math.cos(dLon);

    return AngleUtils.normalize360(AngleUtils.toDegrees(math.atan2(y, x)));
  }

  /// Great-circle (Haversine) distance in metres.
  static double distanceMeters(
      double lat1, double lon1, double lat2, double lon2) {
    final phi1 = AngleUtils.toRadians(lat1);
    final phi2 = AngleUtils.toRadians(lat2);
    final dPhi = AngleUtils.toRadians(lat2 - lat1);
    final dLambda =
        AngleUtils.toRadians(AngleUtils.normalize180(lon2 - lon1));

    final a = math.sin(dPhi / 2) * math.sin(dPhi / 2) +
        math.cos(phi1) *
            math.cos(phi2) *
            math.sin(dLambda / 2) *
            math.sin(dLambda / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusMeters * c;
  }

  /// Human-friendly distance string (m / km, with thousands separators).
  static String formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()} m';
    }
    final km = meters / 1000.0;
    final rounded = km >= 100 ? km.round() : double.parse(km.toStringAsFixed(1));
    final s = rounded.toString();
    // Add thousands separators to the integer part.
    final parts = s.split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (m) => '${m[1]},',
    );
    final frac = parts.length > 1 ? '.${parts[1]}' : '';
    return '$intPart$frac km';
  }

  /// Converts a TRUE-north bearing to a MAGNETIC-north bearing by subtracting
  /// the magnetic declination (east-positive). The device magnetometer reports
  /// magnetic heading, so to align a geographic (true) bearing with it we must
  /// express both in the same reference. We keep everything in TRUE north and
  /// instead correct the *heading* (see [correctHeadingToTrue]); this helper is
  /// provided for completeness / alternative pipelines.
  static double trueToMagnetic(double trueBearing, double declination) =>
      AngleUtils.normalize360(trueBearing - declination);

  /// Converts a MAGNETIC heading (from the sensor) to a TRUE-north heading by
  /// adding the magnetic declination (east-positive).
  static double correctHeadingToTrue(double magneticHeading, double declination) =>
      AngleUtils.normalize360(magneticHeading + declination);

  /// The relative on-screen direction to a destination:
  ///   relative = targetBearing − currentHeading
  /// Both arguments must share the same north reference (both TRUE or both
  /// MAGNETIC). Returned in [0, 360).
  static double relativeDirection(double targetBearing, double currentHeading) =>
      AngleUtils.normalize360(targetBearing - currentHeading);
}
