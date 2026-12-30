import '../core/utils/json_utils.dart';

/// A serviceable service-area the user can pick from.
///
/// Defensive `fromJson` matching the app's conventions, so the mock in
/// `LocationApiService` can be swapped for a real serviceable-areas endpoint
/// with no UI changes.
class ServiceableLocation {
  final String city;
  final String area;
  final String pincode;

  const ServiceableLocation({required this.city, required this.area, required this.pincode});

  factory ServiceableLocation.fromJson(Map<String, dynamic> json) {
    return ServiceableLocation(city: asString(json['city']), area: asString(json['area']), pincode: asString(json['pincode']));
  }

  /// Stable key for comparing/selecting (pincode is the unique unit here).
  String get key => '$city|$area|$pincode';
}
