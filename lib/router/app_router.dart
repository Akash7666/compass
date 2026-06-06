import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../presentation/providers/location_provider.dart';
import '../presentation/screens/favorites/favorites_screen.dart';
import '../presentation/screens/home/home_screen.dart';
import '../presentation/screens/map/map_screen.dart';
import '../presentation/screens/onboarding/onboarding_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final cache = ref.watch(cacheDataSourceProvider);

  return GoRouter(
    initialLocation: cache.onboardingDone ? '/' : '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        pageBuilder: (_, __) => const NoTransitionPage(child: OnboardingScreen()),
      ),
      GoRoute(
        path: '/',
        pageBuilder: (_, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const HomeScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
        ),
      ),
      GoRoute(
        path: '/favorites',
        pageBuilder: (_, state) => _slide(state, const FavoritesScreen()),
      ),
      GoRoute(
        path: '/map',
        pageBuilder: (_, state) => _slide(state, const MapScreen()),
      ),
    ],
    errorBuilder: (_, __) => const Scaffold(
      body: Center(child: Text('Route not found')),
    ),
  );
});

CustomTransitionPage _slide(GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (_, anim, __, c) => SlideTransition(
      position: Tween(begin: const Offset(0, 0.08), end: Offset.zero)
          .chain(CurveTween(curve: Curves.easeOut))
          .animate(anim),
      child: FadeTransition(opacity: anim, child: c),
    ),
  );
}
