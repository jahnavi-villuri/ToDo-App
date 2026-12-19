import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:todo/features/auth/domain/entities/app_user.dart';
import 'package:todo/features/auth/presentation/providers/auth_provider.dart';
import 'package:todo/features/auth/presentation/screens/login_screen.dart';
import 'package:todo/features/auth/presentation/screens/register_screen.dart';
import 'package:todo/features/splash/presentation/splash_screen.dart';
import 'package:todo/features/tasks/domain/entities/task.dart';
import 'package:todo/features/tasks/presentation/screens/dashboard_screen.dart';
import 'package:todo/features/tasks/presentation/screens/task_detail_screen.dart';
import 'package:todo/features/tasks/presentation/screens/task_form_screen.dart';

/// Named route paths used across the application.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard';
  static const String createTask = '/tasks/new';
  static const String editTask = '/tasks/edit';
  static const String taskDetail = '/tasks/:id';

  static String taskDetailPath(String taskId) => '/tasks/$taskId';
}

/// Bridges Riverpod's [authStateProvider] stream into GoRouter's [refreshListenable].
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    _subscription = ref.listen<AsyncValue<AppUser?>>(
      authStateProvider,
      (_, _) => notifyListeners(),
    );
  }

  late final ProviderSubscription<AsyncValue<AppUser?>> _subscription;

  @override
  void dispose() {
    _subscription.close();
    super.dispose();
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authStateProvider);
      final location = state.matchedLocation;

      if (authState.isLoading && !authState.hasValue) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }

      final isAuthenticated = authState.asData?.value != null;
      final isAuthRoute =
          location == AppRoutes.login || location == AppRoutes.register;

      if (isAuthenticated) {
        if (location == AppRoutes.splash || isAuthRoute) {
          return AppRoutes.dashboard;
        }
        return null;
      }

      if (!isAuthRoute) {
        return AppRoutes.login;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.createTask,
        builder: (context, state) => const TaskFormScreen(),
      ),
      GoRoute(
        path: AppRoutes.editTask,
        builder: (context, state) {
          final task = state.extra is Task ? state.extra! as Task : null;
          return TaskFormScreen(initialTask: task);
        },
      ),
      GoRoute(
        path: AppRoutes.taskDetail,
        builder: (context, state) {
          final taskId = state.pathParameters['id'] ?? '';
          return TaskDetailScreen(taskId: taskId);
        },
      ),
    ],
  );
});
