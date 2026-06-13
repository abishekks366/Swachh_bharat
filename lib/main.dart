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
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await NotificationService().initialize();
  runApp(const SwachhBharatApp());
}

class SwachhBharatApp extends StatelessWidget {
  const SwachhBharatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BinProvider()),
      ],
      child: MaterialApp(
        title: 'Swachh Bharat',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        initialRoute: AppRoutes.splash,
        builder: (context, child) => InternetWrapper(child: child!), // ← ADD THIS
        routes: AppRoutes.routes,
      ),
    );
  }
}