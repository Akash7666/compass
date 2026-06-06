import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/angle_utils.dart';
import '../../core/utils/bearing_calculator.dart';
import '../../core/utils/location_utils.dart';
import '../../data/repositories/compass_repository_impl.dart';
import '../../domain/entities/compass_state.dart';
import '../../domain/entities/destination.dart';
import '../../domain/entities/location.dart';
import '../../services/haptic_service.dart';
import '../../services/sensor_service.dart';
import 'favorites_provider.dart';
import 'location_provider.dart';
import 'search_provider.dart';

final sensorServiceProvider = Provider<SensorService>((ref) {
  final s = SensorService();
  ref.onDispose(s.dispose);
  return s;
});

final compassRepositoryProvider = Provider<CompassRepositoryImpl>((ref) {
  final repo = CompassRepositoryImpl(ref.watch(sensorServiceProvider));
  ref.onDispose(repo.dispose);
  return repo;
});

final hapticServiceProvider = Provider<HapticService>((ref) {
  final h = HapticService();
  h.init();
  return h;
});

/// The heart of the app: combines the smoothed device heading, live GPS, the
/// selected destination, magnetic declination, bearing + distance, and the
/// resulting relative on-screen direction into a single [CompassData] snapshot.
class CompassViewModel extends StateNotifier<CompassData> {
  final CompassRepositoryImpl _compassRepo;
  final HapticService _haptics;
  final Ref _ref;

  StreamSubscription<HeadingSample>? _headingSub;
  ProviderSubscription<AsyncValue<GeoLocation>>? _locSub;

  bool _wasOnTarget = false;

  CompassViewModel(this._compassRepo, this._haptics, this._ref)
      : super(const CompassData()) {
    _init();
  }

  Future<void> _init() async {
    final available = await _compassRepo.isAvailable();
    state = state.copyWith(sensorAvailable: available);
    if (available) {
      _headingSub = _compassRepo.samples().listen(_onHeading, onError: (_) {
        state = state.copyWith(sensorAvailable: false);
      });
    }

    // React to live location updates from the shared GPS provider.
    _locSub = _ref.listen<AsyncValue<GeoLocation>>(
      currentLocationProvider,
      (_, next) => next.whenData(_onLocation),
      fireImmediately: true,
    );
  }

  void _onLocation(GeoLocation loc) {
    final declination =
        LocationUtils.approximateDeclination(loc.latitude, loc.longitude);
    // Publish for search biasing.
    _ref.read(searchProvider.notifier); // ensure created
    _ref.read(userLatLngSetterProvider)(loc.latitude, loc.longitude);

    state = state.copyWith(currentLocation: loc, declination: declination);
    _recomputeTarget();
  }

  void _onHeading(HeadingSample sample) {
    final declination = state.declination;
    // Sensor reports MAGNETIC heading; correct to TRUE north so it shares the
    // same reference as the geographic bearing.
    final trueHeading = BearingCalculator.correctHeadingToTrue(
        sample.smoothedHeading, declination);

    double? relative;
    bool onTarget = false;
    if (state.targetBearing != null) {
      relative = BearingCalculator.relativeDirection(
          state.targetBearing!, trueHeading);
      final diff = AngleUtils.normalize180(relative).abs();
      onTarget = diff <= AppConstants.onTargetThresholdDeg;
      _maybeHaptic(onTarget);
    }

    state = state.copyWith(
      heading: trueHeading,
      rawHeading: sample.rawHeading,
      sensorAccuracy: sample.accuracy,
      relativeDirection: relative,
      onTarget: onTarget,
    );
  }

  void _maybeHaptic(bool onTarget) {
    if (onTarget && !_wasOnTarget) {
      _haptics.lockTick();
    }
    _wasOnTarget = onTarget;
  }

  void _recomputeTarget() {
    final loc = state.currentLocation;
    final dest = state.destination;
    if (loc == null || dest == null) return;

    final bearing = BearingCalculator.bearing(
        loc.latitude, loc.longitude, dest.latitude, dest.longitude);
    final distance = BearingCalculator.distanceMeters(
        loc.latitude, loc.longitude, dest.latitude, dest.longitude);
    final relative =
        BearingCalculator.relativeDirection(bearing, state.heading);

    state = state.copyWith(
      targetBearing: bearing,
      distanceMeters: distance,
      relativeDirection: relative,
    );
  }

  /// Selects a destination, persists it to recents, and starts tracking.
  Future<void> setDestination(Destination dest) async {
    _wasOnTarget = false;
    state = state.copyWith(destination: dest);
    _recomputeTarget();
    await _ref.read(saveDestinationUseCaseProvider).addRecent(dest);
    _ref.read(recentsProvider.notifier).refresh();
    _haptics.success();
  }

  void clearDestination() {
    _wasOnTarget = false;
    state = state.copyWith(clearDestination: true);
  }

  void pauseSensors() => _compassRepo.pause();
  void resumeSensors() => _compassRepo.resume();

  @override
  void dispose() {
    _headingSub?.cancel();
    _locSub?.close();
    super.dispose();
  }
}

final compassViewModelProvider =
    StateNotifierProvider<CompassViewModel, CompassData>((ref) {
  return CompassViewModel(
    ref.watch(compassRepositoryProvider),
    ref.watch(hapticServiceProvider),
    ref,
  );
});
