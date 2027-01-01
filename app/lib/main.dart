import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'screens/bookings_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'screens/menu_screen.dart';
import 'screens/offers_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/search_screen.dart';
import 'services/auth_service.dart';
import 'services/location_service.dart';
import 'widgets/quickserve_logo.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait — the app is designed portrait-only.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);

  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Anek Latin'], await rootBundle.loadString('assets/fonts/AnekLatin-OFL.txt'));
  });

  // Hydrate the user's selected service location before the first fetch.
  await LocationService.load();

  // Booking does not depend on Firebase, so a failure here must not keep the app from opening.
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform).timeout(const Duration(seconds: 5));
  } catch (e) {
    debugPrint('Firebase is not available: $e');
  }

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
      home: const SplashScreen(),
      routes: appRoutes,
      builder: buildAppFrame,
    );
  }
}

/// Around every page.
Widget buildAppFrame(BuildContext context, Widget? child) {
  // In half of a split screen, the largest text would leave no room between the top and the dock.
  final short = MediaQuery.sizeOf(context).height < 400;
  // Dark status bar icons for pages without an app bar. The app bar sets its own.
  return AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.dark,
    child: MediaQuery.withClampedTextScaling(maxScaleFactor: short ? 1.3 : double.infinity, child: child!),
  );
}

final Map<String, WidgetBuilder> appRoutes = {
  '/onboarding': (_) => const OnboardingScreen(),
  '/login': (_) => const LoginScreen(),
  // The argument is the tab to open on.
  '/home': (context) => HomeShell(
    initialIndex: switch (ModalRoute.of(context)?.settings.arguments) {
      final int tab => tab,
      _ => 0,
    },
  ),
  '/menu': (_) => const MenuScreen(),
  '/cart': (_) => const CartScreen(),
  '/profile': (_) => const ProfileScreen(),
  '/bookings': (_) => const BookingsScreen(),
  '/search': (_) => const SearchScreen(),
  '/offers': (_) => const OffersScreen(),
};

/// Decides where to start: onboarding, login or home.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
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
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: AppColors.petrol,
    body: AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Center(child: QuickServeLogo(size: 96)),
    ),
  );
}
