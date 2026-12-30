import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:quick_serve_flutter/core/utils/format_utils.dart';
import 'package:quick_serve_flutter/screens/home_shell.dart';
import 'package:quick_serve_flutter/screens/login_screen.dart';
import 'package:quick_serve_flutter/services/auth_service.dart';
import 'package:quick_serve_flutter/services/cart_state_service.dart';

import 'support/sample_backend.dart';
import 'support/test_app.dart';

const _razorpay = MethodChannel('razorpay_flutter');

/// Answers the Razorpay sheet. Each call takes the next of [answers].
List<Map<Object?, Object?>> _mockRazorpay(WidgetTester tester, List<Map<String, Object?>> answers) {
  final opened = <Map<Object?, Object?>>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_razorpay, (call) async {
    if (call.method != 'open') return null;
    opened.add(call.arguments as Map<Object?, Object?>);
    return answers.removeAt(0);
  });
  addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_razorpay, null));
  return opened;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester);
}

/// From Home to a cart holding a 2 BHK cleaning.
Future<void> _toCart(WidgetTester tester) async {
  await open(tester, const HomeShell());
  await _tap(tester, find.text('Cleaning'));
  await _tap(tester, find.text('Home cleaning'));
  await _tap(tester, find.text('Add').at(1));
  await _tap(tester, find.text('View cart'));
}

Future<void> _toCheckout(WidgetTester tester) async {
  await _toCart(tester);
  await _tap(tester, find.text('Choose a time'));
}

void main() {
  late SampleBackend backend;
  setUpAll(loadAppFonts);
  setUp(() => backend = resetApp());

  testWidgets('cash: books, empties the cart and shows up in Bookings', (tester) async {
    await _toCheckout(tester);
    await _tap(tester, find.text('Pay after the visit'));
    await _tap(tester, find.text('Place order'));

    expect(find.text('Booked. Your visit is on'), findsOneWidget);
    expect(find.text('QS-1043'), findsOneWidget);
    expect(CartStateService.hasItems(), isFalse);
    expect(backend.orders.single['paymentMethod'], 'COD');
    expect(backend.orders.single['finalAmount'], 2359);

    await _tap(tester, find.text('Done'));
    expect(find.text('Services'), findsOneWidget);
    await _tap(tester, find.text('Bookings'));
    expect(find.text('Whole home deep cleaning'), findsWidgets);
    expect(find.text('₹2,359'), findsOneWidget);
  });

  testWidgets('online: a cancelled payment is retried on the same order', (tester) async {
    final opened = _mockRazorpay(tester, [
      {
        'type': 1,
        'data': {'code': 2, 'message': 'cancelled', 'responseBody': null},
      },
      {
        'type': 0,
        'data': {'razorpay_payment_id': 'pay_1', 'razorpay_order_id': 'order_1', 'razorpay_signature': 's'},
      },
    ]);
    await _toCheckout(tester);
    await _tap(tester, find.text('Pay and book'));
    expect(find.text('Payment cancelled'), findsOneWidget);
    expect(CartStateService.hasItems(), isTrue);

    await _tap(tester, find.text('Pay and book'));
    expect(find.text('Booked. Your visit is on'), findsOneWidget);
    expect(backend.orders, hasLength(1));
    expect(opened, hasLength(2));
    expect(opened.last['order_id'], 'order_1');
    expect(opened.last['amount'], 235900);
  });

  testWidgets('tapping twice places one order', (tester) async {
    final gate = Completer<void>();
    var calls = 0;
    backend.overrides['/orders/place'] = (request) async {
      calls++;
      await gate.future;
      return http.Response(jsonEncode({'orderId': 'QS-1', 'finalAmount': 2359, 'paymentRequired': false}), 200);
    };
    await _toCheckout(tester);
    await _tap(tester, find.text('Pay after the visit'));
    final button = find.text('Place order');
    await tester.tap(button);
    await tester.tap(button, warnIfMissed: false);
    await settle(tester);
    gate.complete();
    await settle(tester);
    expect(calls, 1);
    expect(find.text('Booked. Your visit is on'), findsOneWidget);
  });

  testWidgets('a failed order keeps the cart and can be tried again', (tester) async {
    backend.overrides['/orders/place'] = (_) async => http.Response(jsonEncode({'success': false, 'message': 'No one is free then'}), 409);
    await _toCheckout(tester);
    await _tap(tester, find.text('Pay after the visit'));
    await _tap(tester, find.text('Place order'));
    expect(find.text('No one is free then'), findsOneWidget);
    expect(CartStateService.hasItems(), isTrue);

    backend.overrides.clear();
    await _tap(tester, find.text('Place order'));
    expect(find.text('Booked. Your visit is on'), findsOneWidget);
  });

  testWidgets('cart: a burst of taps is priced once, and paying waits for the price', (tester) async {
    await _toCart(tester);
    final before = backend.requests.length;
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byTooltip('One more Whole home deep cleaning, 2 BHK'));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('4'), findsOneWidget);
    expect(find.text('Choose a time'), findsNothing);
    await settle(tester);
    expect(backend.requests.length - before, 1);
    expect(find.text('Choose a time'), findsOneWidget);
    expect(find.text('₹9,435'), findsNWidgets(2));
  });

  testWidgets('cart: a failed price keeps the items and blocks paying', (tester) async {
    await _toCart(tester);
    backend.overrides['/cart/validate'] = (_) async => throw http.ClientException('offline');
    await tester.tap(find.byTooltip('One more Whole home deep cleaning, 2 BHK'));
    await settle(tester);
    expect(find.textContaining('The total is out of date.'), findsOneWidget);
    expect(find.text('Whole home deep cleaning'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.ancestor(of: find.text('Choose a time'), matching: find.byType(FilledButton))).onPressed, isNull);

    backend.overrides.clear();
    await _tap(tester, find.text('Try again'));
    expect(find.textContaining('The total is out of date.'), findsNothing);
  });

  testWidgets('cart: taking the last one out leaves an empty cart', (tester) async {
    await _toCart(tester);
    await tester.tap(find.byTooltip('One less Whole home deep cleaning, 2 BHK'));
    await settle(tester);
    expect(find.text('Your cart is empty'), findsOneWidget);
    await _tap(tester, find.text('Find a service'));
    expect(find.text('View cart'), findsNothing);
  });

  testWidgets('a second category asks before emptying the cart', (tester) async {
    await _toCart(tester);
    await tester.pageBack();
    await settle(tester);
    await tester.pageBack();
    await settle(tester);
    await _tap(tester, find.text('Cleaning'));
    await _tap(tester, find.text('Bathroom cleaning'));
    await _tap(tester, find.text('Add').first);
    expect(find.text('Start a new cart?'), findsOneWidget);
    await _tap(tester, find.text('Start new cart'));
    expect(CartStateService.items.single.extraId, 'p1');
    expect(CartStateService.currentSubcategoryId, 'bathroom-cleaning');
  });

  testWidgets('menu: Add becomes a stepper, and the last one out puts Add back', (tester) async {
    await open(tester, const HomeShell());
    await _tap(tester, find.text('Cleaning'));
    await _tap(tester, find.text('Home cleaning'));
    expect(find.text('Add'), findsNWidgets(4));
    await _tap(tester, find.text('Add').first);
    await _tap(tester, find.byTooltip('One more Whole home deep cleaning, 1 BHK'));
    expect(find.text('2 services, before tax'), findsOneWidget);
    expect(find.text('₹2,998'), findsOneWidget);
    await _tap(tester, find.byTooltip('One less Whole home deep cleaning, 1 BHK'));
    await _tap(tester, find.byTooltip('One less Whole home deep cleaning, 1 BHK'));
    expect(find.text('Add'), findsNWidgets(4));
    expect(find.text('View cart'), findsNothing);
  });

  testWidgets('the cart can be reached from Home', (tester) async {
    await _toCart(tester);
    await tester.pageBack();
    await settle(tester);
    await tester.pageBack();
    await settle(tester);
    expect(find.text('Services'), findsOneWidget);
    await _tap(tester, find.text('View cart'));
    expect(find.text('Choose a time'), findsOneWidget);
  });

  testWidgets('checkout: the day and hour on the page are the ones ordered', (tester) async {
    await _toCheckout(tester);
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day + 2);
    await _tap(tester, find.bySemanticsLabel(formatDay(day)));
    await _tap(tester, find.bySemanticsLabel('5:00 PM'));
    final visit = DateTime(day.year, day.month, day.day, 17);
    expect(find.text(formatVisit(visit)), findsOneWidget);
    await _tap(tester, find.text('Pay after the visit'));
    await _tap(tester, find.text('Place order'));
    expect(DateTime.parse(backend.orders.single['scheduledTime'] as String).toLocal(), visit);
    expect(find.text(formatDay(visit)), findsOneWidget);
  });

  testWidgets('See booking opens the Bookings tab', (tester) async {
    await _toCheckout(tester);
    await _tap(tester, find.text('Pay after the visit'));
    await _tap(tester, find.text('Place order'));
    await _tap(tester, find.text('See booking'));
    expect(find.text('Coming up').evaluate().length + find.text('Today').evaluate().length, greaterThan(0));
    expect(find.text('Whole home deep cleaning'), findsOneWidget);
  });

  testWidgets('leaving a page while it loads does not crash', (tester) async {
    final gate = Completer<void>();
    backend.overrides['/menu'] = (_) async {
      await gate.future;
      return http.Response('{}', 500);
    };
    await open(tester, const HomeShell());
    await _tap(tester, find.text('Cleaning'));
    await _tap(tester, find.text('Home cleaning'));
    await tester.pageBack();
    await settle(tester);
    gate.complete();
    await settle(tester);
    expect(find.text('Services'), findsOneWidget);
  });

  testWidgets('an expired session goes to the login page', (tester) async {
    backend.overrides['/homepage'] = (_) async => http.Response('', 401);
    backend.overrides['/auth/refresh'] = (_) async => http.Response('', 401);
    await open(tester, const HomeShell());
    expect(find.text('Sign in'), findsOneWidget);
    expect(await AuthService.isLoggedIn(), isFalse);
  });

  testWidgets('login: checks the number, reports a wrong code, then signs in', (tester) async {
    await AuthService.clearTokens();
    await open(tester, const LoginScreen());
    await tester.enterText(find.byType(TextField), '98765');
    await _tap(tester, find.text('Send code'));
    expect(find.text('Enter all 10 digits of your mobile number'), findsOneWidget);
    expect(backend.requests, isEmpty);

    await tester.enterText(find.byType(TextField), '+91 98765 43210');
    await _tap(tester, find.text('Send code'));
    expect(find.text('Enter the code'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '000000');
    await _tap(tester, find.widgetWithText(FilledButton, 'Sign in'));
    expect(find.text('Invalid OTP'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '123456');
    await _tap(tester, find.widgetWithText(FilledButton, 'Sign in'));
    expect(find.text('Services'), findsOneWidget);
  });
}
