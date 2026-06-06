import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/config/theme/colors.dart';
import '../../../../domain/entities/destination.dart';
import '../../../providers/compass_provider.dart';
import '../../../providers/search_provider.dart';
import '../../../widgets/common/glass_container.dart';

/// Animated autocomplete search bar backed by Google Places.
class SearchBarWidget extends ConsumerStatefulWidget {
  const SearchBarWidget({super.key});

  @override
  ConsumerState<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends ConsumerState<SearchBarWidget> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  bool _expanded = false;

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _collapse() {
    setState(() => _expanded = false);
    _focus.unfocus();
    ref.read(searchProvider.notifier).clear();
  }

  Future<void> _onSelect(suggestion) async {
    FocusScope.of(context).unfocus();
    setState(() => _expanded = false);
    try {
      final Destination dest =
          await ref.read(searchProvider.notifier).resolve(suggestion);
      await ref.read(compassViewModelProvider.notifier).setDestination(dest);
      _controller.text = dest.name;
      ref.read(searchProvider.notifier).clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not resolve that place.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final search = ref.watch(searchProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassContainer(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          borderRadius: 18,
          child: Row(
            children: [
              const SizedBox(width: 8),
              const Icon(Icons.search, color: AppColors.glowCyan),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(color: AppColors.textPrimary),
                  onTap: () => setState(() => _expanded = true),
                  onChanged: (v) {
                    setState(() => _expanded = true);
                    ref.read(searchProvider.notifier).query(v);
                  },
                  decoration: const InputDecoration(
                    hintText: 'Search any place on Earth…',
                    hintStyle: TextStyle(color: AppColors.textTertiary),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              if (search.loading)
                const Padding(
                  padding: EdgeInsets.all(10),
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppColors.glowCyan),
                  ),
                )
              else if (_controller.text.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.textSecondary),
                  onPressed: () {
                    _controller.clear();
                    _collapse();
                  },
                ),
            ],
          ),
        ),
        if (_expanded && (search.suggestions.isNotEmpty || search.error != null))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: GlassContainer(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: _buildResults(search),
            ),
          ),
        if (!AppConfig.hasValidApiKey)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 4),
            child: Text(
              'Set GOOGLE_API_KEY to enable live search.',
              style: TextStyle(
                  color: AppColors.warning.withOpacity(0.9), fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _buildResults(SearchState search) {
    if (search.error != null) {
      return Padding(
        padding: const EdgeInsets.all(14),
        child: Text(search.error!.message,
            style: const TextStyle(color: AppColors.danger)),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const ClampingScrollPhysics(),
      itemCount: search.suggestions.length,
      separatorBuilder: (_, __) =>
          Divider(height: 1, color: AppColors.cardBorder.withOpacity(0.4)),
      itemBuilder: (_, i) {
        final s = search.suggestions[i];
        return ListTile(
          dense: true,
          leading: const Icon(Icons.place_outlined,
              color: AppColors.glowBlue, size: 20),
          title: Text(s.primaryText,
              style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600)),
          subtitle: s.secondaryText.isEmpty
              ? null
              : Text(s.secondaryText,
                  style: const TextStyle(color: AppColors.textSecondary)),
          onTap: () {
            HapticFeedback.selectionClick();
            _onSelect(s);
          },
        );
      },
    );
  }
}
