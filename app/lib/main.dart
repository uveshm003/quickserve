import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

import 'core/theme/app_theme.dart';
import 'widgets/quickserve_logo.dart';
import 'screens/cart_screen.dart';
import 'screens/login_screen.dart';
import 'screens/menu_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/bookings_screen.dart';
import 'screens/search_screen.dart';
import 'screens/offers_screen.dart';
import 'screens/home_shell.dart';
import 'services/auth_service.dart';
import 'services/location_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait — the app is designed portrait-only.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Hydrate the user's selected service location before the first fetch.
  await LocationService.load();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QuickServe',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const _SplashDecider(),
      routes: {
        '/onboarding': (ctx) => const OnboardingScreen(),
        '/login': (ctx) => const LoginScreen(),
        '/home': (ctx) => const HomeShell(),
        '/menu': (ctx) => const MenuScreen(),
        '/cart': (ctx) => const CartScreen(),
        '/profile': (ctx) => const ProfileScreen(),
        '/bookings': (ctx) => const BookingsScreen(),
        '/search': (ctx) => const SearchScreen(),
        '/offers': (ctx) => const OffersScreen(),
      },
    );
  }
}

class _SplashDecider extends StatefulWidget {
  const _SplashDecider();

  @override
  State<_SplashDecider> createState() =>
      _SplashDeciderState();
}

class _SplashDeciderState
    extends State<_SplashDecider> {

  @override
  void initState() {
    super.initState();
    _decide();
  }

  Future<void> _decide() async {
    String route;
    try {
      final seenOnboarding = await AuthService.hasSeenOnboarding();
      if (!seenOnboarding) {
        route = '/onboarding';
      } else {
        route = await AuthService.isLoggedIn() ? '/home' : '/login';
      }
    } catch (_) {
      // Secure-storage read failed — fall back to login rather than hang.
      route = '/login';
    }

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.pine600, AppColors.pine500, AppColors.pine700],
            stops: [0.0, 0.46, 1.0],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: 0.16)),
                ),
                child: const QuickServeLogo(
                    size: 56, variant: QuickServeLogoVariant.light),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('QuickServe',
                  style: AppText.h1.copyWith(color: Colors.white)),
              const SizedBox(height: AppSpacing.xs),
              Text('Your home, handled.',
                  style: AppText.bodyMuted.copyWith(color: AppColors.pine100)),
            ],
          ),
        ),
      ),
    );
  }
}