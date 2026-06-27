import '../models/profile_models.dart';

/// Profile data source.
///
/// ⚠️ MOCK: there is no backend profile endpoint yet. This returns canned data
/// so the UI can be built and reviewed now. The method signature and return
/// type are final — when the real endpoint lands, replace the body only:
///
/// ```dart
/// static Future<UserProfile> fetchProfile() async {
///   final res = await ApiClient.instance.get('/me'); // or '/profile'
///   return UserProfile.fromJson(res.unwrapData(fallback: 'Failed to load profile'));
/// }
/// ```
///
/// That import (`../core/network/api_client.dart`) is the only addition needed;
/// callers and the screen stay untouched. 401/403 will then flow through the
/// central `SessionExpiredException` handling like every other service.
class ProfileApiService {
  static Future<UserProfile> fetchProfile() async {
    // Simulate a network round-trip so loading/error UX is exercised.
    await Future<void>.delayed(const Duration(milliseconds: 400));

    return UserProfile.fromJson(const {
      'id': 'usr_mock_001',
      'name': 'Aarav Sharma',
      'mobileNumber': '+91 98765 43210',
      'email': 'aarav.sharma@example.com',
      'mobileVerified': true,
      'memberSince': '2025-01-12',
    });
  }
}
