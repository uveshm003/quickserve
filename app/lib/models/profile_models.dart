import '../core/utils/json_utils.dart';

/// The logged-in user's profile.
///
/// Shaped to match the app's backend envelope conventions (defensive
/// `fromJson` with sensible defaults), so when a real `/me`-style endpoint
/// lands, the mock in `ProfileApiService` can be swapped for a live call with
/// no changes here or in the UI.
class UserProfile {
  final String id;
  final String name;
  final String mobileNumber;
  final String email;
  final bool mobileVerified;

  /// ISO-8601 date the account was created (e.g. "2025-01-12"). Empty if unknown.
  final String memberSince;

  const UserProfile({
    required this.id,
    required this.name,
    required this.mobileNumber,
    required this.email,
    required this.mobileVerified,
    required this.memberSince,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: asString(json['id']),
      name: asString(json['name']),
      mobileNumber: asString(json['mobileNumber']),
      email: asString(json['email']),
      mobileVerified: json['mobileVerified'] == true,
      memberSince: asString(json['memberSince']),
    );
  }
}
