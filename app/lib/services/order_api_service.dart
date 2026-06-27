import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../services/cart_state_service.dart';

class OrderApiService {
  // POST /orders/place  (auth required)
  static Future<Map<String, dynamic>> placeOrder({
    required DateTime scheduledTime,
    required String paymentMethod,
    required bool autoAssign,
  }) async {
    final summary = CartStateService.summary;

    if (summary == null) {
      throw Exception('Cart not validated');
    }

    final subcategoryId = CartStateService.currentSubcategoryId;

    if (subcategoryId == null) {
      throw Exception('Subcategory missing');
    }

    final payload = {
      "pincode": LocationConfig.pincode,
      "city": LocationConfig.city,
      "items": summary.items.map((item) {
        return {
          "subcategoryId": subcategoryId,
          "offeringId": item.offeringId,
          "priceId": item.extraId,
          "label": item.offeringExtraLabel,
          "quantity": item.quantity,
          "unitPrice": item.unitPrice,
          "totalPrice": item.totalPrice,
          "tax": item.tax,
          "finalPrice": item.finalPrice,
        };
      }).toList(),
      "finalAmount": summary.finalAmount,
      "scheduledTime": _formatDateTime(scheduledTime),
      "paymentMethod": paymentMethod,
      "autoAssign": autoAssign,
    };

    final res = await ApiClient.instance.post('/orders/place', body: payload);

    // Preserve exact original behavior: accept 200 OR 201 when success isn't
    // explicitly false (an absent success field still counts as success).
    final body = res.body;
    if ((res.statusCode == 200 || res.statusCode == 201) &&
        (body is! Map || body['success'] != false)) {
      return (body as Map).cast<String, dynamic>();
    }

    throw ApiException(
      (body is Map ? body['message'] as String? : null) ??
          'Order placement failed',
      res.statusCode,
    );
  }

  static String _formatDateTime(DateTime dt) {
    return "${dt.year.toString().padLeft(4, '0')}-"
        "${dt.month.toString().padLeft(2, '0')}-"
        "${dt.day.toString().padLeft(2, '0')}T"
        "${dt.hour.toString().padLeft(2, '0')}:"
        "${dt.minute.toString().padLeft(2, '0')}:"
        "${dt.second.toString().padLeft(2, '0')}";
  }
}
