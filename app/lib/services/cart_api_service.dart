import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants/api_constants.dart';
import '../models/cart_models.dart';
import 'auth_service.dart';

class CartApiService {
  static Future<CartSummary> validateCart(
      List<CartItem> items,
      ) async {
    final token = await AuthService.getAccessToken();

    final response = await http.post(
      Uri.parse(
        '${ApiConstants.baseUrl}/cart/validate'
            '?city=Bangalore&pincode=560001',
      ),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(
        items.map((e) => e.toJson()).toList(),
      ),
    );

    await AuthService.throwIfUnauthorized(response.statusCode);

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        data['success'] == true) {
      return CartSummary.fromJson(
        data['data'],
      );
    }

    throw Exception(
      data['message'] ?? 'Cart validation failed',
    );
  }
}