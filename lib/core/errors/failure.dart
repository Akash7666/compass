import 'app_exception.dart';

/// UI-facing, non-throwing representation of an error.
class Failure {
  final String message;
  final FailureType type;
  const Failure(this.message, this.type);

  factory Failure.fromException(Object e) {
    if (e is NetworkException) return Failure(e.message, FailureType.network);
    if (e is ApiException) return Failure(e.message, FailureType.api);
    if (e is LocationServiceDisabledException) {
      return Failure(e.message, FailureType.gpsDisabled);
    }
    if (e is PermissionDeniedException) {
      return Failure(
        e.message,
        e.permanentlyDenied
            ? FailureType.permissionPermanent
            : FailureType.permissionDenied,
      );
    }
    if (e is SensorUnavailableException) {
      return Failure(e.message, FailureType.sensor);
    }
    if (e is InvalidSearchException) {
      return Failure(e.message, FailureType.invalidSearch);
    }
    if (e is CacheException) return Failure(e.message, FailureType.cache);
    return Failure('Something went wrong. Please try again.',
        FailureType.unknown);
  }
}

enum FailureType {
  network,
  api,
  gpsDisabled,
  permissionDenied,
  permissionPermanent,
  sensor,
  invalidSearch,
  cache,
  unknown,
}
