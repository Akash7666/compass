import '../../data/datasources/local/cache_datasource.dart';
import '../entities/destination.dart';

/// Persists a selected destination to recents and toggles favorite state.
class SaveDestinationUseCase {
  final CacheDataSource _cache;
  const SaveDestinationUseCase(this._cache);

  Future<void> addRecent(Destination d) => _cache.addRecent(d);
  Future<void> toggleFavorite(Destination d) => _cache.toggleFavorite(d);
  bool isFavorite(String id) => _cache.isFavorite(id);
}
