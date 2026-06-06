import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../domain/entities/destination.dart';
import '../../../domain/entities/location.dart';

/// All local persistence (favorites, recent searches, last location, onboarding
/// flag) lives here. Backed by shared_preferences so the app is fully usable
/// offline.
class CacheDataSource {
  final SharedPreferences _prefs;
  CacheDataSource(this._prefs);

  static Future<CacheDataSource> create() async =>
      CacheDataSource(await SharedPreferences.getInstance());

  // --- Onboarding ----------------------------------------------------------
  bool get onboardingDone => _prefs.getBool(AppConstants.kOnboardingDone) ?? false;
  Future<void> setOnboardingDone() =>
      _prefs.setBool(AppConstants.kOnboardingDone, true);

  // --- Favorites -----------------------------------------------------------
  List<Destination> getFavorites() => _readList(AppConstants.kFavorites);

  Future<void> saveFavorites(List<Destination> items) =>
      _writeList(AppConstants.kFavorites, items);

  Future<void> toggleFavorite(Destination d) async {
    final list = getFavorites();
    final idx = list.indexWhere((e) => e.id == d.id);
    if (idx >= 0) {
      list.removeAt(idx);
    } else {
      list.insert(0, d.copyWith(isFavorite: true));
    }
    await saveFavorites(list);
  }

  bool isFavorite(String id) => getFavorites().any((e) => e.id == id);

  // --- Recents -------------------------------------------------------------
  List<Destination> getRecents() => _readList(AppConstants.kRecents);

  Future<void> addRecent(Destination d) async {
    final list = getRecents()..removeWhere((e) => e.id == d.id);
    list.insert(0, d);
    if (list.length > AppConstants.maxRecentSearches) {
      list.removeRange(AppConstants.maxRecentSearches, list.length);
    }
    await _writeList(AppConstants.kRecents, list);
  }

  Future<void> clearRecents() => _prefs.remove(AppConstants.kRecents);

  // --- Last location -------------------------------------------------------
  Future<void> saveLastLocation(GeoLocation loc) => _prefs.setString(
        AppConstants.kLastLocation,
        jsonEncode({'lat': loc.latitude, 'lng': loc.longitude}),
      );

  GeoLocation? getLastLocation() {
    final raw = _prefs.getString(AppConstants.kLastLocation);
    if (raw == null) return null;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return GeoLocation(
        latitude: (j['lat'] as num).toDouble(),
        longitude: (j['lng'] as num).toDouble(),
        timestamp: DateTime.now(),
      );
    } catch (_) {
      return null;
    }
  }

  // --- helpers -------------------------------------------------------------
  List<Destination> _readList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Destination.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw const CacheException();
    }
  }

  Future<void> _writeList(String key, List<Destination> items) =>
      _prefs.setString(key, jsonEncode(items.map((e) => e.toJson()).toList()));
}
