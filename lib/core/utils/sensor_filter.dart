import 'dart:math' as math;
import 'angle_utils.dart';

/// Angle-aware low-pass (exponential moving average) filter.
///
/// Standard EMA breaks across the 0/360 seam, so we always step along the
/// SHORTEST arc toward the new sample. [alpha] in (0,1]: higher = snappier,
/// lower = smoother / more lag.
class AngularLowPassFilter {
  final double alpha;
  double? _value;

  AngularLowPassFilter(this.alpha)
      : assert(alpha > 0 && alpha <= 1, 'alpha must be in (0,1]');

  double get value => _value ?? 0;
  bool get hasValue => _value != null;

  double filter(double sampleDeg) {
    if (_value == null) {
      _value = AngleUtils.normalize360(sampleDeg);
      return _value!;
    }
    final delta = AngleUtils.shortestDelta(_value!, sampleDeg);
    _value = AngleUtils.normalize360(_value! + alpha * delta);
    return _value!;
  }

  void reset() => _value = null;
}

/// Adaptive variant: when the device is rotating fast we open the filter up so
/// the needle keeps pace, and when it settles we close it down to kill jitter.
/// This mimics the feel of a physical, slightly damped compass.
class AdaptiveAngularFilter {
  final double minAlpha;
  final double maxAlpha;
  final double fastDeltaDeg; // delta at which we fully open up
  double? _value;

  AdaptiveAngularFilter({
    this.minAlpha = 0.06,
    this.maxAlpha = 0.5,
    this.fastDeltaDeg = 25.0,
  });

  double get value => _value ?? 0;
  bool get hasValue => _value != null;

  double filter(double sampleDeg) {
    if (_value == null) {
      _value = AngleUtils.normalize360(sampleDeg);
      return _value!;
    }
    final delta = AngleUtils.shortestDelta(_value!, sampleDeg);
    final mag = delta.abs();
    final t = (mag / fastDeltaDeg).clamp(0.0, 1.0);
    final alpha = minAlpha + (maxAlpha - minAlpha) * t;
    _value = AngleUtils.normalize360(_value! + alpha * delta);
    return _value!;
  }

  void reset() => _value = null;
}

/// Generic scalar low-pass for non-angular signals (accelerometer axes used for
/// tilt / motion detection).
class ScalarLowPassFilter {
  final double alpha;
  double? _value;
  ScalarLowPassFilter(this.alpha);

  double filter(double sample) {
    _value = (_value == null) ? sample : _value! + alpha * (sample - _value!);
    return _value!;
  }

  double get value => _value ?? 0;
  void reset() => _value = null;
}

/// Computes a rolling magnitude of gyroscope rotation to detect "is the user
/// actively turning the phone" — used to gate haptics and to drive adaptive
/// smoothing.
class MotionDetector {
  final ScalarLowPassFilter _x = ScalarLowPassFilter(0.3);
  final ScalarLowPassFilter _y = ScalarLowPassFilter(0.3);
  final ScalarLowPassFilter _z = ScalarLowPassFilter(0.3);

  /// Returns smoothed angular speed magnitude in rad/s.
  double update(double gx, double gy, double gz) {
    final x = _x.filter(gx);
    final y = _y.filter(gy);
    final z = _z.filter(gz);
    return math.sqrt(x * x + y * y + z * z);
  }
}
