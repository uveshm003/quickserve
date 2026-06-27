import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quick_serve_flutter/screens/profile_screen.dart';
import 'package:quick_serve_flutter/screens/bookings_screen.dart';
import 'package:quick_serve_flutter/screens/offers_screen.dart';
import 'package:quick_serve_flutter/screens/search_screen.dart';
import 'package:quick_serve_flutter/widgets/app_bottom_nav.dart';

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
  testWidgets('ProfileScreen: renders mock profile + bottom nav',
      (tester) async {
    await _pumpPastLoad(tester, const ProfileScreen());
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(find.text('aarav.sharma@example.com'), findsOneWidget);
    expect(find.byType(AppBottomNav), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
  });

  testWidgets('BookingsScreen: renders bookings with status chips',
      (tester) async {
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

  testWidgets('SearchScreen: shows initial hint, then results as you type',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SearchScreen()));
    // Initial state: prompt, no query yet.
    expect(find.text('Find a service'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'AC');
    await tester.pump(const Duration(milliseconds: 400)); // past 300ms mock
    await tester.pump();
    expect(find.text('AC Service & Repair'), findsOneWidget);
  });

  testWidgets('AppBottomNav: tapping a wired tab navigates to its route',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      initialRoute: '/start',
      routes: {
        // Stand-in "home" hosting the nav; isolated from real screens/network.
        '/start': (_) => const Scaffold(
              body: Center(child: Text('START')),
              bottomNavigationBar: AppBottomNav(currentIndex: 0),
            ),
        '/offers': (_) => const Scaffold(body: Center(child: Text('OFFERS PAGE'))),
      },
    ));

    expect(find.text('START'), findsOneWidget);

    // Tap the "Offers" tab (index 3) and confirm it lands on the route.
    await tester.tap(find.text('Offers'));
    await tester.pumpAndSettle();

    expect(find.text('OFFERS PAGE'), findsOneWidget);
    expect(find.text('START'), findsNothing); // pushReplacementNamed swapped it
  });
}
