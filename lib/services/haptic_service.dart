import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

/// Centralised haptics with graceful no-op fallback on devices without a
/// vibrator.
class HapticService {
  bool _hasVibrator = false;
  bool _ready = false;

  Future<void> init() async {
    try {
      _hasVibrator = (await Vibration.hasVibrator()) ?? false;
    } catch (_) {
      _hasVibrator = false;
    }
    _ready = true;
  }

  /// Light tick used when crossing the "on-target" threshold.
  Future<void> lockTick() async {
    if (!_ready) await init();
    HapticFeedback.selectionClick();
    if (_hasVibrator) {
      try {
        await Vibration.vibrate(duration: 18, amplitude: 90);
      } catch (_) {}
    }
  }

  Future<void> success() async {
    if (!_ready) await init();
    HapticFeedback.mediumImpact();
    if (_hasVibrator) {
      try {
        await Vibration.vibrate(pattern: const [0, 30, 60, 30]);
      } catch (_) {}
    }
  }

  void light() => HapticFeedback.lightImpact();
}
