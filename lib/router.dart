import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vistone_app/models/color_swatch.dart' as models;
import '../screens/splash_screen.dart';
import '../screens/home_screen.dart';
import '../screens/analyzing_screen.dart';
import '../screens/result_screen.dart';
import '../screens/color_preview_screen.dart';
import '../screens/about_screen.dart';

CustomTransitionPage<void> _page(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 250),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    transitionsBuilder: (context, animation, secondaryAnimation, page) {
      final curve = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curve,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(curve),
          child: page,
        ),
      );
    },
  );
}

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      pageBuilder: (_, state) => _page(state, const SplashScreen()),
    ),
    GoRoute(
      path: '/home',
      pageBuilder: (_, state) => _page(state, const HomeScreen()),
    ),
    GoRoute(
      path: '/analyzing',
      pageBuilder: (_, state) => _page(state, const AnalyzingScreen()),
    ),
    GoRoute(
      path: '/result',
      pageBuilder: (_, state) => _page(state, const ResultScreen()),
    ),
    GoRoute(
      path: '/color-preview',
      pageBuilder: (context, state) {
        final extra = state.extra is Map<String, dynamic>
            ? state.extra as Map<String, dynamic>
            : const <String, dynamic>{};
        final swatch = extra['swatch'] is models.ColorSwatch
            ? extra['swatch'] as models.ColorSwatch
            : const models.ColorSwatch(name: 'Forest Pine', hex: '#24564D');
        final isAvoid = extra['isAvoid'] is bool
            ? extra['isAvoid'] as bool
            : false;
        final undertone = extra['undertone'] is String
            ? extra['undertone'] as String
            : 'Neutral';

        return _page(
          state,
          ColorPreviewScreen(
            swatch: swatch,
            isAvoid: isAvoid,
            undertone: undertone,
          ),
        );
      },
    ),
    GoRoute(
      path: '/about',
      pageBuilder: (_, state) => _page(state, const AboutScreen()),
    ),
  ],
);
