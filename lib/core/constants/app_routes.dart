import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taskflow/presentation/pages/auth/login_page.dart';
import 'package:taskflow/presentation/pages/auth/register_page.dart';
import 'package:taskflow/presentation/pages/home/home_page.dart';
import 'package:taskflow/presentation/pages/projects/project_detail_page.dart';
import 'package:taskflow/presentation/pages/projects/project_form_page.dart';
import 'package:taskflow/presentation/pages/projects/project_list_page.dart';
import 'package:taskflow/presentation/pages/splash/splash_page.dart';
import 'package:taskflow/presentation/pages/tasks/task_detail_page.dart';
import 'package:taskflow/presentation/pages/tasks/task_form_page.dart';
import 'package:taskflow/presentation/pages/tasks/task_list_page.dart';
import 'package:taskflow/presentation/pages/profile/profile_page.dart';
import 'package:taskflow/presentation/providers/auth_provider.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String tasks = '/tasks';
  static const String taskDetail = '/tasks/:id';
  static const String taskCreate = '/tasks/create';
  static const String taskEdit = '/tasks/:id/edit';
  static const String projects = '/projects';
  static const String projectDetail = '/projects/:id';
  static const String projectCreate = '/projects/create';
  static const String projectEdit = '/projects/:id/edit';
  static const String profile = '/profile';
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    redirect: (context, state) {
      final isLoggedIn = authState.value != null;
      final isAuthRoute = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register ||
          state.matchedLocation == AppRoutes.splash;

      if (!isLoggedIn && !isAuthRoute) return AppRoutes.login;
      if (isLoggedIn && state.matchedLocation == AppRoutes.login) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: AppRoutes.tasks,
        builder: (context, state) => const TaskListPage(),
        routes: [
          GoRoute(
            path: 'create',
            builder: (context, state) => const TaskFormPage(),
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) =>
                TaskDetailPage(taskId: state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (context, state) =>
                    TaskFormPage(taskId: state.pathParameters['id']),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.projects,
        builder: (context, state) => const ProjectListPage(),
        routes: [
          GoRoute(
            path: 'create',
            builder: (context, state) => const ProjectFormPage(),
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) =>
                ProjectDetailPage(projectId: state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (context, state) =>
                    ProjectFormPage(projectId: state.pathParameters['id']),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfilePage(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Page introuvable: ${state.error}')),
    ),
  );
});