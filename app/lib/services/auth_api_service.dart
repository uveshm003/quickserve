import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class AuthApiService {
  static const String _baseUrl =
      'https://quickserve-production-8aaa.up.railway.app/api/v1';

  // ── Step 1: Request OTP ───────────────────────────────────────────────────
  // POST /auth/request-otp
  // Body: { "mobileNumber": "9876543210" }
  static Future<Map<String, dynamic>> requestOtp(String mobileNumber) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/request-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'mobileNumber': mobileNumber}),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Failed to send OTP');
    }
  }

  // ── Step 2: Verify OTP & get tokens ──────────────────────────────────────
  // POST /auth/verify-otp
  // Body: { "mobileNumber": "9876543210", "otp": "000000" }
  // Response: { data: { accessToken: "...", refreshToken: "..." } }
  static Future<void> verifyOtp({
    required String mobileNumber,
    required String otp,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/verify-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'mobileNumber': mobileNumber, 'otp': otp}),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      final accessToken = data['data']['accessToken'] as String;
      final refreshToken = data['data']['refreshToken'] as String;

      // Save both tokens securely
      await AuthService.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
    } else {
      throw Exception(data['message'] ?? 'OTP verification failed');
    }
  }
}
