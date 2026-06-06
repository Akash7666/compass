import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/failure.dart';
import '../../data/datasources/remote/places_datasource.dart';
import '../../data/repositories/places_repository_impl.dart';
import '../../domain/entities/destination.dart';
import '../../domain/entities/place_suggestion.dart';
import '../../domain/repositories/places_repository.dart';
import '../../domain/usecases/search_places_usecase.dart';

final dioProvider = Provider<Dio>((ref) => Dio());

final placesDataSourceProvider = Provider<PlacesDataSource>(
  (ref) => PlacesDataSource(ref.watch(dioProvider)),
);

final placesRepositoryProvider = Provider<PlacesRepository>(
  (ref) => PlacesRepositoryImpl(ref.watch(placesDataSourceProvider)),
);

final searchUseCaseProvider = Provider<SearchPlacesUseCase>(
  (ref) => SearchPlacesUseCase(ref.watch(placesRepositoryProvider)),
);

/// View-model backing the autocomplete search bar.
class SearchState {
  final bool loading;
  final List<PlaceSuggestion> suggestions;
  final Failure? error;
  const SearchState({
    this.loading = false,
    this.suggestions = const [],
    this.error,
  });

  SearchState copyWith({
    bool? loading,
    List<PlaceSuggestion>? suggestions,
    Failure? error,
    bool clearError = false,
  }) =>
      SearchState(
        loading: loading ?? this.loading,
        suggestions: suggestions ?? this.suggestions,
        error: clearError ? null : (error ?? this.error),
      );
}

class SearchNotifier extends StateNotifier<SearchState> {
  final SearchPlacesUseCase _useCase;
  final Ref _ref;
  Timer? _debounce;

  SearchNotifier(this._useCase, this._ref) : super(const SearchState());

  /// Debounced query → suggestions, biased toward the user's location.
  void query(String text) {
    _debounce?.cancel();
    if (text.trim().length < 2) {
      state = const SearchState();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 320), () => _run(text));
  }

  Future<void> _run(String text) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      double? lat, lon;
      final loc = _ref.read(_lastLatLngProvider);
      if (loc != null) {
        lat = loc.$1;
        lon = loc.$2;
      }
      final results =
          await _useCase.suggest(text, lat: lat, lon: lon);
      if (!mounted) return;
      state = state.copyWith(loading: false, suggestions: results);
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(loading: false, error: Failure.fromException(e));
    }
  }

  Future<Destination> resolve(PlaceSuggestion s) => _useCase.resolve(s);

  void clear() {
    _debounce?.cancel();
    state = const SearchState();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

/// Set by the compass view-model so search can bias results geographically.
final _lastLatLngProvider = StateProvider<(double, double)?>((ref) => null);

final searchProvider =
    StateNotifierProvider<SearchNotifier, SearchState>((ref) {
  return SearchNotifier(ref.watch(searchUseCaseProvider), ref);
});

/// Exposes the bias setter to widgets without leaking the private provider.
final userLatLngSetterProvider =
    Provider<void Function(double, double)>((ref) {
  return (lat, lon) =>
      ref.read(_lastLatLngProvider.notifier).state = (lat, lon);
});
