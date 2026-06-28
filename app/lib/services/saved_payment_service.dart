import '../models/saved_payment_models.dart';

/// Saved payment methods data source.
///
/// ⚠️ MOCK: returns canned saved methods. Real management (adding a card/UPI)
/// requires the payment gateway, so the screen's "Add" is intentionally a
/// coming-soon stub. Swap the body for a real endpoint when available:
///
/// ```dart
/// final res = await ApiClient.instance.get('/payments/methods');
/// final list = res.unwrapData(fallback: '...')['methods'] as List? ?? [];
/// return list.map((e) => SavedPaymentMethod.fromJson(e)).toList();
/// ```
class SavedPaymentService {
  static Future<List<SavedPaymentMethod>> fetchMethods() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return const [
      {
        'id': 'pm_upi',
        'type': 'upi',
        'title': 'aarav@okhdfcbank',
        'subtitle': 'UPI',
        'isDefault': true,
      },
      {
        'id': 'pm_card',
        'type': 'card',
        'title': 'HDFC •••• 4242',
        'subtitle': 'Credit card · Visa',
        'isDefault': false,
      },
    ].map((e) => SavedPaymentMethod.fromJson(e)).toList();
  }
}
