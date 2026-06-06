/// Provides a smoothed, true-north-corrected heading stream.
abstract interface class CompassRepository {
  /// Emits the fused/smoothed magnetic heading in degrees [0,360).
  /// Apply declination separately to obtain a true-north heading.
  Stream<double> headingStream();

  /// Latest reported sensor accuracy in degrees, or null if unknown.
  double? get accuracy;

  /// Whether the device exposes a compass sensor.
  Future<bool> isAvailable();

  void dispose();
}
