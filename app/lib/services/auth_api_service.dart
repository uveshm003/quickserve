import 'dart:convert';
import 'package:http/http.dart' as http;

import '../core/constants/api_constants.dart';
import 'auth_service.dart';

class AuthApiService {
  static const String _baseUrl = ApiConstants.baseUrl;

  // ── Step 1: Request OTP ───────────────────────────────────────────────────
  static Future<Map<String, dynamic>> requestOtp(String mobileNumber) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/request-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'mobileNumber': mobileNumber}),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data;
    }

    throw Exception(data['message'] ?? 'Failed to send OTP');
  }

  // ── Step 2: Verify OTP & get tokens ──────────────────────────────────────
  static Future<void> verifyOtp({
    required String mobileNumber,
    required String otp,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/verify-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'mobileNumber': mobileNumber,
        'otp': otp,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      final accessToken = data['data']['accessToken'] as String;
      final refreshToken = data['data']['refreshToken'] as String;

      await AuthService.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );

      return;
    }

    throw Exception(data['message'] ?? 'OTP verification failed');
  }
}