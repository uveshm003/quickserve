class ApiConstants {
  /// The hosted API unless the app is built with
  /// `--dart-define=API_BASE_URL=http://10.0.2.2:8081/api/v1`.
  static const String baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'https://quickserve-production-2d4e.up.railway.app/api/v1');
}

/// Where a new user starts, until they pick an area in the location picker.
class LocationConfig {
  static const String city = 'Bangalore';
  static const String pincode = '560001';
  static const String area = 'Marathahalli';
}

class RazorpayConfig {
  /// Razorpay key id. The value the backend returns with an order comes first; this is the
  /// fallback. Pass it at build time without committing a secret:
  /// `flutter run --dart-define=RAZORPAY_KEY_ID=rzp_test_xxxxxxxx`
  static const String keyId = String.fromEnvironment('RAZORPAY_KEY_ID', defaultValue: '');
}
