import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_settings.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/authentication/auth_screen.dart';
import '../features/exercises/exercise.dart';
import '../features/exercises/exercise_detail_screen.dart';
import '../features/health/chair_stand_test_screen.dart';
import '../features/health/health_check_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/workout/workout_screen.dart';
import 'theme.dart';
import 'native_tab_navigation.dart';

final _router = GoRouter(
  initialLocation: '/',
  observers: [nativeTabRouteObserver],
  routes: [
    GoRoute(path: '/', builder: (context, state) => const StartGate()),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/exercise/:id',
      builder: (context, state) {
        final exercise = exercises.firstWhere(
          (item) => item.id == state.pathParameters['id'],
        );
        return ExerciseDetailScreen(exercise: exercise);
      },
    ),
    GoRoute(
      path: '/workout/:id',
      builder: (context, state) {
        final exercise = exercises.firstWhere(
          (item) => item.id == state.pathParameters['id'],
        );
        return WorkoutScreen(exercise: exercise);
      },
    ),
    GoRoute(
      path: '/check-in',
      builder: (context, state) => const HealthCheckScreen(),
    ),
    GoRoute(
      path: '/chair-stand-test',
      builder: (context, state) => const ChairStandTestScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/auth/login',
      builder: (context, state) => const AuthScreen(page: AuthPage.login),
    ),
    GoRoute(
      path: '/auth/register',
      builder: (context, state) => const AuthScreen(page: AuthPage.register),
    ),
    GoRoute(
      path: '/auth/reset',
      builder: (context, state) => const AuthScreen(page: AuthPage.reset),
    ),
  ],
);

class KinfitApp extends StatelessWidget {
  const KinfitApp({super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: appSettings,
    builder: (context, _) => MaterialApp.router(
      title: 'KinFit',
      debugShowCheckedModeBanner: false,
      theme: kinfitTheme,
      routerConfig: _router,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: appSettings.largeText
                ? _PreferenceTextScaler(media.textScaler, 1.12)
                : media.textScaler,
          ),
          child: DefaultTextStyle.merge(
            // Keep platform text-decoration defaults from adding visible
            // underline/highlight artifacts to ordinary Kinfit copy.
            style: const TextStyle(decoration: TextDecoration.none),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    ),
  );
}

class _PreferenceTextScaler extends TextScaler {
  const _PreferenceTextScaler(this.base, this.multiplier);

  final TextScaler base;
  final double multiplier;

  @override
  double scale(double fontSize) => base.scale(fontSize) * multiplier;

  @override
  double get textScaleFactor => scale(14) / 14;

  @override
  bool operator ==(Object other) =>
      other is _PreferenceTextScaler &&
      other.base == base &&
      other.multiplier == multiplier;

  @override
  int get hashCode => Object.hash(base, multiplier);
}
