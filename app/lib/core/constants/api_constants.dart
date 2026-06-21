class ApiConstants {
  static const String baseUrl =
      'https://quickserve-production-43d8.up.railway.app/api/v1';
}

/// Service location. Hardcoded for now — wire to a real location picker later.
/// Centralized here so every API call uses the same value.
class LocationConfig {
  static const String city = 'Bangalore';
  static const String pincode = '560001';
  static const String area = 'Marathahalli';
}

class RazorpayConfig {
  /// Razorpay key id. Prefer the value returned by the backend's create-order
  /// response; this is the fallback. Pass it at build time without committing a
  /// secret:  flutter run --dart-define=RAZORPAY_KEY_ID=rzp_test_xxxxxxxx
  static const String keyId =
      String.fromEnvironment('RAZORPAY_KEY_ID', defaultValue: '');
}
