import '../core/utils/json_utils.dart';

/// A saved payment instrument shown on the Payment Methods screen.
///
/// Defensive `fromJson`, swap-ready for a real saved-methods endpoint.
class SavedPaymentMethod {
  final String id;

  /// "upi" | "card" | "wallet".
  final String type;

  /// Display title, e.g. "HDFC •••• 4242" or "user@upi".
  final String title;
  final String subtitle;
  final bool isDefault;

  const SavedPaymentMethod({required this.id, required this.type, required this.title, required this.subtitle, this.isDefault = false});

  factory SavedPaymentMethod.fromJson(Map<String, dynamic> json) {
    return SavedPaymentMethod(
      id: asString(json['id']),
      type: asString(json['type']),
      title: asString(json['title']),
      subtitle: asString(json['subtitle']),
      isDefault: json['isDefault'] == true,
    );
  }
}
