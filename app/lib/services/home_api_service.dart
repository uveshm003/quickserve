import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import 'auth_service.dart';

class HomeApiService {
  static const String _baseUrl = ApiConstants.baseUrl;

  // ── Fetch homepage data ───────────────────────────────────────────────────
  // GET /homepage?city=bangalore&pincode=560001
  // Header: Authorization: Bearer <accessToken>
  static Future<Map<String, dynamic>> fetchHomepage({
    String city = LocationConfig.city,
    String pincode = LocationConfig.pincode,
  }) async {
    final token = await AuthService.getAccessToken();

    if (token == null) {
      throw Exception('Not logged in. Please login again.');
    }

    final uri = Uri.parse('$_baseUrl/homepage').replace(
      queryParameters: {'city': city, 'pincode': pincode},
    );

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',   // ← JWT sent here
      },
    );

    if (response.statusCode == 401) {
      // Token expired or invalid — clear and force re-login
      await AuthService.clearTokens();
      throw Exception('Session expired. Please login again.');
    }

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data['data'] as Map<String, dynamic>;
    } else {
      throw Exception(data['message'] ?? 'Failed to load homepage');
    }
  }
}
