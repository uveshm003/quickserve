import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../core/utils/json_utils.dart';
import '../models/cart_models.dart';
import '../models/order_models.dart';
import '../services/cart_state_service.dart';
import '../services/location_service.dart';

class OrderApiService {
  // POST /orders/place  (auth required)
  static Future<PlacedOrder> placeOrder({
    required CartSummary summary,
    required DateTime scheduledTime,
    required String paymentMethod,
    required bool autoAssign,
  }) async {
    final subcategoryId = CartStateService.currentSubcategoryId;
    if (subcategoryId == null || summary.items.isEmpty) {
      throw const ApiException('Your cart is empty. Add a service and try again.');
    }

    final res = await ApiClient.instance.post(
      '/orders/place',
      body: {
        'pincode': LocationService.pincode,
        'city': LocationService.city,
        'items': [
          for (final item in summary.items)
            {
              'subcategoryId': subcategoryId,
              'offeringId': item.offeringId,
              'priceId': item.extraId,
              'label': item.offeringExtraLabel,
              'quantity': item.quantity,
              'unitPrice': item.unitPrice,
              'totalPrice': item.totalPrice,
              'tax': item.tax,
              'finalPrice': item.finalPrice,
            },
        ],
        'finalAmount': summary.finalAmount,
        'scheduledTime': _formatDateTime(scheduledTime),
        'paymentMethod': paymentMethod,
        'autoAssign': autoAssign,
      },
    );

    // The order comes back without the usual envelope, so a missing `success` still counts.
    final body = res.body;
    if ((res.statusCode == 200 || res.statusCode == 201) && body is Map && body['success'] != false) {
      return PlacedOrder.fromJson(body['data'] is Map ? asJson(body['data']) : asJson(body));
    }
    throw res.error('Could not place the order');
  }

  /// `yyyy-MM-ddTHH:mm:ss`, which is what the backend parses.
  static String _formatDateTime(DateTime dt) => dt.toIso8601String().substring(0, 19);
}
