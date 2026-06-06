import '../../core/utils/bearing_calculator.dart';
import '../entities/location.dart';
import '../entities/destination.dart';

/// Pure use case: compute bearing + distance between a location and a target.
class GetBearingUseCase {
  const GetBearingUseCase();

  BearingResult call(GeoLocation from, Destination to) {
    final bearing = BearingCalculator.bearing(
        from.latitude, from.longitude, to.latitude, to.longitude);
    final distance = BearingCalculator.distanceMeters(
        from.latitude, from.longitude, to.latitude, to.longitude);
    return BearingResult(trueBearing: bearing, distanceMeters: distance);
  }
}

class BearingResult {
  final double trueBearing;
  final double distanceMeters;
  const BearingResult({required this.trueBearing, required this.distanceMeters});
}
