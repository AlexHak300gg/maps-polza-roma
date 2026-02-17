import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';
import '../../presentation/screens/map/map_screen.dart';
import '../../presentation/screens/map/point_detail_screen.dart';
import '../../presentation/screens/map/point_form_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../../presentation/screens/settings/profile_screen.dart';
import '../../presentation/screens/settings/calendar_screen.dart';
import '../../presentation/screens/settings/note_form_screen.dart';
import '../../presentation/screens/main_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppConstants.initialRoute,
    debugLogDiagnostics: true,
    routes: [
      // Auth Routes
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // Main App Routes (Protected)
      ShellRoute(
        builder: (context, state, child) => MainScreen(child: child),
        routes: [
          // Map Routes
          GoRoute(
            path: '/',
            name: 'home',
            builder: (context, state) => const MapScreen(),
            routes: [
              GoRoute(
                path: 'point/:id',
                name: 'point_detail',
                builder: (context, state) {
                  final id = int.parse(state.pathParameters['id']!);
                  return PointDetailScreen(id: id);
                },
              ),
              GoRoute(
                path: 'point/add',
                name: 'add_point',
                builder: (context, state) => const PointFormScreen(),
              ),
              GoRoute(
                path: 'point/:id/edit',
                name: 'edit_point',
                builder: (context, state) {
                  final id = int.parse(state.pathParameters['id']!);
                  return PointFormScreen(pointId: id);
                },
              ),
            ],
          ),

          // Calendar Routes
          GoRoute(
            path: '/calendar',
            name: 'calendar',
            builder: (context, state) => const CalendarScreen(),
            routes: [
              GoRoute(
                path: 'note/add',
                name: 'add_note',
                builder: (context, state) {
                  final dateString = state.uri.queryParameters['date'];
                  final date = dateString != null
                      ? DateTime.parse(dateString)
                      : DateTime.now();
                  return NoteFormScreen(selectedDate: date);
                },
              ),
              GoRoute(
                path: 'note/:id/edit',
                name: 'edit_note',
                builder: (context, state) {
                  final id = int.parse(state.pathParameters['id']!);
                  return NoteFormScreen(noteId: id);
                },
              ),
            ],
          ),

          // Settings Routes
          GoRoute(
            path: '/settings',
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
            routes: [
              GoRoute(
                path: 'profile',
                name: 'profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Redirect root to home
      GoRoute(
        path: '/root',
        redirect: (context, state) => '/',
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Страница не найдена',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Ошибка: ${state.error}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('На главную'),
            ),
          ],
        ),
      ),
    ),
  );
}