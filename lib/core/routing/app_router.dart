import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:eagle_crm/features/auth/presentation/views/login_view.dart';
import 'package:eagle_crm/features/dashboard/presentation/views/dashboard_view.dart';

class AppRouter {
  late final GoRouter router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginView(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardView(),
      ),
      GoRoute(
        path: '/',
        redirect: (context, state) => '/login',
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Error: ${state.error}')),
    ),
  );
}
