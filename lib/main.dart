// Entry point of the Swachh Bharat Smart Bin Monitoring app.
// Initializes Firebase, local notifications, and registers global providers.
// Also wraps the entire app in InternetWrapper so the no-internet overlay
// is available on every screen without any per-screen setup.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/routes/app_routes.dart';
import 'providers/bin_provider.dart';
import 'services/notification_service.dart';
import 'widgets/internet_wrapper.dart';

void main() async {
  // Ensure Flutter engine is ready before calling any native plugin
  WidgetsFlutterBinding.ensureInitialized();

  // Connect to Firebase using the platform-specific config in firebase_options.dart
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Set up Android notification channels before the UI is shown
  await NotificationService().initialize();

  runApp(const SwachhBharatApp());
}

class SwachhBharatApp extends StatelessWidget {
  const SwachhBharatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // BinProvider is the single source of truth for all bin data
        ChangeNotifierProvider(create: (_) => BinProvider()),
      ],
      child: MaterialApp(
        title: 'Swachh Bharat',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        // App always starts in dark mode
        themeMode: ThemeMode.dark,
        initialRoute: AppRoutes.splash,
        // builder wraps every route's child with InternetWrapper.
        // This means the no-internet overlay appears on top of ALL screens
        // (splash, login, dashboard, etc.) without touching each screen file.
        builder: (context, child) => InternetWrapper(child: child!),
        routes: AppRoutes.routes,
      ),
    );
  }
}
