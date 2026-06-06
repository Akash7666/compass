/// A single autocomplete suggestion returned by the Places API.
class PlaceSuggestion {
  final String placeId;
  final String primaryText; // e.g. "Eiffel Tower"
  final String secondaryText; // e.g. "Paris, France"
  final String fullText;

  const PlaceSuggestion({
    required this.placeId,
    required this.primaryText,
    required this.secondaryText,
    required this.fullText,
  });
}
