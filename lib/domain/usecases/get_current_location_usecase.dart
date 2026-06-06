import '../entities/location.dart';
import '../repositories/location_repository.dart';

class GetCurrentLocationUseCase {
  final LocationRepository _repo;
  const GetCurrentLocationUseCase(this._repo);

  Future<GeoLocation> call() => _repo.getCurrent();
  Stream<GeoLocation> stream() => _repo.positionStream();
}
