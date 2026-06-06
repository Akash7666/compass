import '../../domain/entities/destination.dart';

/// Maps Google Place Details / Geocoding results to a [Destination] entity.
class DestinationModel {
  static Destination fromPlaceDetailsJson(Map<String, dynamic> result) {
    final geo = result['geometry'] as Map<String, dynamic>;
    final loc = geo['location'] as Map<String, dynamic>;
    return Destination(
      id: result['place_id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: result['name'] as String? ??
          result['formatted_address'] as String? ??
          'Destination',
      address: result['formatted_address'] as String?,
      latitude: (loc['lat'] as num).toDouble(),
      longitude: (loc['lng'] as num).toDouble(),
      savedAt: DateTime.now(),
    );
  }

  static Destination fromGeocodeJson(Map<String, dynamic> result) {
    final geo = result['geometry'] as Map<String, dynamic>;
    final loc = geo['location'] as Map<String, dynamic>;
    return Destination(
      id: result['place_id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: result['formatted_address'] as String? ?? 'Destination',
      address: result['formatted_address'] as String?,
      latitude: (loc['lat'] as num).toDouble(),
      longitude: (loc['lng'] as num).toDouble(),
      savedAt: DateTime.now(),
    );
  }
}
