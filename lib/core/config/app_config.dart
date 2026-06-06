/// Central application configuration.
///
/// IMPORTANT: replace [googleApiKey] with your own key that has the following
/// APIs enabled in Google Cloud Console:
///   • Places API
///   • Geocoding API
///   • Maps SDK for Android
///
/// The same key must also be placed in
/// `android/app/src/main/AndroidManifest.xml` (com.google.android.geo.API_KEY).
class AppConfig {
  AppConfig._();

  /// Read at run-time from `--dart-define=GOOGLE_API_KEY=...` if provided,
  /// otherwise falls back to the compile-time placeholder.
  static const String googleApiKey = String.fromEnvironment(
    'GOOGLE_API_KEY',
    defaultValue: 'YOUR_GOOGLE_API_KEY',
  );

  static bool get hasValidApiKey =>
      googleApiKey.isNotEmpty && googleApiKey != 'YOUR_GOOGLE_API_KEY';

  // --- Google endpoints ------------------------------------------------------
  static const String placesAutocompleteUrl =
      'https://maps.googleapis.com/maps/api/place/autocomplete/json';
  static const String placeDetailsUrl =
      'https://maps.googleapis.com/maps/api/place/details/json';
  static const String geocodeUrl =
      'https://maps.googleapis.com/maps/api/geocode/json';

  // --- Timeouts --------------------------------------------------------------
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);
}
