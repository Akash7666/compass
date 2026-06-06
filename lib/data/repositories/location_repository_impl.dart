import '../../domain/entities/location.dart';
import '../../domain/repositories/location_repository.dart';
import '../../services/location_service.dart';
import '../datasources/local/cache_datasource.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationService _service;
  final CacheDataSource _cache;
  LocationRepositoryImpl(this._service, this._cache);

  @override
  Future<GeoLocation> getCurrent() async {
    final loc = await _service.getCurrent();
    await _cache.saveLastLocation(loc);
    return loc;
  }

  @override
  Stream<GeoLocation> positionStream() =>
      _service.positionStream().map((loc) {
        // fire-and-forget cache update for offline fallback
        _cache.saveLastLocation(loc);
        return loc;
      });

  @override
  Future<GeoLocation?> lastKnown() async {
    final live = await _service.lastKnown();
    return live ?? _cache.getLastLocation();
  }

  @override
  void dispose() => _service.dispose();
}
