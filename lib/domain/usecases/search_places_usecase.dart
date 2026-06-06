import '../entities/destination.dart';
import '../entities/place_suggestion.dart';
import '../repositories/places_repository.dart';

class SearchPlacesUseCase {
  final PlacesRepository _repo;
  const SearchPlacesUseCase(this._repo);

  Future<List<PlaceSuggestion>> suggest(String query,
          {double? lat, double? lon}) =>
      _repo.autocomplete(query, lat: lat, lon: lon);

  Future<Destination> resolve(PlaceSuggestion s) => _repo.details(s);

  Future<Destination> geocode(String text) => _repo.geocode(text);
}
