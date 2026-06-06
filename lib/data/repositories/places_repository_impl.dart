import '../../domain/entities/destination.dart';
import '../../domain/entities/place_suggestion.dart';
import '../../domain/repositories/places_repository.dart';
import '../datasources/remote/places_datasource.dart';

class PlacesRepositoryImpl implements PlacesRepository {
  final PlacesDataSource _remote;
  PlacesRepositoryImpl(this._remote);

  @override
  Future<List<PlaceSuggestion>> autocomplete(String query,
      {double? lat, double? lon}) {
    if (query.trim().length < 2) return Future.value(const []);
    return _remote.autocomplete(query.trim(), lat: lat, lon: lon);
  }

  @override
  Future<Destination> details(PlaceSuggestion suggestion) =>
      _remote.details(suggestion);

  @override
  Future<Destination> geocode(String query) => _remote.geocode(query);
}
