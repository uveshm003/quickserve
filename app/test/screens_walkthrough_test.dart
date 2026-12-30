import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:quick_serve_flutter/main.dart';
import 'package:quick_serve_flutter/models/booking_models.dart';
import 'package:quick_serve_flutter/models/menu_models.dart';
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
import 'package:quick_serve_flutter/services/cart_state_service.dart';
import 'package:quick_serve_flutter/widgets/menu/offering_detail_sheet.dart';

import 'support/sample_backend.dart';
import 'support/test_app.dart';

/// Opens every screen at the sizes and text scales people use. A layout that overflows, or any
/// exception, fails the test by itself.
const _setups = <(String, Size, double)>[
  ('small phone', Size(320, 568), 1),
  ('phone', Size(390, 844), 1),
  ('phone, large text', Size(390, 844), 1.6),
  ('small phone, largest text', Size(320, 568), 2),
  ('tablet', Size(800, 1280), 1),
];

void _fillCart() {
  CartStateService.addItem(
    MenuOffering(
      id: 'm1',
      name: 'Whole home deep cleaning',
      description: '',
      imageUrl: '',
      rating: 4.8,
      bookingCount: 0,
      bookingLabel: '',
      extras: const [],
      offeringContent: OfferingContent(sections: const []),
    ),
    ExtraOption(label: '2 BHK', priceId: 'p2', price: 1999, duration: 240),
    'home-cleaning',
  );
}

/// Pushes a route from a blank page, as the app does.
class _Opener extends StatelessWidget {
  final String route;
  final Object? arguments;
  const _Opener(this.route, [this.arguments]);

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(
        onPressed: () => Navigator.pushNamed(context, route, arguments: arguments),
        child: const Text('Go'),
      ),
    ),
  );
}

Future<void> _scrollThrough(WidgetTester tester) async {
  final list = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).hitTestable();
  if (list.evaluate().isEmpty) return;
  for (var i = 0; i < 4; i++) {
    await tester.drag(list.first, const Offset(0, -500), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  late SampleBackend backend;
  setUpAll(loadAppFonts);
  setUp(() => backend = resetApp());

  for (final (name, size, scale) in _setups) {
    group(name, () {
      Future<void> show(WidgetTester tester, Widget screen) => open(tester, screen, size: size, textScale: scale);

      testWidgets('tabs', (tester) async {
        for (var i = 0; i < 3; i++) {
          await show(tester, HomeShell(key: ValueKey(i), initialIndex: i));
          await _scrollThrough(tester);
        }
      });

      testWidgets('start, account and help pages', (tester) async {
        const pages = [
          OnboardingScreen(),
          LoginScreen(),
          LocationPickerScreen(),
          SavedAddressesScreen(),
          PaymentMethodsScreen(),
          HelpSupportScreen(),
          OffersScreen(),
          SearchScreen(),
          OrderPlacedScreen(
            payOnVisit: true,
            booking: Booking(
              id: '4d1c6f0e-8a57-4f55-9d0e-0a4c2f6f1b11',
              serviceName: 'Whole home deep cleaning and 2 more',
              status: BookingStatus.confirmed,
              scheduledTime: '2026-12-30T16:15:00',
              itemCount: 3,
              finalAmount: 123456,
              paymentMethod: 'COD',
            ),
          ),
        ];
        for (final page in pages) {
          await show(tester, page);
          await _scrollThrough(tester);
        }
      });

      testWidgets('menu and details', (tester) async {
        await show(tester, const _Opener('/menu', {'id': 'home-cleaning', 'name': 'Home cleaning'}));
        await tester.tap(find.text('Go'));
        await settle(tester);
        await tester.tap(find.text('Whole home deep cleaning'));
        await settle(tester);
        expect(find.byType(OfferingDetailSheet), findsOneWidget);
        await _scrollThrough(tester);
        final add = find.descendant(of: find.byType(OfferingDetailSheet), matching: find.text('Add'));
        await settle(tester); // the sheet is still coasting
        await tester.ensureVisible(add.first);
        await tester.pump();
        await tester.tap(add.first);
        await settle(tester);
        expect(CartStateService.itemCount(), 1);
        await tester.tap(find.text('Close'));
        await settle(tester);
        expect(find.text('View cart'), findsOneWidget);
        await _scrollThrough(tester);
      });

      testWidgets('cart and checkout', (tester) async {
        _fillCart();
        await show(tester, const _Opener('/cart'));
        await tester.tap(find.text('Go'));
        await settle(tester);
        await _scrollThrough(tester);
        await tester.tap(find.text('Choose a time'));
        await settle(tester);
        await _scrollThrough(tester);
        expect(find.text('Book your visit'), findsOneWidget);
      });

      testWidgets('category sheet and add-address sheet', (tester) async {
        await show(tester, const HomeShell());
        await tester.scrollUntilVisible(find.text('Cleaning'), 200, scrollable: find.byType(Scrollable).first);
        await tester.ensureVisible(find.text('Cleaning'));
        await tester.pump();
        await tester.tap(find.text('Cleaning'));
        await settle(tester);
        expect(find.text('Bathroom cleaning'), findsOneWidget);

        await show(tester, const SavedAddressesScreen(key: ValueKey('addresses')));
        await tester.tap(find.text('Add address').last);
        await settle(tester);
        await tester.ensureVisible(find.text('Save address'));
        await tester.tap(find.text('Save address'));
        await settle(tester);
        expect(find.text('Enter the 6-digit pincode'), findsOneWidget);
      });

      testWidgets('empty and failed pages', (tester) async {
        await show(tester, const _Opener('/cart'));
        await tester.tap(find.text('Go'));
        await settle(tester);
        expect(find.text('Your cart is empty'), findsOneWidget);

        for (final path in ['/homepage', '/menu']) {
          backend.overrides[path] = (_) async => http.Response('<html>Bad gateway</html>', 502);
        }
        await show(tester, const HomeShell(key: ValueKey('failed')));
        expect(find.text('This did not load'), findsOneWidget);
        await show(tester, const _Opener('/menu', {'id': 'x', 'name': 'A very long name for a service that will not load'}));
        await tester.tap(find.text('Go'));
        await settle(tester);
        expect(find.text('This did not load'), findsOneWidget);
      });
    });
  }

  testWidgets('starts on home when signed in', (tester) async {
    await tester.pumpWidget(const MyApp());
    await settle(tester);
    expect(find.text('Services'), findsOneWidget);
  });

  testWidgets('a message on one tab does not break opening a page', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await open(tester, const HomeShell());
    await tester.scrollUntilVisible(find.text('Copy'), 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.text('Copy'));
    await tester.pump();
    await tester.tap(find.text('Copy'));
    await settle(tester);
    expect(find.text('WELCOME20 copied'), findsOneWidget);
    await tester.tap(find.text('Account'));
    await settle(tester);
    await tester.tap(find.text('Help'));
    await settle(tester);
    expect(find.text('Contact us'), findsOneWidget);
  });

  testWidgets('a menu opened without arguments says so instead of crashing', (tester) async {
    await open(tester, const _Opener('/menu'));
    await tester.tap(find.text('Go'));
    await settle(tester);
    expect(find.text('This service is not available right now.'), findsOneWidget);
  });

  testWidgets('search opens the service that was tapped', (tester) async {
    await open(tester, const SearchScreen());
    await tester.enterText(find.byType(TextField), 'ac');
    await settle(tester);
    await tester.tap(find.text('AC service'));
    await settle(tester);
    expect(backend.requests.last, 'GET /menu');
  });
}
