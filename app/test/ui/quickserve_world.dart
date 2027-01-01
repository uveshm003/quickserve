import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:quick_serve_flutter/core/theme/app_theme.dart';
import 'package:quick_serve_flutter/main.dart';
import 'package:quick_serve_flutter/models/menu_models.dart';
import 'package:quick_serve_flutter/services/cart_state_service.dart';

import '../support/sample_backend.dart';
import '../support/test_app.dart';
import 'ui_harness.dart';

/// What Razorpay's own page does when it is opened.
enum Payment { works, cancelled, notSupported, crashes, unknownAnswer }

Payment payment = Payment.works;

Future<void> prepareQuickServe() async {
  await loadRealFonts(
    bundled: {
      'AnekLatin': ['assets/fonts/AnekLatin.ttf'],
    },
  );
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
  messenger.setMockMethodCallHandler(const MethodChannel('razorpay_flutter'), (call) async {
    if (call.method != 'open') return null;
    return switch (payment) {
      Payment.works => {
        'type': 0,
        'data': {'razorpay_payment_id': 'pay_1', 'razorpay_order_id': (call.arguments as Map)['order_id'], 'razorpay_signature': 's'},
      },
      Payment.cancelled => {
        'type': 1,
        'data': {'code': 2, 'message': '{"error":{"code":"BAD_REQUEST_ERROR"}}'},
      },
      Payment.notSupported => {
        'type': 2,
        'data': {'external_wallet': 'paytm'},
      },
      Payment.crashes => throw PlatformException(code: 'error', message: 'Activity is null'),
      Payment.unknownAnswer => {'type': 7, 'data': null},
    };
  });
}

/// Signs in with an empty cart and a server that answers.
SampleBackend freshStart({bool cart = false}) {
  payment = Payment.works;
  final backend = resetApp();
  if (cart) fillCart();
  return backend;
}

void fillCart() {
  final offering = MenuOffering(
    id: 'm1',
    name: 'Whole home deep cleaning',
    description: '',
    imageUrl: '',
    rating: 4.8,
    bookingCount: 0,
    bookingLabel: '',
    extras: const [],
    offeringContent: OfferingContent(sections: const []),
  );
  CartStateService.addItem(offering, ExtraOption(label: '2 BHK', priceId: 'p2', price: 1999, duration: 240), 'home-cleaning');
  CartStateService.addItem(offering, ExtraOption(label: '3 BHK', priceId: 'p3', price: 2499, duration: 300), 'home-cleaning');
}

/// The app with [home] as its first page.
Widget quickServe(Widget home) =>
    MaterialApp(debugShowCheckedModeBanner: false, theme: buildAppTheme(), builder: buildAppFrame, routes: appRoutes, home: home);

/// Gives the pages under test the names, prices and texts a real server can send at their longest.
void sendLongTexts(SampleBackend backend) {
  http.Response answer(Object data) => http.Response.bytes(utf8.encode(jsonEncode({'success': true, 'data': data})), 200);
  const name = 'Refrigerator and washing machine inspection, servicing and gas refill at home';
  backend.overrides['/homepage'] = (_) async => answer({
    'banners': [
      {'id': 'b', 'title': name, 'subtitle': name, 'ctaLabel': 'Reserve your appointment', 'navigateType': 'SUBCATEGORY', 'navigateValue': 'x'},
      {'id': 'c', 'title': '', 'subtitle': '', 'ctaLabel': '', 'navigateType': 'URL', 'navigateValue': 'https://example.com'},
    ],
    'categories': [
      for (final title in [name, 'AC', 'Refrigerators', name, 'Electrician'])
        {
          'id': title,
          'name': title,
          'subcategories': [
            for (final sub in [name, 'Waterproofing']) {'id': sub, 'name': sub},
          ],
        },
    ],
    'sections': [
      {
        'id': 's',
        'title': name,
        'subtitle': 'Based on what people within five kilometres booked',
        'offerings': [
          {
            'offeringId': 'o',
            'name': name,
            'displayPrice': 1234567,
            'rating': 4.8,
            'bookingLabel': '1,23,456 bookings this month',
            'subcategoryId': 'x',
          },
          {'offeringId': 'p', 'name': 'AC', 'displayPrice': 0, 'rating': 0, 'bookingLabel': '', 'subcategoryId': 'x'},
        ],
      },
    ],
  });
  backend.overrides['/menu'] = (_) async => answer({
    'subcategoryId': 'x',
    'offerings': [
      {
        'id': 'm',
        'name': name,
        'description': '$name. $name. $name.',
        'rating': 4.8,
        'bookingLabel': '1,23,456 bookings this month',
        'extras': [
          {'label': 'Independent house with terrace and garden', 'priceId': 'p1', 'price': 123456, 'duration': 1500},
          {'label': 'Airconditioners', 'priceId': 'p2', 'price': 1999, 'duration': 0},
        ],
        'offeringContent': {
          'sections': [
            for (final type in ['steps', 'bullet_list', 'icon_list', 'technician_card', 'exclusion_list', 'brands', 'faq', 'something_new'])
              {
                'type': type,
                'title': name,
                'disclaimer': name,
                'items': [
                  {'step': 12, 'title': name, 'description': name, 'answer': name},
                ],
              },
          ],
        },
      },
    ],
  });
}

/// A server on a bad day: slow, down now and then, and at times it signs the person out.
void beUnreliable(SampleBackend backend, int seed) {
  final random = math.Random(seed);
  for (final path in ['/homepage', '/menu', '/cart/validate', '/payments/options', '/orders/place', '/auth/request-otp', '/auth/verify-otp']) {
    backend.overrides[path] = (request) async {
      await Future<void>.delayed(Duration(milliseconds: random.nextInt(900)));
      final roll = random.nextInt(100);
      if (roll < 8) throw http.ClientException('Connection closed');
      if (roll < 14) return http.Response('<html>Bad gateway</html>', 502);
      if (roll < 17) return http.Response('{"success":true,"data":{"items":7,"options":"none","offerings":[3,null]}}', 200);
      if (roll < 19) return http.Response('{}', 401);
      final (status, body) = backend.answer(path, request.url.queryParameters, request.body);
      return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
    };
  }
}

/// One random session. Odd seeds have a server on a bad day.
Future<void> useAtRandom(WidgetTester tester, int seed) async {
  final backend = freshStart(cart: seed % 4 < 2);
  payment = Payment.values[seed % Payment.values.length];
  if (seed.isOdd) beUnreliable(backend, seed);
  if (seed % 5 == 4) sendLongTexts(backend);
  await monkey(tester, seed: seed, steps: 200, app: const MyApp());
}
