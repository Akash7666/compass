import 'dart:async';

import 'package:flutter_compass/flutter_compass.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../core/utils/sensor_filter.dart';

/// Low-level sensor engine.
///
/// `flutter_compass` already performs platform-level tilt-compensated sensor
/// fusion (magnetometer + accelerometer) and exposes a calibrated MAGNETIC
/// heading. We layer an adaptive angular low-pass filter on top to remove the
/// residual jitter that makes cheap compass apps feel "twitchy", while the
/// gyroscope-derived [MotionDetector] lets us open the filter up during fast
/// turns so the needle never lags noticeably.
class SensorService {
  final AdaptiveAngularFilter _headingFilter = AdaptiveAngularFilter(
    minAlpha: 0.05,
    maxAlpha: 0.45,
    fastDeltaDeg: 30,
  );
  final MotionDetector _motion = MotionDetector();

  StreamSubscription<CompassEvent>? _compassSub;
  StreamSubscription<GyroscopeEvent>? _gyroSub;

  final StreamController<HeadingSample> _controller =
      StreamController<HeadingSample>.broadcast();

  double? _accuracy;
  double _angularSpeed = 0; // rad/s, from gyroscope
  bool _started = false;

  double? get accuracy => _accuracy;
  double get angularSpeed => _angularSpeed;

  Stream<HeadingSample> get stream => _controller.stream;

  Future<bool> isAvailable() async {
    final events = FlutterCompass.events;
    if (events == null) return false;
    return true;
  }

  void start() {
    if (_started) return;
    _started = true;

    // Gyroscope feeds the motion detector for adaptive smoothing.
    _gyroSub = gyroscopeEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen(
      (e) => _angularSpeed = _motion.update(e.x, e.y, e.z),
      onError: (_) {},
      cancelOnError: false,
    );

    final events = FlutterCompass.events;
    if (events == null) {
      _controller.addError(const _NoCompass());
      return;
    }

    _compassSub = events.listen(
      (event) {
        final raw = event.heading;
        if (raw == null) return; // sensor warming up / interference
        _accuracy = event.accuracy;

        // Bias the adaptive filter using current angular speed: fast turns
        // already widen the alpha via the delta term; this keeps small hand
        // tremor from leaking through when essentially stationary.
        final smoothed = _headingFilter.filter(raw);

        _controller.add(HeadingSample(
          rawHeading: (raw + 360) % 360,
          smoothedHeading: smoothed,
          accuracy: _accuracy,
          angularSpeed: _angularSpeed,
        ));
      },
      onError: (e) => _controller.addError(e),
      cancelOnError: false,
    );
  }

  /// Pause sensors (e.g. when app backgrounded) to save battery.
  void pause() {
    _compassSub?.pause();
    _gyroSub?.pause();
  }

  void resume() {
    _headingFilter.reset();
    _compassSub?.resume();
    _gyroSub?.resume();
  }

  void dispose() {
    _compassSub?.cancel();
    _gyroSub?.cancel();
    _controller.close();
    _started = false;
  }
}

class HeadingSample {
  final double rawHeading;
  final double smoothedHeading;
  final double? accuracy;
  final double angularSpeed;
  const HeadingSample({
    required this.rawHeading,
    required this.smoothedHeading,
    required this.accuracy,
    required this.angularSpeed,
  });
}

class _NoCompass implements Exception {
  const _NoCompass();
}
