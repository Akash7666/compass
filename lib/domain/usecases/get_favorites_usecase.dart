import '../../data/datasources/local/cache_datasource.dart';
import '../entities/destination.dart';

class GetFavoritesUseCase {
  final CacheDataSource _cache;
  const GetFavoritesUseCase(this._cache);

  List<Destination> favorites() => _cache.getFavorites();
  List<Destination> recents() => _cache.getRecents();
  Future<void> clearRecents() => _cache.clearRecents();
}
