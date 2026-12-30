import '../core/utils/json_utils.dart';

/// A saved service address.
///
/// Defensive `fromJson` matching the app's conventions so the in-memory store
/// in `AddressService` can later be backed by a real addresses endpoint.
class SavedAddress {
  final String id;

  /// Short label: "Home", "Work", "Other".
  final String label;
  final String line1;
  final String area;
  final String city;
  final String pincode;
  final bool isDefault;

  const SavedAddress({
    required this.id,
    required this.label,
    required this.line1,
    required this.area,
    required this.city,
    required this.pincode,
    this.isDefault = false,
  });

  factory SavedAddress.fromJson(Map<String, dynamic> json) {
    return SavedAddress(
      id: asString(json['id']),
      label: asString(json['label']),
      line1: asString(json['line1']),
      area: asString(json['area']),
      city: asString(json['city']),
      pincode: asString(json['pincode']),
      isDefault: json['isDefault'] == true,
    );
  }

  SavedAddress copyWith({bool? isDefault}) =>
      SavedAddress(id: id, label: label, line1: line1, area: area, city: city, pincode: pincode, isDefault: isDefault ?? this.isDefault);

  String get fullAddress => '$line1, $area, $city $pincode';
}
