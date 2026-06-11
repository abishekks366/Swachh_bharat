// Entry point of the Swachh Bharat Smart Bin Monitoring app.
// Initializes Firebase, local notifications, and registers global providers.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/routes/app_routes.dart';
import 'providers/bin_provider.dart';
import 'services/notification_service.dart';

void main() async {
  // Ensure Flutter engine is ready before calling native plugins
  WidgetsFlutterBinding.ensureInitialized();

  // Connect to Firebase project using platform-specific options
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Set up local notification channels before the UI is shown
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
        routes: AppRoutes.routes,
      ),
    );
  }
}
