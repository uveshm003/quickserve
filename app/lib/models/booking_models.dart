import '../core/utils/json_utils.dart';

/// A past or upcoming service booking (one placed order).
///
/// Defensive `fromJson` matching the app's conventions, so the mock in
/// `BookingApiService` can be swapped for a real `GET /orders`-style endpoint
/// with no UI changes. Money fields are integer **rupees** (see docs).
class Booking {
  final String id;
  final String serviceName;
  final BookingStatus status;

  /// ISO-8601 scheduled date-time (e.g. "2026-06-28T10:30:00"). Empty if unknown.
  final String scheduledTime;
  final int itemCount;
  final int finalAmount; // rupees
  final String paymentMethod;

  const Booking({
    required this.id,
    required this.serviceName,
    required this.status,
    required this.scheduledTime,
    required this.itemCount,
    required this.finalAmount,
    required this.paymentMethod,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: asString(json['id']),
      serviceName: asString(json['serviceName']),
      status: BookingStatus.fromCode(asString(json['status'])),
      scheduledTime: asString(json['scheduledTime']),
      itemCount: asInt(json['itemCount']),
      finalAmount: asInt(json['finalAmount']),
      paymentMethod: asString(json['paymentMethod']),
    );
  }
}

/// Booking lifecycle states. [code] is the wire value; [label] is for display.
enum BookingStatus {
  confirmed('confirmed', 'Confirmed'),
  inProgress('in_progress', 'In progress'),
  completed('completed', 'Completed'),
  cancelled('cancelled', 'Cancelled'),
  unknown('', 'Unknown');

  const BookingStatus(this.code, this.label);

  final String code;
  final String label;

  static BookingStatus fromCode(String code) {
    return BookingStatus.values.firstWhere((s) => s.code == code, orElse: () => BookingStatus.unknown);
  }
}
