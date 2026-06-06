import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/theme/colors.dart';
import '../../../../core/utils/angle_utils.dart';
import '../../../../core/utils/bearing_calculator.dart';
import '../../../../core/utils/location_utils.dart';
import '../../../../domain/entities/compass_state.dart';
import '../../../providers/compass_provider.dart';
import '../../../providers/favorites_provider.dart';
import '../../../widgets/common/glass_container.dart';

/// Bottom info card showing destination name, distance, bearing and coords.
class DestinationInfoCard extends ConsumerWidget {
  final CompassData data;
  const DestinationInfoCard({super.key, required this.data});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dest = data.destination;
    if (dest == null) return const SizedBox.shrink();

    final favorites = ref.watch(favoritesProvider);
    final isFav = favorites.any((e) => e.id == dest.id);

    return GlassContainer(
      borderRadius: 24,
      padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.glowBlue.withOpacity(0.15),
                ),
                child: Icon(
                  data.onTarget ? Icons.my_location : Icons.navigation_rounded,
                  color: data.onTarget ? AppColors.glowCyan : AppColors.glowBlue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dest.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w700)),
                    if (dest.address != null)
                      Text(dest.address!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(isFav ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: isFav ? AppColors.warning : AppColors.textSecondary),
                onPressed: () =>
                    ref.read(favoritesProvider.notifier).toggle(dest),
              ),
              IconButton(
                icon: const Icon(Icons.map_outlined,
                    color: AppColors.glowCyan),
                onPressed: () => context.push('/map'),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: AppColors.textSecondary),
                onPressed: () =>
                    ref.read(compassViewModelProvider.notifier).clearDestination(),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _Metric(
                label: 'Distance',
                value: data.distanceMeters == null
                    ? '—'
                    : BearingCalculator.formatDistance(data.distanceMeters!),
                icon: Icons.straighten,
              ),
              _Metric(
                label: 'Bearing',
                value: data.targetBearing == null
                    ? '—'
                    : '${data.targetBearing!.round()}° ${AngleUtils.cardinal(data.targetBearing!)}',
                icon: Icons.explore_outlined,
              ),
              _Metric(
                label: 'Turn',
                value: data.relativeDirection == null
                    ? '—'
                    : _turnHint(data.relativeDirection!),
                icon: Icons.turn_right,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            LocationUtils.formatLatLng(dest.latitude, dest.longitude),
            style: const TextStyle(
                color: AppColors.textTertiary, fontSize: 12, letterSpacing: 0.5),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.15, curve: Curves.easeOut);
  }

  String _turnHint(double relative) {
    final signed = AngleUtils.normalize180(relative);
    if (signed.abs() <= 6) return 'Ahead';
    return signed > 0
        ? '${signed.round()}° right'
        : '${signed.abs().round()}° left';
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _Metric({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: AppColors.glowBlue),
              const SizedBox(width: 4),
              Text(label,
                  style: const TextStyle(
                      color: AppColors.textTertiary, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
