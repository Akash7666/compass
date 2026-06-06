import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/destination.dart';
import '../../domain/usecases/get_favorites_usecase.dart';
import '../../domain/usecases/save_destination_usecase.dart';
import 'location_provider.dart';

final getFavoritesUseCaseProvider = Provider<GetFavoritesUseCase>(
  (ref) => GetFavoritesUseCase(ref.watch(cacheDataSourceProvider)),
);

final saveDestinationUseCaseProvider = Provider<SaveDestinationUseCase>(
  (ref) => SaveDestinationUseCase(ref.watch(cacheDataSourceProvider)),
);

class FavoritesNotifier extends StateNotifier<List<Destination>> {
  final GetFavoritesUseCase _get;
  final SaveDestinationUseCase _save;
  FavoritesNotifier(this._get, this._save) : super(const []) {
    state = _get.favorites();
  }

  Future<void> toggle(Destination d) async {
    await _save.toggleFavorite(d);
    state = _get.favorites();
  }

  bool isFavorite(String id) => state.any((e) => e.id == id);
}

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, List<Destination>>((ref) {
  return FavoritesNotifier(
    ref.watch(getFavoritesUseCaseProvider),
    ref.watch(saveDestinationUseCaseProvider),
  );
});

class RecentsNotifier extends StateNotifier<List<Destination>> {
  final GetFavoritesUseCase _get;
  RecentsNotifier(this._get) : super(const []) {
    state = _get.recents();
  }

  void refresh() => state = _get.recents();

  Future<void> clear() async {
    await _get.clearRecents();
    state = const [];
  }
}

final recentsProvider =
    StateNotifierProvider<RecentsNotifier, List<Destination>>((ref) {
  return RecentsNotifier(ref.watch(getFavoritesUseCaseProvider));
});
