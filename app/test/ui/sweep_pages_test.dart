import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:quick_serve_flutter/models/booking_models.dart';
import 'package:quick_serve_flutter/screens/help_support_screen.dart';
import 'package:quick_serve_flutter/screens/home_shell.dart';
import 'package:quick_serve_flutter/screens/location_picker_screen.dart';
import 'package:quick_serve_flutter/screens/login_screen.dart';
import 'package:quick_serve_flutter/screens/offers_screen.dart';
import 'package:quick_serve_flutter/screens/onboarding_screen.dart';
import 'package:quick_serve_flutter/screens/order_placed_screen.dart';
import 'package:quick_serve_flutter/screens/payment_methods_screen.dart';
import 'package:quick_serve_flutter/screens/saved_addresses_screen.dart';
import 'package:quick_serve_flutter/screens/search_screen.dart';

import 'quickserve_world.dart';
import 'sweep_support.dart';

/// The pages outside ordering, at every size and text scale. See [inspect] in
/// ui_harness.dart for what counts as a fault.
void main() {
  setUpAll(prepareQuickServe);

  pages('tabs', [
    for (final (i, name) in const ['home', 'bookings', 'account'].indexed) (name, HomeShell(initialIndex: i), toTop),
    ('home end', const HomeShell(), toEnd()),
  ]);
  pages('tabs with a cart', [('home', const HomeShell(), toTop)], cart: true);

  pages('start', [
    ('onboarding', const OnboardingScreen(), null),
    ('onboarding end', const OnboardingScreen(), toEnd()),
    ('sign in', const LoginScreen(), null),
    ('sign in too short', const LoginScreen(), press(['Send code'])),
    ('code', const LoginScreen(), _askForCode),
    (
      'wrong code',
      const LoginScreen(),
      (tester) async {
        await _askForCode(tester);
        await tester.enterText(find.byType(TextField), '000000');
        await press(['Sign in'])(tester);
      },
    ),
  ]);

  pages('account', [
    ('area', const LocationPickerScreen(), toTop),
    ('addresses', const SavedAddressesScreen(), toTop),
    ('payment methods', const PaymentMethodsScreen(), toTop),
    ('offers', const OffersScreen(), toTop),
    ('help', const HelpSupportScreen(), toTop),
    ('help answer', const HelpSupportScreen(), press(['When do I pay?'])),
    ('help copied', const HelpSupportScreen(), press(['+91 80 4718 0000'])),
  ]);

  pages('search', [
    ('empty', const SearchScreen(), null),
    ('found', const SearchScreen(), _type('ac')),
    ('nothing', const SearchScreen(), _type('a very long thing nobody offers')),
  ]);

  const booking = Booking(
    id: '4d1c6f0e-8a57-4f55-9d0e-0a4c2f6f1b11',
    serviceName: 'Whole home deep cleaning and 2 more',
    status: BookingStatus.confirmed,
    scheduledTime: '2026-12-30T16:15:00',
    itemCount: 3,
    finalAmount: 123456,
    paymentMethod: 'COD',
  );
  pages('booked', [
    ('cash', const OrderPlacedScreen(booking: booking, payOnVisit: true), null),
    ('cash end', const OrderPlacedScreen(booking: booking, payOnVisit: true), toEnd()),
    ('online', const OrderPlacedScreen(booking: booking, payOnVisit: false), null),
  ]);

  pages(
    'server down',
    [
      ('home', const HomeShell(), toTop),
      ('menu', const HomeShell(), push('/menu', {'id': 'x', 'name': 'Refrigerator and washing machine repair'})),
    ],
    server: (backend) {
      for (final path in ['/homepage', '/menu']) {
        backend.overrides[path] = (_) async => http.Response('<html>Bad gateway</html>', 502);
      }
    },
  );
}

/// Waits for the page's data.
Future<void> toTop(WidgetTester tester) => press(const [])(tester);

Future<void> _askForCode(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField), '9876543210');
  await press(['Send code'])(tester);
}

Steps _type(String text) => (tester) async {
  await tester.enterText(find.byType(TextField), text);
  await toTop(tester);
};
