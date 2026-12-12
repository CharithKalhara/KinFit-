import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_settings.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/authentication/account_access.dart';
import '../features/authentication/account_access_screen.dart';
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

Exercise? _routeExercise(String? id) {
  if (id == chairStandTestExercise.id) return chairStandTestExercise;
  for (final exercise in exercises) {
    if (exercise.id == id) return exercise;
  }
  return null;
}

String? _redirect(BuildContext context, GoRouterState route) {
  final path = route.uri.path;
  final authPage = path.startsWith('/auth/');
  if (!accountAccess.authReady && !accountAccess.failed) {
    return path == '/' ? null : '/';
  }
  if (accountAccess.failed) {
    return path == '/access' ? null : '/access';
  }
  if (accountAccess.user == null) {
    return path == '/' || authPage ? null : '/';
  }
  if (!accountAccess.canUseWorkouts) {
    return path == '/access' ? null : '/access';
  }
  final ncd = accountAccess.state == AccountState.approved;
  if (path == '/' || path == '/access' || authPage) {
    return ncd || appSettings.onboardingComplete ? '/home' : '/onboarding';
  }
  if (ncd && (path == '/onboarding' || path == '/chair-stand-test')) {
    return '/home';
  }
  if (path.startsWith('/exercise/') || path.startsWith('/workout/')) {
    final exercise = _routeExercise(route.pathParameters['id']);
    if (exercise == null ||
        (ncd && !exercise.modes.contains(UserMode.ncd)) ||
        (!ncd && exercise.modes.every((mode) => mode == UserMode.ncd))) {
      return '/home';
    }
  }
  return null;
}

final _router = GoRouter(
  initialLocation: '/',
  refreshListenable: accountAccess,
  redirect: _redirect,
  observers: [nativeTabRouteObserver],
  routes: [
    GoRoute(path: '/', builder: (context, state) => const StartGate()),
    GoRoute(
      path: '/access',
      builder: (context, state) =>
          AccountAccessScreen(key: ValueKey(accountAccess.user?.uid)),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => DashboardScreen(
        key: ValueKey(accountAccess.user!.uid),
        accountUid: accountAccess.user!.uid,
        ncd: accountAccess.state == AccountState.approved,
      ),
    ),
    GoRoute(
      path: '/exercise/:id',
      builder: (context, state) {
        final exercise = _routeExercise(state.pathParameters['id'])!;
        return ExerciseDetailScreen(exercise: exercise);
      },
    ),
    GoRoute(
      path: '/workout/:id',
      builder: (context, state) {
        final exercise = _routeExercise(state.pathParameters['id'])!;
        return WorkoutScreen(
          exercise: exercise,
          accountUid: accountAccess.user!.uid,
          startWhenTracked:
              state.uri.queryParameters['start'] == '1' &&
              exercise.id != chairStandTestExercise.id,
        );
      },
    ),
    GoRoute(
      path: '/check-in',
      builder: (context, state) =>
          HealthCheckScreen(accountUid: accountAccess.user!.uid),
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
      builder: (context, state) => AuthScreen(
        page: AuthPage.register,
        ncdTrack: state.uri.queryParameters['track'] == 'ncd',
      ),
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
