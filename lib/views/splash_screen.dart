import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../services/auth_service.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Dodaj opóźnienie, aby pokazać SplashScreen przez chwilę
    Future.delayed(const Duration(seconds: 2), () {
      _checkAuthState();
    });
  }

  Future<void> _checkAuthState() async {
    final authService = ref.read(authServiceProvider);
    final user = await authService.getCurrentUser();

    if (mounted) {
      if (user != null) {
        context.go('/home');
      } else {
        context.go('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo lub branding aplikacji
            Image.asset('assets/logo.png', height: 120), // dodaj swoje logo
            // lub użyj tekstu, jeśli nie masz jeszcze logo
            // Text('TaskerAI', style: Theme.of(context).textTheme.headline4),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}