import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants/api_constants.dart';
import '../models/payment_models.dart';
import 'auth_service.dart';

class PaymentApiService {
  static Future<List<PaymentOption>>
  getPaymentOptions() async {
    final token =
    await AuthService.getAccessToken();

    final response = await http.get(
      Uri.parse(
        '${ApiConstants.baseUrl}/payments/options',
      ),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    await AuthService.throwIfUnauthorized(response.statusCode);

    final data =
    jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        'Unable to fetch payment options',
      );
    }

    final options =
        data['options'] as List? ?? [];

    return options
        .map(
          (e) => PaymentOption.fromJson(e),
    )
        .toList();
  }
}