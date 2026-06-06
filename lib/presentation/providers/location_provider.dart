import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/local/cache_datasource.dart';
import '../../data/repositories/location_repository_impl.dart';
import '../../domain/entities/location.dart';
import '../../domain/repositories/location_repository.dart';
import '../../services/location_service.dart';

/// Overridden in main() with the resolved instance.
final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPrefsProvider must be overridden'),
);

final cacheDataSourceProvider = Provider<CacheDataSource>(
  (ref) => CacheDataSource(ref.watch(sharedPrefsProvider)),
);

final locationServiceProvider = Provider<LocationService>((ref) {
  final s = LocationService();
  ref.onDispose(s.dispose);
  return s;
});

final locationRepositoryProvider = Provider<LocationRepository>((ref) {
  final repo = LocationRepositoryImpl(
    ref.watch(locationServiceProvider),
    ref.watch(cacheDataSourceProvider),
  );
  ref.onDispose(repo.dispose);
  return repo;
});

/// Live position stream. Auto-disposed when nobody is listening to save battery.
final currentLocationProvider = StreamProvider.autoDispose<GeoLocation>((ref) {
  ref.keepAlive(); // keep the GPS warm briefly between screen switches
  final repo = ref.watch(locationRepositoryProvider);
  return repo.positionStream();
});
