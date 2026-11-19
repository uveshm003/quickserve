import '../models/location_models.dart';

/// Serviceable-areas data source.
///
/// ⚠️ MOCK: there is no serviceable-areas backend endpoint yet. Returns a canned
/// list so the picker works now. Signature and return type are final — when the
/// real endpoint lands, replace the body only:
///
/// ```dart
/// static Future<List<ServiceableLocation>> fetchServiceableLocations() async {
///   final res = await ApiClient.instance.get('/locations', auth: false);
///   final list = res.unwrapData(fallback: 'Failed to load areas')['areas'] as List? ?? [];
///   return list.map((e) => ServiceableLocation.fromJson(e)).toList();
/// }
/// ```
class LocationApiService {
  static Future<List<ServiceableLocation>> fetchServiceableLocations() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return const [
      {'city': 'Bangalore', 'area': 'Marathahalli', 'pincode': '560001'},
      {'city': 'Bangalore', 'area': 'Koramangala', 'pincode': '560034'},
      {'city': 'Bangalore', 'area': 'Whitefield', 'pincode': '560066'},
      {'city': 'Bangalore', 'area': 'Indiranagar', 'pincode': '560038'},
      {'city': 'Mumbai', 'area': 'Andheri West', 'pincode': '400058'},
      {'city': 'Mumbai', 'area': 'Bandra', 'pincode': '400050'},
      {'city': 'Delhi', 'area': 'Saket', 'pincode': '110017'},
      {'city': 'Delhi', 'area': 'Dwarka', 'pincode': '110075'},
      {'city': 'Hyderabad', 'area': 'Gachibowli', 'pincode': '500032'},
      {'city': 'Pune', 'area': 'Kothrud', 'pincode': '411038'},
    ].map((e) => ServiceableLocation.fromJson(e)).toList();
  }
}
