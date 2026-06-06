import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/theme/colors.dart';
import '../../../core/errors/failure.dart';
import '../../../services/location_service.dart';
import '../../providers/compass_provider.dart';
import '../../providers/location_provider.dart';
import 'widgets/compass_widget.dart';
import 'widgets/destination_info_card.dart';
import 'widgets/search_bar_widget.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Lifecycle-aware: pause sensors in the background to save battery.
    final vm = ref.read(compassViewModelProvider.notifier);
    if (state == AppLifecycleState.resumed) {
      vm.resumeSensors();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      vm.pauseSensors();
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(compassViewModelProvider);
    final locationAsync = ref.watch(currentLocationProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          const _BackgroundGradient(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _TopBar(),
                  const SizedBox(height: 8),
                  const SearchBarWidget(),
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (!data.sensorAvailable)
                            const _SensorWarning()
                          else
                            CompassWidget(
                              heading: data.heading,
                              relativeDirection: data.relativeDirection,
                              onTarget: data.onTarget,
                            ).animate().fadeIn(duration: 500.ms).scale(
                                begin: const Offset(0.9, 0.9),
                                curve: Curves.easeOutBack),
                          const SizedBox(height: 24),
                          _StatusLine(
                            data: data,
                            locationAsync: locationAsync,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (data.hasDestination)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: DestinationInfoCard(data: data),
                    ),
                ],
              ),
            ),
          ),
          if (locationAsync.hasError)
            _LocationErrorOverlay(
              failure: Failure.fromException(locationAsync.error!),
            ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text('World Direction',
            style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w800)),
        const Spacer(),
        IconButton(
          icon: const Icon(Icons.star_rounded, color: AppColors.warning),
          onPressed: () => context.push('/favorites'),
        ),
        IconButton(
          icon: const Icon(Icons.map_rounded, color: AppColors.glowCyan),
          onPressed: () => context.push('/map'),
        ),
      ],
    );
  }
}

class _StatusLine extends StatelessWidget {
  final dynamic data;
  final AsyncValue locationAsync;
  const _StatusLine({required this.data, required this.locationAsync});

  @override
  Widget build(BuildContext context) {
    final loc = locationAsync.valueOrNull;
    final text = loc == null
        ? 'Acquiring GPS…'
        : data.hasDestination
            ? 'Tracking destination • GPS ±${loc.accuracy?.round() ?? '?'} m'
            : 'Search a place to start guidance';
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          loc == null ? Icons.gps_not_fixed : Icons.gps_fixed,
          size: 16,
          color: loc == null ? AppColors.warning : AppColors.success,
        ),
        const SizedBox(width: 6),
        Text(text,
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 13)),
      ],
    );
  }
}

class _SensorWarning extends StatelessWidget {
  const _SensorWarning();
  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        Icon(Icons.explore_off, size: 64, color: AppColors.warning),
        SizedBox(height: 16),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            'No compass sensor detected on this device. Destination distance '
            'and bearing still work, but live needle tracking is unavailable.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }
}

class _BackgroundGradient extends StatelessWidget {
  const _BackgroundGradient();
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.4),
          radius: 1.2,
          colors: [Color(0xFF141B2E), AppColors.background],
        ),
      ),
    );
  }
}

class _LocationErrorOverlay extends ConsumerWidget {
  final Failure failure;
  const _LocationErrorOverlay({required this.failure});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPermanent = failure.type == FailureType.permissionPermanent;
    final isGps = failure.type == FailureType.gpsDisabled;
    return Positioned(
      left: 16,
      right: 16,
      bottom: 24,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.danger.withOpacity(0.6)),
          ),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppColors.danger),
              const SizedBox(width: 12),
              Expanded(
                child: Text(failure.message,
                    style: const TextStyle(color: AppColors.textPrimary)),
              ),
              if (isPermanent || isGps)
                TextButton(
                  onPressed: () {
                    final svc = ref.read(locationServiceProvider);
                    isGps
                        ? svc.openLocationSettings()
                        : svc.openAppSettings();
                  },
                  child: const Text('Settings'),
                )
              else
                TextButton(
                  onPressed: () => ref.invalidate(currentLocationProvider),
                  child: const Text('Retry'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
