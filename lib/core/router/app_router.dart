import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/admin_dashboard_screen.dart';
import '../../features/admin/admin_workout_editor_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/signup_screen.dart';
import '../../features/coach/coach_screen.dart';
import '../../features/health/health_sync_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/library/exercise_detail_screen.dart';
import '../../features/library/library_screen.dart';
import '../../features/nutrition/nutrition_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/plans/plan_detail_screen.dart';
import '../../features/plans/plans_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/progress/progress_screen.dart';
import '../../features/reminders/reminders_screen.dart';
import '../../features/shell/shell_scaffold.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/subscription/subscription_screen.dart';
import '../../features/welcome/welcome_screen.dart';
import '../../features/workout/workout_complete_screen.dart';
import '../../features/workout/workout_player_screen.dart';
import '../../providers/auth_provider.dart';

/// Central list of route paths so screens never hard-code strings.
class Routes {
  Routes._();
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const login = '/login';
  static const signup = '/signup';
  static const onboarding = '/onboarding';
  static const home = '/home';
  static const plans = '/plans';
  static const progress = '/progress';
  static const nutrition = '/nutrition';
  static const profile = '/profile';
  static const library = '/library';
  static const coach = '/coach';
  static const subscription = '/subscription';
  static const health = '/health';
  static const reminders = '/reminders';
  static const admin = '/admin';
  static const workoutComplete = '/workout-complete';

  static String plan(String id) => '/plan/$id';
  static String exercise(String id) => '/exercise/$id';
  static String workout(String planId, String dayId) => '/workout/$planId/$dayId';
  static String adminEdit(String id) => '/admin/edit/$id';
}

class _RouterRefresh extends ChangeNotifier {
  void ping() => notifyListeners();
}

CustomTransitionPage<void> _page(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 380),
    reverseTransitionDuration: const Duration(milliseconds: 260),
    transitionsBuilder: (context, animation, secondary, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
              .animate(curved),
          child: child,
        ),
      );
    },
  );
}

Page<void> _tab(GoRouterState state, Widget child) =>
    NoTransitionPage<void>(key: state.pageKey, child: child);

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh();
  ref.listen<AuthState>(authProvider, (_, __) => refresh.ping());
  ref.onDispose(refresh.dispose);

  const publicPaths = {Routes.splash, Routes.welcome, Routes.login, Routes.signup};
  const authOnlyEntry = {Routes.welcome, Routes.login, Routes.signup, Routes.onboarding};

  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final loc = state.matchedLocation;

      if (auth.status == AuthStatus.unknown) return null; // splash keeps waiting

      if (!auth.isSignedIn) {
        return publicPaths.contains(loc) ? null : Routes.welcome;
      }
      // Signed in from here on.
      if (loc == Routes.splash) return null; // splash decides when to leave
      if (auth.needsOnboarding) {
        return loc == Routes.onboarding ? null : Routes.onboarding;
      }
      if (authOnlyEntry.contains(loc)) return Routes.home;
      if (loc.startsWith(Routes.admin) && !(auth.user?.isAdmin ?? false)) {
        return Routes.profile;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        pageBuilder: (c, s) => _page(s, const SplashScreen()),
      ),
      GoRoute(
        path: Routes.welcome,
        pageBuilder: (c, s) => _page(s, const WelcomeScreen()),
      ),
      GoRoute(
        path: Routes.login,
        pageBuilder: (c, s) => _page(s, const LoginScreen()),
      ),
      GoRoute(
        path: Routes.signup,
        pageBuilder: (c, s) => _page(s, const SignupScreen()),
      ),
      GoRoute(
        path: Routes.onboarding,
        pageBuilder: (c, s) => _page(s, const OnboardingScreen()),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => ShellScaffold(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.home,
              pageBuilder: (c, s) => _tab(s, const HomeScreen()),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.plans,
              pageBuilder: (c, s) => _tab(s, const PlansScreen()),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.progress,
              pageBuilder: (c, s) => _tab(s, const ProgressScreen()),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.nutrition,
              pageBuilder: (c, s) => _tab(s, const NutritionScreen()),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.profile,
              pageBuilder: (c, s) => _tab(s, const ProfileScreen()),
            ),
          ]),
        ],
      ),
      GoRoute(
        path: '/plan/:id',
        pageBuilder: (c, s) =>
            _page(s, PlanDetailScreen(planId: s.pathParameters['id']!)),
      ),
      GoRoute(
        path: Routes.library,
        pageBuilder: (c, s) => _page(s, const LibraryScreen()),
      ),
      GoRoute(
        path: '/exercise/:id',
        pageBuilder: (c, s) =>
            _page(s, ExerciseDetailScreen(exerciseId: s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/workout/:planId/:dayId',
        pageBuilder: (c, s) => _page(
          s,
          WorkoutPlayerScreen(
            planId: s.pathParameters['planId']!,
            dayId: s.pathParameters['dayId']!,
          ),
        ),
      ),
      GoRoute(
        path: Routes.workoutComplete,
        pageBuilder: (c, s) => _page(s, const WorkoutCompleteScreen()),
      ),
      GoRoute(
        path: Routes.coach,
        pageBuilder: (c, s) => _page(s, const CoachScreen()),
      ),
      GoRoute(
        path: Routes.subscription,
        pageBuilder: (c, s) => _page(s, const SubscriptionScreen()),
      ),
      GoRoute(
        path: Routes.health,
        pageBuilder: (c, s) => _page(s, const HealthSyncScreen()),
      ),
      GoRoute(
        path: Routes.reminders,
        pageBuilder: (c, s) => _page(s, const RemindersScreen()),
      ),
      GoRoute(
        path: Routes.admin,
        pageBuilder: (c, s) => _page(s, const AdminDashboardScreen()),
      ),
      GoRoute(
        path: '/admin/edit/:id',
        pageBuilder: (c, s) =>
            _page(s, AdminWorkoutEditorScreen(planId: s.pathParameters['id']!)),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
