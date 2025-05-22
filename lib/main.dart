import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tasker_ai/services/notification_service.dart';
import 'package:tasker_ai/services/auth_service.dart';
import 'package:tasker_ai/views/home/main_navigation_screen.dart';
import 'package:tasker_ai/views/loginView/login_screen.dart';
import 'package:tasker_ai/views/loginView/register_screen.dart';
import 'package:tasker_ai/views/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize notification service
  await NotificationService().init();

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

// Router to handle authentication
final routerProvider = Provider<GoRouter>((ref) {
  final asyncUser = ref.watch(currentUserProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      if (asyncUser.isLoading) return null;

      final isLoggedIn = asyncUser.valueOrNull != null;
      final isLoggingIn = state.path == '/login' || state.path == '/register';

      // if is not logged and not on login or register page, redirect to login
      //TEN WARUNEK GENEROWAŁ BŁĄD, brak MOŻlIWOŚĆ OTWARCIA /REGISTER ROUTE
      // if (!isLoggedIn && !isLoggingIn) {
      //   return '/login';
      // }

      // if is logged and on login or register page, redirect to home
      if (isLoggedIn && isLoggingIn) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const MainNavigationScreen(),
      ),
    ]
  );
});

class MyApp extends ConsumerWidget {
  const MyApp({Key? key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Tasker AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.white70),
        useMaterial3: true,
      ),
      routerConfig: router,
    );
  }
}