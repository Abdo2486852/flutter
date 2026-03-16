import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'providers/profile_provider.dart';

// ── All screens ───────────────────────────────────────────────────
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/upload_screen.dart';
import 'screens/wardrobe_screen.dart';
import 'screens/outfit_screen.dart';
import 'screens/profile_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor:          Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness:     Brightness.light,
    ),
  );

  runApp(const AIOutfitAdvisorApp());
}

class AIOutfitAdvisorApp extends StatelessWidget {
  const AIOutfitAdvisorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProfileProvider(),
      child: MaterialApp(
        title:                      'AI Outfit Advisor',
        debugShowCheckedModeBanner: false,
        theme:                      AppTheme.lightTheme,
        themeMode:                  ThemeMode.light,
        initialRoute:               AppRoutes.splash,
        routes: {
          AppRoutes.splash:   (_) => const SplashScreen(),
          AppRoutes.login:    (_) => const LoginScreen(),
          AppRoutes.home:     (_) => const HomeScreen(),
          AppRoutes.upload:   (_) => const UploadScreen(),
          AppRoutes.wardrobe: (_) => const WardrobeScreen(),
          AppRoutes.outfit:   (_) => const OutfitScreen(),
          AppRoutes.profile:  (_) => const ProfileScreen(),
        },
      ),
    );
  }
}

/// Central route-name registry — no magic strings anywhere.
class AppRoutes {
  AppRoutes._();
  static const String splash   = '/';
  static const String login    = '/login';
  static const String home     = '/home';
  static const String upload   = '/upload';
  static const String wardrobe = '/wardrobe';
  static const String outfit   = '/outfit';
  static const String profile  = '/profile';
}
