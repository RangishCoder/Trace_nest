import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/screens/splash/splash_screen.dart';
import '../../presentation/screens/auth/auth_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/module_select/module_select_screen.dart';
import '../../presentation/screens/lesson_select/lesson_select_screen.dart';
import '../../presentation/screens/introduction/introduction_screen.dart';
import '../../presentation/screens/tracing/tracing_screen.dart';
import '../../presentation/screens/memory_writing/memory_writing_screen.dart';
import '../../presentation/screens/result/result_screen.dart';
import '../../presentation/screens/progress/progress_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';

// ─────────────────────────────────────────────
//  AppRouter – GoRouter configuration
// ─────────────────────────────────────────────
class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/auth',
        name: 'auth',
        builder: (_, __) => const AuthScreen(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (_, __) => const HomeScreen(),
      ),
      GoRoute(
        path: '/modules',
        name: 'modules',
        builder: (_, __) => const ModuleSelectScreen(),
      ),
      GoRoute(
        path: '/lessons/:moduleId',
        name: 'lessons',
        builder: (_, state) => LessonSelectScreen(
          moduleId: state.pathParameters['moduleId']!,
        ),
      ),
      GoRoute(
        path: '/intro/:lessonId',
        name: 'intro',
        builder: (_, state) => IntroductionScreen(
          lessonId: state.pathParameters['lessonId']!,
        ),
      ),
      GoRoute(
        path: '/trace/:lessonId',
        name: 'trace',
        builder: (_, state) => TracingScreen(
          lessonId: state.pathParameters['lessonId']!,
        ),
      ),
      GoRoute(
        path: '/write/:lessonId',
        name: 'write',
        builder: (_, state) => MemoryWritingScreen(
          lessonId: state.pathParameters['lessonId']!,
        ),
      ),
      GoRoute(
        path: '/result/:lessonId',
        name: 'result',
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return ResultScreen(
            lessonId: state.pathParameters['lessonId']!,
            accuracy: (extra?['accuracy'] as double?) ?? 0.0,
          );
        },
      ),
      GoRoute(
        path: '/progress',
        name: 'progress',
        builder: (_, __) => const ProgressScreen(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (_, __) => const SettingsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.error}'),
      ),
    ),
  );
}
