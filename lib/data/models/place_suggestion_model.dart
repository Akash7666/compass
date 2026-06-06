import '../../domain/entities/place_suggestion.dart';

/// Maps a Google Places Autocomplete `prediction` object to the domain entity.
class PlaceSuggestionModel {
  static PlaceSuggestion fromAutocompleteJson(Map<String, dynamic> j) {
    final structured = j['structured_formatting'] as Map<String, dynamic>?;
    return PlaceSuggestion(
      placeId: j['place_id'] as String? ?? '',
      primaryText: structured?['main_text'] as String? ??
          j['description'] as String? ??
          '',
      secondaryText: structured?['secondary_text'] as String? ?? '',
      fullText: j['description'] as String? ?? '',
    );
  }
}
