import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:eagle_crm/features/auth/presentation/bloc/auth_bloc.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    // Trigger auth check as soon as splash is shown
    context.read<AuthBloc>().add(AuthCheckRequested());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // Small delay to ensure splash is visible for at least a second
        Future.delayed(const Duration(seconds: 1), () {
          if (!mounted) return;
          if (state is Authenticated) {
            if (context.mounted) context.go('/dashboard');
          } else if (state is Unauthenticated || state is AuthFailure) {
            if (context.mounted) context.go('/login');
          }
        });
      },
      child: const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Use a placeholder for the logo
              Icon(Icons.business_center, size: 80, color: Colors.blue),
              SizedBox(height: 24),
              Text(
                'Eagle CRM',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              SizedBox(height: 16),
              CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}
