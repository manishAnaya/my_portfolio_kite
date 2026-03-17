import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../storage/auth_storage.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/auth_callback_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/holdings/screens/holdings_screen.dart';
import '../../features/positions/screens/positions_screen.dart';
import '../../features/orders/screens/orders_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/ai_analysis/screens/ai_analysis_screen.dart';
import '../../features/shared/widgets/main_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authStorage = ref.watch(authStorageProvider);

  return GoRouter(
    initialLocation: '/dashboard',
    redirect: (context, state) async {
      final isLoggedIn = await authStorage.hasValidSession();
      final loc = state.matchedLocation;
      final isAuthRoute = loc == '/login' || loc.startsWith('/auth/');

      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && isAuthRoute) return '/dashboard';
      return null;
    },
    routes: [
      // ── Public ─────────────────────────────────────────────────────────────
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: '/auth/callback',
        builder: (_, state) => AuthCallbackScreen(
          requestToken: state.uri.queryParameters['request_token'],
        ),
      ),

      // ── Protected (inside bottom-nav shell) ────────────────────────────────
      ShellRoute(
        builder: (_, _, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            pageBuilder: (_, _) =>
                const NoTransitionPage(child: DashboardScreen()),
          ),
          GoRoute(
            path: '/holdings',
            pageBuilder: (_, _) =>
                const NoTransitionPage(child: HoldingsScreen()),
          ),
          GoRoute(
            path: '/positions',
            pageBuilder: (_, _) =>
                const NoTransitionPage(child: PositionsScreen()),
          ),
          GoRoute(
            path: '/orders',
            pageBuilder: (_, _) =>
                const NoTransitionPage(child: OrdersScreen()),
          ),
          GoRoute(
            path: '/ai',
            pageBuilder: (_, _) =>
                const NoTransitionPage(child: AiAnalysisScreen()),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (_, _) =>
                const NoTransitionPage(child: ProfileScreen()),
          ),
        ],
      ),
    ],
    errorBuilder: (_, state) =>
        Scaffold(body: Center(child: Text('Route error: ${state.error}'))),
  );
});
