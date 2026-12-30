import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  // If Android can no longer decrypt the store (after a restore onto a new phone), start it afresh
  // instead of failing on every read.
  static const _storage = FlutterSecureStorage(aOptions: AndroidOptions(resetOnError: true));
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _onboardingSeenKey = 'onboarding_seen';

  // ── Onboarding (first-run walkthrough) ────────────────────────────────────
  static Future<bool> hasSeenOnboarding() async {
    return await _storage.read(key: _onboardingSeenKey) == 'true';
  }

  static Future<void> markOnboardingSeen() async {
    await _storage.write(key: _onboardingSeenKey, value: 'true');
  }

  // ── Save both tokens after login ──────────────────────────────────────────
  static Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
  }

  // ── Read access token (used in every API call) ────────────────────────────
  static Future<String?> getAccessToken() async {
    return await _storage.read(key: _accessTokenKey);
  }

  // ── Read refresh token (used when the access token has expired) ───────────────────
  static Future<String?> getRefreshToken() async {
    return await _storage.read(key: _refreshTokenKey);
  }

  // ── Check if user is logged in ────────────────────────────────────────────
  static Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: _accessTokenKey);
    return token != null && token.isNotEmpty;
  }

  // ── Clear on logout (keeps the onboarding flag so it isn't shown again) ───
  static Future<void> clearTokens() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }
}
