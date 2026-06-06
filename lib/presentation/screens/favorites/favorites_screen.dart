import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/theme/colors.dart';
import '../../../domain/entities/destination.dart';
import '../../providers/compass_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../widgets/common/glass_container.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final recents = ref.watch(recentsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Saved & Recent')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionTitle('Favorites', count: favorites.length),
          if (favorites.isEmpty)
            const _Empty('Star a destination to keep it here.')
          else
            ...favorites.map((d) => _DestTile(d, isFav: true)),
          const SizedBox(height: 24),
          Row(
            children: [
              _SectionTitle('Recent', count: recents.length),
              const Spacer(),
              if (recents.isNotEmpty)
                TextButton(
                  onPressed: () => ref.read(recentsProvider.notifier).clear(),
                  child: const Text('Clear'),
                ),
            ],
          ),
          if (recents.isEmpty)
            const _Empty('Your recent searches will appear here.')
          else
            ...recents.map((d) => _DestTile(d, isFav: false)),
        ],
      ),
    );
  }
}

class _DestTile extends ConsumerWidget {
  final Destination d;
  final bool isFav;
  const _DestTile(this.d, {required this.isFav});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: ListTile(
          leading: const Icon(Icons.place, color: AppColors.glowBlue),
          title: Text(d.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
          subtitle: d.address == null
              ? null
              : Text(d.address!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textSecondary)),
          trailing: IconButton(
            icon: Icon(
                ref.watch(favoritesProvider).any((e) => e.id == d.id)
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                color: AppColors.warning),
            onPressed: () => ref.read(favoritesProvider.notifier).toggle(d),
          ),
          onTap: () async {
            await ref
                .read(compassViewModelProvider.notifier)
                .setDestination(d);
            if (context.mounted) context.go('/');
          },
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  final int count;
  const _SectionTitle(this.text, {required this.count});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text('$text ($count)',
          style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700)),
    );
  }
}

class _Empty extends StatelessWidget {
  final String text;
  const _Empty(this.text);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(text,
          style: const TextStyle(color: AppColors.textTertiary)),
    );
  }
}
