import '../entities/destination.dart';
import '../entities/place_suggestion.dart';

abstract interface class PlacesRepository {
  /// Autocomplete suggestions for [query]. [lat]/[lon] bias results toward the
  /// user when available.
  Future<List<PlaceSuggestion>> autocomplete(String query,
      {double? lat, double? lon});

  /// Resolves a suggestion's place_id into full coordinates.
  Future<Destination> details(PlaceSuggestion suggestion);

  /// Free-text geocoding fallback (used when Places is unavailable or for
  /// direct lat/lng entry).
  Future<Destination> geocode(String query);
}
