import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import 'auth_service.dart';

class AuthApiService {
  // ── Step 1: Request OTP ───────────────────────────────────────────────────
  // POST /auth/request-otp  (no auth)
  static Future<Map<String, dynamic>> requestOtp(String mobileNumber) async {
    final res = await ApiClient.instance.post('/auth/request-otp', auth: false, body: {'mobileNumber': mobileNumber});

    final body = res.body;
    if (res.statusCode == 200 && body is Map && body['success'] == true) {
      return body.cast<String, dynamic>();
    }

    throw ApiException((body is Map ? body['message'] as String? : null) ?? 'Failed to send OTP', res.statusCode);
  }

  // ── Step 2: Verify OTP & get tokens ──────────────────────────────────────
  // POST /auth/verify-otp  (no auth)
  static Future<void> verifyOtp({required String mobileNumber, required String otp}) async {
    final res = await ApiClient.instance.post('/auth/verify-otp', auth: false, body: {'mobileNumber': mobileNumber, 'otp': otp});

    final body = res.body;
    if (res.statusCode == 200 && body is Map && body['success'] == true) {
      final data = body['data'];
      final accessToken = data is Map ? data['accessToken'] : null;
      final refreshToken = data is Map ? data['refreshToken'] : null;
      if (accessToken is! String || refreshToken is! String) {
        throw const ApiException('Unexpected response from server');
      }
      await AuthService.saveTokens(accessToken: accessToken, refreshToken: refreshToken);
      return;
    }

    throw ApiException((body is Map ? body['message'] as String? : null) ?? 'OTP verification failed', res.statusCode);
  }
}
