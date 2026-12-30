import 'package:flutter_test/flutter_test.dart';

import 'package:quick_serve_flutter/models/booking_models.dart';
import 'package:quick_serve_flutter/models/offer_models.dart';
import 'package:quick_serve_flutter/services/booking_api_service.dart';
import 'package:quick_serve_flutter/services/offers_api_service.dart';
import 'package:quick_serve_flutter/services/search_api_service.dart';

import 'support/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('Booking', () {
    test('fromJson maps fields and status code', () {
      final b = Booking.fromJson(const {
        'id': 'ord_1',
        'serviceName': 'AC Service',
        'status': 'in_progress',
        'scheduledTime': '2026-06-28T10:30:00',
        'itemCount': 2,
        'finalAmount': 599,
        'paymentMethod': 'cod',
      });
      expect(b.id, 'ord_1');
      expect(b.status, BookingStatus.inProgress);
      expect(b.finalAmount, 599);
    });

    test('unknown status code -> BookingStatus.unknown; safe defaults', () {
      final b = Booking.fromJson(const {'status': 'banana'});
      expect(b.status, BookingStatus.unknown);
      expect(b.itemCount, 0);
      expect(b.serviceName, '');
    });

    test('mock service returns bookings', () async {
      final list = await BookingApiService.fetchBookings();
      expect(list, isNotEmpty);
      expect(list.first.serviceName, isNotEmpty);
    });
  });

  group('Offer', () {
    test('fromJson maps fields', () {
      final o = Offer.fromJson(const {
        'id': 'off_1',
        'title': 'Welcome',
        'description': 'desc',
        'code': 'WELCOME20',
        'discountLabel': '20% OFF',
        'validTill': '2026-07-31',
      });
      expect(o.code, 'WELCOME20');
      expect(o.discountLabel, '20% OFF');
    });

    test('mock service returns offers', () async {
      final list = await OffersApiService.fetchOffers();
      expect(list, isNotEmpty);
      expect(list.first.code, isNotEmpty);
    });
  });

  group('SearchApiService', () {
    setUp(resetApp);

    test('empty query returns nothing', () async {
      expect(await SearchApiService.search('   '), isEmpty);
    });

    test('matches by name, case-insensitive', () async {
      final results = await SearchApiService.search('AC');
      expect(results, isNotEmpty);
      expect(results.every((o) => o.name.toLowerCase().contains('ac')), isTrue);
    });

    test('no match returns empty', () async {
      expect(await SearchApiService.search('zzzznotathing'), isEmpty);
    });
  });
}
