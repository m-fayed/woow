import 'package:flutter/material.dart';
import 'package:flutter_shopppe/features/auth/presentation/pages/login_screen.dart';
import 'package:flutter_shopppe/features/auth/presentation/pages/register_screen.dart';
import 'package:flutter_shopppe/features/home/presentation/pages/splash_screen.dart';
import 'package:flutter_shopppe/features/home/presentation/pages/main_navigation_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const MainNavigationScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
