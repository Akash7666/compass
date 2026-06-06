/// App-wide tunable constants.
class AppConstants {
  AppConstants._();

  // Persistence keys
  static const String kFavorites = 'wdc_favorites';
  static const String kRecents = 'wdc_recent_searches';
  static const String kOnboardingDone = 'wdc_onboarding_done';
  static const String kLastLocation = 'wdc_last_location';

  static const int maxRecentSearches = 12;

  // Sensor smoothing
  static const double headingLowPassAlpha = 0.15; // responsiveness vs jitter
  static const double arrowLowPassAlpha = 0.18;

  // How close (in degrees) the device heading must be to the target bearing
  // before we consider the user "facing" the destination and fire haptics.
  static const double onTargetThresholdDeg = 6.0;

  // Location stream
  static const int locationDistanceFilterMeters = 5;
}
