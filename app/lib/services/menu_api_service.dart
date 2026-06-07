import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants/api_constants.dart';
import '../models/menu_models.dart';
import 'auth_service.dart';

class MenuApiService {
  static const String _baseUrl = ApiConstants.baseUrl;

  static Future<MenuResponse> fetchMenu(
      String subcategoryId,
      ) async {
    final token = await AuthService.getAccessToken();

    if (token == null) {
      throw Exception('Not logged in. Please login again.');
    }

    final uri = Uri.parse(
      '$_baseUrl/menu',
    ).replace(
      queryParameters: {
        'subcategoryId': subcategoryId,
      },
    );

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 401) {
      await AuthService.clearTokens();
      throw Exception('Session expired. Please login again.');
    }

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        data['success'] == true) {
      return MenuResponse.fromJson(
        data['data'],
      );
    }

    throw Exception(
      data['message'] ?? 'Failed to load menu',
    );
  }
}