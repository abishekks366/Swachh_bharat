// Defines all named routes in the app.
// Add new screens here and reference them by their constant name.
import 'package:flutter/material.dart';
import '../../screens/splash/splash_screen.dart';
import '../../screens/login/login_screen.dart';
import '../../screens/dashboard/dashboard_screen.dart';

class AppRoutes {
  // Route name constants — use these instead of raw strings everywhere
  static const String splash    = '/';
  static const String login     = '/login';
  static const String dashboard = '/dashboard';

  // Map of route name → widget builder, consumed by MaterialApp
  static Map<String, WidgetBuilder> routes = {
    splash:    (_) => const SplashScreen(),
    login:     (_) => const LoginScreen(),
    dashboard: (_) => const DashboardScreen(),
  };
}
