import '../models/home_responses.dart';

/// Offering search data source.
///
/// ⚠️ MOCK: there is no search backend endpoint yet. Filters a small canned
/// catalog client-side so the UI can be built and reviewed now. Signature and
/// return type are final — when the real endpoint lands, replace the body only:
///
/// ```dart
/// static Future<List<Offering>> search(String query) async {
///   final res = await ApiClient.instance.get('/search', query: {'q': query});
///   final list = res.unwrapData(fallback: 'Search failed')['offerings'] as List? ?? [];
///   return list.map((e) => Offering.fromJson(e)).toList();
/// }
/// ```
///
/// Results reuse the home [Offering] model so a tapped result can navigate to
/// `/menu` exactly like the homepage does.
class SearchApiService {
  static Future<List<Offering>> search(String query) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];

    return _catalog
        .map(Offering.fromJson)
        .where((o) => o.name.toLowerCase().contains(q))
        .toList();
  }

  static const List<Map<String, dynamic>> _catalog = [
    {
      'offeringId': 'svc_deep_clean',
      'name': 'Deep Home Cleaning',
      'imageUrl': '',
      'displayPrice': 1499,
      'rating': 4.8,
      'bookingLabel': '12k booked',
      'subcategoryId': 'sub_cleaning',
    },
    {
      'offeringId': 'svc_bathroom',
      'name': 'Bathroom Cleaning',
      'imageUrl': '',
      'displayPrice': 449,
      'rating': 4.7,
      'bookingLabel': '8k booked',
      'subcategoryId': 'sub_cleaning',
    },
    {
      'offeringId': 'svc_ac',
      'name': 'AC Service & Repair',
      'imageUrl': '',
      'displayPrice': 599,
      'rating': 4.6,
      'bookingLabel': '20k booked',
      'subcategoryId': 'sub_appliance',
    },
    {
      'offeringId': 'svc_sofa',
      'name': 'Sofa & Upholstery Cleaning',
      'imageUrl': '',
      'displayPrice': 1899,
      'rating': 4.5,
      'bookingLabel': '5k booked',
      'subcategoryId': 'sub_cleaning',
    },
    {
      'offeringId': 'svc_plumbing',
      'name': 'Plumbing Repairs',
      'imageUrl': '',
      'displayPrice': 299,
      'rating': 4.4,
      'bookingLabel': '15k booked',
      'subcategoryId': 'sub_repairs',
    },
    {
      'offeringId': 'svc_electrician',
      'name': 'Electrician Visit',
      'imageUrl': '',
      'displayPrice': 249,
      'rating': 4.6,
      'bookingLabel': '18k booked',
      'subcategoryId': 'sub_repairs',
    },
  ];
}
