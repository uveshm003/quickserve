import 'package:flutter/foundation.dart';

import '../models/booking_models.dart';

/// Booking history data source.
///
/// ⚠️ MOCK: there is no list-orders endpoint yet. Orders placed since the app opened come first,
/// followed by sample bookings. When the real endpoint lands, replace the body of [fetchBookings]:
///
/// ```dart
/// final res = await ApiClient.instance.get('/orders');
/// return asListOf(res.unwrapData(fallback: 'Could not load bookings')['items'], Booking.fromJson);
/// ```
class BookingApiService {
  static final List<Booking> _placed = [];

  /// Changes when an order is placed, so the Bookings tab can reload.
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static void recordPlaced(Booking booking) {
    _placed.insert(0, booking);
    revision.value++;
  }

  static void clear() {
    if (_placed.isEmpty) return;
    _placed.clear();
    revision.value++;
  }

  static Future<List<Booking>> fetchBookings() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return [..._placed, ..._samples()];
  }

  /// Dated around today so they stay believable.
  static List<Booking> _samples() {
    final now = DateTime.now();
    String at(int days, int hour, [int minute = 0]) => DateTime(now.year, now.month, now.day + days, hour, minute).toIso8601String();
    return [
      {
        'id': 'ord_1042',
        'serviceName': 'Deep Home Cleaning',
        'status': 'in_progress',
        'scheduledTime': at(0, 10, 30),
        'itemCount': 2,
        'finalAmount': 1499,
        'paymentMethod': 'razorpay',
      },
      {
        'id': 'ord_1039',
        'serviceName': 'AC Service & Repair',
        'status': 'confirmed',
        'scheduledTime': at(2, 16),
        'itemCount': 1,
        'finalAmount': 599,
        'paymentMethod': 'cod',
      },
      {
        'id': 'ord_1021',
        'serviceName': 'Bathroom Cleaning',
        'status': 'completed',
        'scheduledTime': at(-10, 9),
        'itemCount': 1,
        'finalAmount': 449,
        'paymentMethod': 'razorpay',
      },
      {
        'id': 'ord_1007',
        'serviceName': 'Sofa & Upholstery Cleaning',
        'status': 'cancelled',
        'scheduledTime': at(-18, 12),
        'itemCount': 3,
        'finalAmount': 1899,
        'paymentMethod': 'cod',
      },
    ].map(Booking.fromJson).toList();
  }
}
