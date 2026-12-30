import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quick_serve_flutter/screens/profile_screen.dart';
import 'package:quick_serve_flutter/screens/bookings_screen.dart';
import 'package:quick_serve_flutter/screens/offers_screen.dart';
import 'package:quick_serve_flutter/screens/search_screen.dart';
import 'package:quick_serve_flutter/screens/home_shell.dart';
import 'package:quick_serve_flutter/widgets/app_bottom_nav.dart';

import 'support/test_app.dart';

/// Pumps a screen, asserts the loading spinner, then advances past the mock
/// service delay (avoiding pumpAndSettle, which never settles while the
/// spinner animates).
Future<void> _pumpPastLoad(WidgetTester tester, Widget screen) async {
  await tester.pumpWidget(MaterialApp(home: screen));
  expect(find.byType(CircularProgressIndicator), findsOneWidget);
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
}

void main() {
  setUp(resetApp);

  testWidgets('ProfileScreen: renders mock profile + bottom nav', (tester) async {
    await _pumpPastLoad(tester, const ProfileScreen());
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(find.text('aarav.sharma@example.com'), findsOneWidget);
    expect(find.byType(AppBottomNav), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
  });

  testWidgets('BookingsScreen: renders bookings with status chips', (tester) async {
    await _pumpPastLoad(tester, const BookingsScreen());
    expect(find.text('Deep Home Cleaning'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.byType(AppBottomNav), findsOneWidget);
  });

  testWidgets('OffersScreen: renders offers with codes', (tester) async {
    await _pumpPastLoad(tester, const OffersScreen());
    expect(find.text('Welcome offer'), findsOneWidget);
    expect(find.text('WELCOME20'), findsOneWidget);
    expect(find.byType(AppBottomNav), findsOneWidget);
  });

  testWidgets('SearchScreen: shows initial hint, then results as you type', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SearchScreen()));
    // Initial state: prompt, no query yet.
    expect(find.text('Find a service'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'AC');
    await tester.pump(const Duration(milliseconds: 400)); // past the debounce
    await tester.pump();
    expect(find.text('AC service and repair'), findsOneWidget);
  });

  testWidgets('AppBottomNav: tapping a wired tab navigates to its route', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        initialRoute: '/start',
        routes: {
          // Stand-in "home" hosting the nav; isolated from real screens/network.
          '/start': (_) => const Scaffold(
            body: Center(child: Text('START')),
            bottomNavigationBar: AppBottomNav(currentIndex: 0),
          ),
          '/offers': (_) => const Scaffold(body: Center(child: Text('OFFERS PAGE'))),
        },
      ),
    );

    expect(find.text('START'), findsOneWidget);

    // Tap the "Offers" tab (index 3) and confirm it lands on the route.
    await tester.tap(find.text('Offers'));
    await tester.pumpAndSettle();

    expect(find.text('OFFERS PAGE'), findsOneWidget);
    expect(find.text('START'), findsNothing); // pushReplacementNamed swapped it
  });

  testWidgets('AppBottomNav: inside ShellScope, tap calls onSelect (no route)', (tester) async {
    int? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: ShellScope(
          onSelect: (i) => selected = i,
          child: const Scaffold(
            body: Center(child: Text('SHELL')),
            bottomNavigationBar: AppBottomNav(currentIndex: 0),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Offers'));
    await tester.pump();

    expect(selected, 3); // shell tab switched, not navigated
    expect(find.text('SHELL'), findsOneWidget); // no route change
  });

  testWidgets('HomeShell: switches tabs via IndexedStack (state preserved)', (tester) async {
    // Seed a token so the Home tab doesn't bounce to /login on a null token;
    // the test network stub returns 400 so Home lands on its error state.
    FlutterSecureStorage.setMockInitialValues({'access_token': 'x'});

    await tester.pumpWidget(const MaterialApp(home: HomeShell()));
    await tester.pump(const Duration(milliseconds: 600)); // settle initial loads

    // Switch to Profile tab — IndexedStack swaps to the (already-built) screen.
    await tester.tap(find.text('Profile'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Aarav Sharma'), findsOneWidget);

    // Switch to Offers — its content shows; Profile state stays alive off-stage.
    await tester.tap(find.text('Offers'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Welcome offer'), findsOneWidget);
  });
}
