import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants/api_constants.dart';
import '../services/auth_service.dart';
import '../services/cart_state_service.dart';

class OrderApiService {
  static Future<Map<String, dynamic>> placeOrder({
    required DateTime scheduledTime,
    required String paymentMethod,
    required bool autoAssign,
  }) async {
    final token = await AuthService.getAccessToken();

    final summary = CartStateService.summary;

    if (summary == null) {
      throw Exception('Cart not validated');
    }

    final subcategoryId =
        CartStateService.currentSubcategoryId;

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

      // IMPORTANT FIX
      "scheduledTime": _formatDateTime(
        scheduledTime,
      ),

      "paymentMethod": paymentMethod,
      "autoAssign": autoAssign,
    };

    final response = await http.post(
      Uri.parse(
        '${ApiConstants.baseUrl}/orders/place',
      ),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(payload),
    );

    await AuthService.throwIfUnauthorized(response.statusCode);

    final data = jsonDecode(response.body);

    if ((response.statusCode == 200 || response.statusCode == 201) &&
        data['success'] != false) {
      return data;
    }

    throw Exception(
      data['message'] ??
          'Order placement failed',
    );
  }

  static String _formatDateTime(
      DateTime dt,
      ) {
    return "${dt.year.toString().padLeft(4, '0')}-"
        "${dt.month.toString().padLeft(2, '0')}-"
        "${dt.day.toString().padLeft(2, '0')}T"
        "${dt.hour.toString().padLeft(2, '0')}:"
        "${dt.minute.toString().padLeft(2, '0')}:"
        "${dt.second.toString().padLeft(2, '0')}";
  }
}