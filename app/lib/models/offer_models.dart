import '../core/utils/json_utils.dart';

/// A promotional offer / coupon shown on the Offers tab.
///
/// Defensive `fromJson` matching the app's conventions, so the mock in
/// `OffersApiService` can be swapped for a real `GET /offers`-style endpoint
/// with no UI changes.
class Offer {
  final String id;
  final String title;
  final String description;

  /// Coupon code the user copies/applies (may be empty for auto-applied offers).
  final String code;

  /// Short discount label, e.g. "20% OFF" or "₹100 OFF".
  final String discountLabel;

  /// ISO-8601 expiry date (e.g. "2026-07-31"). Empty if no expiry.
  final String validTill;

  const Offer({
    required this.id,
    required this.title,
    required this.description,
    required this.code,
    required this.discountLabel,
    required this.validTill,
  });

  factory Offer.fromJson(Map<String, dynamic> json) {
    return Offer(
      id: asString(json['id']),
      title: asString(json['title']),
      description: asString(json['description']),
      code: asString(json['code']),
      discountLabel: asString(json['discountLabel']),
      validTill: asString(json['validTill']),
    );
  }
}
