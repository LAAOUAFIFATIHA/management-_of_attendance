import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/auth_service.dart';
import '../pages/login_page.dart';
import '../pages/dashboard_page.dart';
import '../pages/seances_page.dart';
import '../pages/create_seance_page.dart';
import '../pages/attendance_page.dart';
import '../pages/reports_page.dart';
import '../pages/profile_page.dart';
import '../pages/main_layout.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isLoggedIn = authState.value != null;
      final isLoggingIn = state.uri.toString() == '/login';

      if (authState.isLoading) return null;

      if (!isLoggedIn) {
        return isLoggingIn ? null : '/login';
      }

      if (isLoggingIn) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainLayout(child: child),
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const DashboardPage(),
          ),
          GoRoute(
            path: '/seances',
            builder: (context, state) => const SeancesPage(),
            routes: [
              GoRoute(
                path: 'create',
                builder: (context, state) {
                  return const CreateSeancePage();
                },
              ),
              GoRoute(
                path: ':idSeance/attendance',
                builder: (context, state) {
                  final idSeance = state.pathParameters['idSeance']!;
                  return AttendancePage(idSeance: idSeance);
                },
              ),
            ]
          ),
          GoRoute(
            path: '/reports',
            builder: (context, state) => const ReportsPage(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfilePage(),
          ),
        ],
      )
    ],
  );
});
