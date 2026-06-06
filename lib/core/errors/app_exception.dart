/// Typed exceptions thrown by the data layer. Always caught at the repository
/// boundary and converted into [Failure]s so the UI never sees a raw throw.
sealed class AppException implements Exception {
  final String message;
  const AppException(this.message);
  @override
  String toString() => '$runtimeType: $message';
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection.']);
}

class ApiException extends AppException {
  final int? statusCode;
  const ApiException(super.message, {this.statusCode});
}

class LocationServiceDisabledException extends AppException {
  const LocationServiceDisabledException(
      [super.message = 'Location services are disabled.']);
}

class PermissionDeniedException extends AppException {
  final bool permanentlyDenied;
  const PermissionDeniedException(
      {this.permanentlyDenied = false,
      String message = 'Location permission denied.'})
      : super(message);
}

class SensorUnavailableException extends AppException {
  const SensorUnavailableException(
      [super.message = 'Compass sensor not available on this device.']);
}

class CacheException extends AppException {
  const CacheException([super.message = 'Local cache error.']);
}

class InvalidSearchException extends AppException {
  const InvalidSearchException([super.message = 'No results found.']);
}
