import 'dart:convert';

import 'package:http/http.dart' as http;

/// Answers like the backend does, with a small catalogue. Prices the cart and places orders.
class SampleBackend {
  /// Where pictures are served from. Empty leaves them out.
  final String images;
  SampleBackend({this.images = ''});

  /// Every request, as "METHOD /path".
  final List<String> requests = [];

  /// Bodies sent to `/orders/place`.
  final List<Map<String, dynamic>> orders = [];

  /// Set to change one endpoint's answer. The key is the path, such as `/cart/validate`.
  final Map<String, Future<http.Response> Function(http.Request)> overrides = {};

  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path.replaceFirst(RegExp(r'^.*/api/v1'), '');
    requests.add('${request.method} $path');
    final override = overrides[path];
    if (override != null) return override(request);
    final (status, body) = answer(path, request.url.queryParameters, request.body);
    return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
  }

  (int, Object) answer(String path, Map<String, String> query, String body) => switch (path) {
    '/auth/request-otp' => (200, {'success': true, 'message': 'OTP sent'}),
    '/auth/verify-otp' =>
      (jsonDecode(body) as Map)['otp'] == '000000'
          ? (400, {'success': false, 'message': 'Invalid OTP'})
          : (200, _ok({'accessToken': 'access', 'refreshToken': 'refresh'})),
    '/homepage' => (200, _ok(_homepage())),
    '/menu' => (200, _ok({'subcategoryId': query['subcategoryId'], 'offerings': _menu(query['subcategoryId'])})),
    '/cart/validate' => (200, _ok(_price(jsonDecode(body) as List))),
    '/payments/options' => (
      200,
      {
        'options': [
          {'code': 'ONLINE', 'displayName': 'Pay online', 'enabled': true},
          {'code': 'COD', 'displayName': 'Pay after the visit', 'enabled': true},
        ],
      },
    ),
    '/orders/place' => (200, _place(jsonDecode(body) as Map<String, dynamic>)),
    _ => (404, {'success': false, 'message': 'Not found'}),
  };

  static Map<String, Object?> _ok(Object data) => {'success': true, 'message': 'OK', 'data': data};

  String _image(String name) => images.isEmpty ? '' : '$images/$name.png';

  Map<String, Object?> _homepage() => {
    'banners': [
      {
        'id': 'b1',
        'title': 'Deep clean before guests arrive',
        'subtitle': 'Two people, every room',
        'ctaLabel': 'Book now',
        'navigateType': 'SUBCATEGORY',
        'navigateValue': 'home-cleaning',
        'imageUrl': _image('spray'),
        'displayOrder': 1,
      },
      {
        'id': 'b2',
        'title': 'AC not cooling?',
        'subtitle': 'Checked, cleaned and refilled',
        'ctaLabel': 'Book now',
        'navigateType': 'SUBCATEGORY',
        'navigateValue': 'ac-repair',
        'imageUrl': _image('ac'),
        'displayOrder': 2,
      },
    ],
    'categories': [
      for (final (i, (name, image, subs)) in const [
        ('Cleaning', 'spray', [('home-cleaning', 'Home cleaning', 'spray'), ('bathroom-cleaning', 'Bathroom cleaning', 'bath')]),
        ('AC and appliances', 'ac', [('ac-repair', 'AC service and repair', 'ac'), ('washing-machine', 'Washing machine repair', 'washer')]),
        ('Repairs', 'wrench', [('plumbing', 'Plumbing', 'wrench'), ('electrical', 'Electrical', 'plug')]),
        ('Painting', 'roller', [('painting', 'Room painting', 'roller')]),
        ('Salon at home', 'scissors', [('haircut', 'Haircut and grooming', 'scissors')]),
        ('Pest control', 'bug', [('pest-control', 'General pest control', 'bug')]),
      ].indexed)
        {
          'id': 'c$i',
          'name': name,
          'imageUrl': _image(image),
          'sortOrder': i,
          'subcategories': [
            for (final (id, sub, subImage) in subs) {'id': id, 'name': sub, 'imageUrl': _image(subImage), 'sortOrder': 0},
          ],
        },
    ],
    'sections': [
      {
        'id': 's1',
        'title': 'Booked most near you',
        'subtitle': 'In the last 30 days',
        'displayOrder': 1,
        'offerings': [
          _offering('o1', 'Whole home deep cleaning', 'spray', 1499, 4.8, '12k bookings', 'home-cleaning'),
          _offering('o2', 'AC service', 'ac', 599, 4.7, '9k bookings', 'ac-repair'),
          _offering('o3', 'Tap and pipe repair', 'wrench', 199, 4.6, '6k bookings', 'plumbing'),
        ],
      },
    ],
  };

  Map<String, Object?> _offering(String id, String name, String image, int price, double rating, String label, String sub) => {
    'offeringId': id,
    'name': name,
    'imageUrl': _image(image),
    'displayPrice': price,
    'rating': rating,
    'bookingLabel': label,
    'subcategoryId': sub,
  };

  List<Object> _menu(String? subcategory) => switch (subcategory) {
    'empty' => const [],
    _ => [
      {
        'id': 'm1',
        'name': 'Whole home deep cleaning',
        'description': 'Floors, kitchen, bathrooms and windows, cleaned by two people.',
        'imageUrl': _image('spray'),
        'rating': 4.8,
        'bookingCount': 12000,
        'bookingLabel': '12k bookings',
        'extras': const [
          {'label': '1 BHK', 'priceId': 'p1', 'price': 1499, 'duration': 180},
          {'label': '2 BHK', 'priceId': 'p2', 'price': 1999, 'duration': 240},
          {'label': '3 BHK', 'priceId': 'p3', 'price': 2499, 'duration': 300},
        ],
        'offeringContent': const {
          'sections': [
            {
              'type': 'steps',
              'title': 'What happens',
              'items': [
                {'step': 1, 'title': 'Walk through', 'description': 'You show us what needs the most work.'},
                {'step': 2, 'title': 'Clean', 'description': 'Top to bottom, one room at a time.'},
                {'step': 3, 'title': 'Check together', 'description': 'We redo anything you are not happy with.'},
              ],
            },
            {
              'type': 'bullet_list',
              'title': 'Included',
              'items': ['Cobwebs and ceiling fans', 'Kitchen counters and tiles', 'Bathroom fittings'],
            },
            {
              'type': 'exclusion_list',
              'title': 'Not included',
              'items': [
                {'label': 'Inside of cupboards'},
                {'label': 'Balcony grills'},
              ],
              'disclaimer': 'Ask on the day. The professional can quote for these.',
            },
            {
              'type': 'brands',
              'title': 'Products we use',
              'items': [
                {'name': 'Diversey'},
                {'name': 'Taski'},
              ],
            },
            {
              'type': 'faq',
              'title': 'Questions',
              'items': [
                {'question': 'Do I need to be home?', 'answer': 'Someone should be there at the start and the end.'},
              ],
            },
          ],
        },
      },
      {
        'id': 'm2',
        'name': 'Bathroom cleaning',
        'description': 'Tiles, taps and fittings cleaned and descaled.',
        'imageUrl': _image('bath'),
        'rating': 4.7,
        'bookingCount': 8000,
        'bookingLabel': '8k bookings',
        'extras': const [
          {'label': 'One bathroom', 'priceId': 'p4', 'price': 449, 'duration': 60},
        ],
        'offeringContent': const {'sections': []},
      },
      {
        'id': 'm3',
        'name': 'Sofa cleaning',
        'description': 'Shampooed and vacuumed. Dry in about four hours.',
        'imageUrl': _image('sofa'),
        'rating': 4.5,
        'bookingCount': 100,
        'bookingLabel': '',
        // Nothing to choose from, so it cannot be booked.
        'extras': const [],
        'offeringContent': null,
      },
    ],
  };

  static const _prices = {'p1': 1499, 'p2': 1999, 'p3': 2499, 'p4': 449};

  static Map<String, Object?> _price(List<dynamic> cart) {
    var itemTotal = 0;
    var totalTax = 0;
    final items = [
      for (final item in cart.cast<Map<String, dynamic>>())
        () {
          final unitPrice = _prices[item['extraId']]!;
          final total = unitPrice * (item['quantity'] as int);
          final tax = (total * 0.18).round();
          itemTotal += total;
          totalTax += tax;
          return {...item, 'unitPrice': unitPrice, 'totalPrice': total, 'tax': tax, 'finalPrice': total + tax};
        }(),
    ];
    return {'items': items, 'itemTotal': itemTotal, 'totalTax': totalTax, 'finalAmount': itemTotal + totalTax};
  }

  Map<String, Object?> _place(Map<String, dynamic> order) {
    orders.add(order);
    final online = order['paymentMethod'] == 'ONLINE';
    return {
      'orderId': 'QS-${1042 + orders.length}',
      'finalAmount': order['finalAmount'],
      'paymentRequired': online,
      if (online) 'razorpayOrderId': 'order_${orders.length}',
      if (online) 'razorpayKey': 'rzp_test_key',
      'status': 'CREATED',
    };
  }
}
