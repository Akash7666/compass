import '../../domain/repositories/compass_repository.dart';
import '../../services/sensor_service.dart';

class CompassRepositoryImpl implements CompassRepository {
  final SensorService _sensors;
  CompassRepositoryImpl(this._sensors);

  @override
  double? get accuracy => _sensors.accuracy;

  @override
  Future<bool> isAvailable() => _sensors.isAvailable();

  @override
  Stream<double> headingStream() {
    _sensors.start();
    return _sensors.stream.map((s) => s.smoothedHeading);
  }

  /// Exposes the richer sample stream for view-models that need raw + accuracy.
  Stream<HeadingSample> samples() {
    _sensors.start();
    return _sensors.stream;
  }

  void pause() => _sensors.pause();
  void resume() => _sensors.resume();

  @override
  void dispose() => _sensors.dispose();
}
