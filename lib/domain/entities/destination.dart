/// A saved / searched target the compass points toward.
class Destination {
  final String id; // google place_id or synthesized id
  final String name;
  final String? address;
  final double latitude;
  final double longitude;
  final bool isFavorite;
  final DateTime savedAt;

  const Destination({
    required this.id,
    required this.name,
    this.address,
    required this.latitude,
    required this.longitude,
    this.isFavorite = false,
    required this.savedAt,
  });

  Destination copyWith({
    String? id,
    String? name,
    String? address,
    double? latitude,
    double? longitude,
    bool? isFavorite,
    DateTime? savedAt,
  }) {
    return Destination(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isFavorite: isFavorite ?? this.isFavorite,
      savedAt: savedAt ?? this.savedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'address': address,
        'lat': latitude,
        'lng': longitude,
        'fav': isFavorite,
        'savedAt': savedAt.millisecondsSinceEpoch,
      };

  factory Destination.fromJson(Map<String, dynamic> j) => Destination(
        id: j['id'] as String,
        name: j['name'] as String,
        address: j['address'] as String?,
        latitude: (j['lat'] as num).toDouble(),
        longitude: (j['lng'] as num).toDouble(),
        isFavorite: j['fav'] as bool? ?? false,
        savedAt: DateTime.fromMillisecondsSinceEpoch(
            (j['savedAt'] as num?)?.toInt() ?? 0),
      );

  @override
  bool operator ==(Object other) => other is Destination && other.id == id;
  @override
  int get hashCode => id.hashCode;
}
