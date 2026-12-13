import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../features/dashboard/presentation/screens/records_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = ValueNotifier<AsyncValue<bool>>(
    ref.read(authControllerProvider),
  );

  ref.listen<AsyncValue<bool>>(
    authControllerProvider,
    (_, next) {
      authNotifier.value = next;
    },
  );

  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final authState = authNotifier.value;
      final isLoading = authState.isLoading;
      final isAuthenticated = authState.valueOrNull ?? false;
      final isLoginRoute = state.matchedLocation == '/';

      if (isLoading) return null;

      if (!isAuthenticated && !isLoginRoute) {
        return '/';
      }

      if (isAuthenticated && isLoginRoute) {
        return '/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/records/:area',
        builder: (context, state) => RecordsScreen(
          area: state.pathParameters['area']!,
        ),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    authNotifier.dispose();
  });

  return router;
});
