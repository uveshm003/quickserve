import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:quick_serve_flutter/screens/home_shell.dart';
import 'package:quick_serve_flutter/screens/login_screen.dart';
import 'package:quick_serve_flutter/screens/saved_addresses_screen.dart';
import 'package:quick_serve_flutter/services/address_service.dart';
import 'package:quick_serve_flutter/services/cart_state_service.dart';

import '../support/sample_backend.dart';
import '../support/test_app.dart' show settle;
import 'quickserve_world.dart';
import 'ui_harness.dart' hide settle;

/// Things a hurried thumb or a bad connection does that once broke the app.
void main() {
  setUpAll(prepareQuickServe);
  late SampleBackend backend;

  Future<void> start(WidgetTester tester, Widget home, {bool cart = false}) async {
    backend = freshStart(cart: cart);
    const Look(phone).apply(tester);
    addTearDown(() => takeDown(tester));
    addTearDown(() => Look.reset(tester));
    await tester.pumpWidget(quickServe(home));
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder what, {int times = 1, Duration? apart}) async {
    await tester.ensureVisible(what);
    await tester.pump(const Duration(milliseconds: 300));
    final at = tester.getCenter(what);
    for (var i = 0; i < times; i++) {
      if (i > 0 && apart != null) await tester.pump(apart);
      await tester.tapAt(at);
    }
    await settle(tester);
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await settle(tester);
  }

  testWidgets('a double tap opens a page once', (tester) async {
    await start(tester, const HomeShell(), cart: true);
    await tap(tester, find.text('Search for a service'), times: 2);
    await back(tester);
    expect(find.text('Services'), findsOneWidget, reason: 'one Back should return to Home');
    await tap(tester, find.text('View cart'), times: 2);
    expect(find.text('Choose a time'), findsOneWidget);
    await tap(tester, find.text('Choose a time'), times: 2);
    await back(tester);
    expect(find.text('Choose a time'), findsOneWidget, reason: 'one Back should return to the cart');
    await back(tester);
    expect(find.text('Services'), findsOneWidget);
  });

  testWidgets('a double tap on Close leaves the page open', (tester) async {
    await start(tester, const HomeShell());
    await tap(tester, find.text('Room painting').hitTestable().evaluate().isEmpty ? find.text('Painting') : find.text('Room painting'));
    await tap(tester, find.text('Whole home deep cleaning'));
    await tap(tester, find.text('Close'), times: 2);
    expect(find.text('Room painting'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a double tap saves one address', (tester) async {
    await start(tester, const SavedAddressesScreen());
    final before = AddressService.all().length;
    await tap(tester, find.text('Add address'));
    for (final (i, text) in const ['4 Lake View', 'Koramangala', 'Bangalore', '560034'].indexed) {
      await tester.enterText(find.byType(TextFormField).at(i), text);
    }
    await tap(tester, find.text('Save address'), times: 2);
    expect(AddressService.all(), hasLength(before + 1));
    expect(find.text('Saved addresses'), findsOneWidget);
    AddressService.remove(AddressService.all().last.id);
  });

  testWidgets('a double tap on a dialog closes only the dialog', (tester) async {
    await start(tester, const HomeShell(), cart: true);
    await tap(tester, find.text('View cart'));
    await tap(tester, find.text('Remove').first, times: 2);
    await tap(tester, find.widgetWithText(FilledButton, 'Remove'), times: 2);
    expect(find.text('Cart'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(CartStateService.items, hasLength(1));
  });

  testWidgets('the code goes to the number on screen', (tester) async {
    await start(tester, const LoginScreen());
    final answer = Completer<http.Response>();
    String? asked;
    backend.overrides['/auth/request-otp'] = (request) {
      asked = request.body;
      return answer.future;
    };
    await tester.enterText(find.byType(TextField), '9876543210');
    await tester.tap(find.text('Send code'));
    await tester.pump(const Duration(milliseconds: 100));
    // Corrects a digit while the code is on its way.
    await tester.showKeyboard(find.byType(TextField));
    tester.testTextInput.updateEditingValue(const TextEditingValue(text: '9876543211', selection: TextSelection.collapsed(offset: 10)));
    await tester.pump();
    answer.complete(http.Response('{"success":true}', 200));
    await settle(tester);
    expect(asked, contains('9876543210'));
    expect(find.textContaining('+91 9876543210'), findsOneWidget);
  });

  for (final broken in [Payment.crashes, Payment.unknownAnswer]) {
    testWidgets('checkout can be used again when the payment page ${broken.name}', (tester) async {
      await start(tester, const HomeShell(), cart: true);
      payment = broken;
      await tap(tester, find.text('View cart'));
      await tap(tester, find.text('Choose a time'));
      await tester.tap(find.text('Pay and book'));
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Pay and book'), findsOneWidget, reason: 'the button should not spin for ever');
      payment = Payment.works;
      await settle(tester);
      await tester.tap(find.text('Pay and book'));
      await settle(tester);
      expect(find.text('See booking'), findsOneWidget);
      expect(backend.orders, hasLength(1), reason: 'the order that was not paid for is paid for, not placed again');
    });
  }

  testWidgets('being signed out by two requests opens one sign-in page', (tester) async {
    await start(tester, const HomeShell());
    for (final path in ['/homepage', '/menu', '/auth/refresh']) {
      backend.overrides[path] = (_) async {
        await Future<void>.delayed(Duration(milliseconds: path == '/homepage' ? 260 : 10));
        return http.Response('{}', 401);
      };
    }
    // Refreshes Home, and opens a menu while that is under way.
    await tester.fling(find.byType(Scrollable).hitTestable().first, const Offset(0, 500), 1500);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Painting'), warnIfMissed: false);
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (find.byType(LoginScreen).evaluate().isNotEmpty && find.text('99999').evaluate().isEmpty) {
        await tester.enterText(find.byType(TextField).last, '99999');
      }
    }
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('99999'), findsOneWidget, reason: 'what was typed should still be there');
  });
}
