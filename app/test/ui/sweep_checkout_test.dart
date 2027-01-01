import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:quick_serve_flutter/screens/cart_screen.dart';

import 'quickserve_world.dart';
import 'sweep_support.dart';

/// The cart, the time, paying and what comes after, at every size and text scale.
void main() {
  setUpAll(prepareQuickServe);

  pages('cart', [
    ('full', const CartScreen(), press(const [])),
    ('end', const CartScreen(), toEnd()),
    ('remove', const CartScreen(), press(['Remove'])),
  ], cart: true);
  pages('cart', [('empty', const CartScreen(), press(const []))]);
  pages(
    'cart that cannot be priced',
    [('top', const CartScreen(), press(const []))],
    cart: true,
    server: (backend) {
      backend.overrides['/cart/validate'] = (_) async => http.Response('<html>Bad gateway</html>', 502);
    },
  );

  final checkout = press(['Choose a time']);
  pages('checkout', [
    ('top', const CartScreen(), checkout),
    ('end', const CartScreen(), toEnd(checkout)),
    ('calendar', const CartScreen(), press(['Another time'], first: checkout)),
    ('clock', const CartScreen(), press(['Another time', 'OK'], first: checkout)),
    ('booked', const CartScreen(), press(['Pay and book'], first: checkout)),
  ], cart: true);
}
