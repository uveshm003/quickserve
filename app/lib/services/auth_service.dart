import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();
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
  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
  }

  // ── Read access token (used in every API call) ────────────────────────────
  static Future<String?> getAccessToken() async {
    return await _storage.read(key: _accessTokenKey);
  }

  // ── Read refresh token (for future token refresh logic) ───────────────────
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

  /// Call after every authenticated request. On 401 it clears the session and
  /// throws a recognizable "Session expired" error the UI routes to login on.
  ///
  /// Superseded by centralized 401/403 handling in `ApiClient`
  /// (`core/network/api_client.dart`), which throws `SessionExpiredException`.
  /// Kept temporarily for any out-of-band callers; remove in a follow-up.
  @Deprecated('Handled centrally by ApiClient; will be removed.')
  static Future<void> throwIfUnauthorized(int statusCode) async {
    if (statusCode == 401 || statusCode == 403) {
      await clearTokens();
      throw Exception('Session expired. Please login again.');
    }
  }
}
