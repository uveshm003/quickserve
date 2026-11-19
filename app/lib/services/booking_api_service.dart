import '../models/booking_models.dart';

/// Booking history data source.
///
/// ⚠️ MOCK: there is no list-orders backend endpoint yet. Returns canned data
/// so the UI can be built and reviewed now. Signature and return type are final
/// — when the real endpoint lands, replace the body only:
///
/// ```dart
/// static Future<List<Booking>> fetchBookings() async {
///   final res = await ApiClient.instance.get('/orders'); // or '/bookings'
///   final list = res.unwrapData(fallback: 'Failed to load bookings')['items'] as List? ?? [];
///   return list.map((e) => Booking.fromJson(e)).toList();
/// }
/// ```
///
/// 401/403 will then flow through the central `SessionExpiredException` handling.
class BookingApiService {
  static Future<List<Booking>> fetchBookings() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    return const [
      {
        'id': 'ord_1042',
        'serviceName': 'Deep Home Cleaning',
        'status': 'in_progress',
        'scheduledTime': '2026-06-28T10:30:00',
        'itemCount': 2,
        'finalAmount': 1499,
        'paymentMethod': 'razorpay',
      },
      {
        'id': 'ord_1039',
        'serviceName': 'AC Service & Repair',
        'status': 'confirmed',
        'scheduledTime': '2026-06-30T16:00:00',
        'itemCount': 1,
        'finalAmount': 599,
        'paymentMethod': 'cod',
      },
      {
        'id': 'ord_1021',
        'serviceName': 'Bathroom Cleaning',
        'status': 'completed',
        'scheduledTime': '2026-06-18T09:00:00',
        'itemCount': 1,
        'finalAmount': 449,
        'paymentMethod': 'razorpay',
      },
      {
        'id': 'ord_1007',
        'serviceName': 'Sofa & Upholstery Cleaning',
        'status': 'cancelled',
        'scheduledTime': '2026-06-10T12:00:00',
        'itemCount': 3,
        'finalAmount': 1899,
        'paymentMethod': 'cod',
      },
    ].map((e) => Booking.fromJson(e)).toList();
  }
}
