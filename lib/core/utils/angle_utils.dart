import 'dart:math' as math;

/// Pure, side-effect free angular helpers used throughout the compass engine.
class AngleUtils {
  AngleUtils._();

  static double toRadians(double deg) => deg * math.pi / 180.0;
  static double toDegrees(double rad) => rad * 180.0 / math.pi;

  /// Normalises any angle into the [0, 360) range. Correctly handles large
  /// negative values (e.g. -730 -> 350).
  static double normalize360(double deg) {
    final r = deg % 360.0;
    return r < 0 ? r + 360.0 : r;
  }

  /// Normalises an angle into the (-180, 180] range — used for "shortest
  /// rotation" maths and for the signed delta between two headings.
  static double normalize180(double deg) {
    var d = normalize360(deg);
    if (d > 180.0) d -= 360.0;
    return d;
  }

  /// Smallest signed difference required to rotate from [from] to [to].
  /// Result is in (-180, 180]. Positive = clockwise.
  static double shortestDelta(double from, double to) {
    return normalize180(to - from);
  }

  /// Interpolates from [current] toward [target] along the shortest arc by
  /// [t] (0..1). Wrap-around safe — going 359° -> 1° moves +2°, not -358°.
  static double lerpAngle(double current, double target, double t) {
    final delta = shortestDelta(current, target);
    return normalize360(current + delta * t);
  }

  /// Circular mean of a list of angles (degrees). Robust across the 0/360 seam.
  static double circularMean(Iterable<double> degs) {
    double sumSin = 0, sumCos = 0;
    int n = 0;
    for (final d in degs) {
      final r = toRadians(d);
      sumSin += math.sin(r);
      sumCos += math.cos(r);
      n++;
    }
    if (n == 0) return 0;
    return normalize360(toDegrees(math.atan2(sumSin / n, sumCos / n)));
  }

  /// Maps a bearing in degrees to an 8-point cardinal label.
  static String cardinal(double deg) {
    const labels = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final i = ((normalize360(deg) + 22.5) % 360) ~/ 45;
    return labels[i];
  }

  /// Maps a bearing to a 16-point compass label for finer info display.
  static String cardinal16(double deg) {
    const labels = [
      'N', 'NNE', 'NE', 'ENE', 'E', 'ESE', 'SE', 'SSE',
      'S', 'SSW', 'SW', 'WSW', 'W', 'WNW', 'NW', 'NNW',
    ];
    final i = ((normalize360(deg) + 11.25) % 360) ~/ 22.5;
    return labels[i];
  }
}
