import '../models/offer_models.dart';

/// Offers / coupons data source.
///
/// ⚠️ MOCK: there is no offers backend endpoint yet. Returns canned data so the
/// UI can be built and reviewed now. Signature and return type are final — when
/// the real endpoint lands, replace the body only:
///
/// ```dart
/// static Future<List<Offer>> fetchOffers() async {
///   final res = await ApiClient.instance.get('/offers');
///   final list = res.unwrapData(fallback: 'Failed to load offers')['items'] as List? ?? [];
///   return list.map((e) => Offer.fromJson(e)).toList();
/// }
/// ```
///
/// 401/403 will then flow through the central `SessionExpiredException` handling.
class OffersApiService {
  static Future<List<Offer>> fetchOffers() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    return const [
      {
        'id': 'off_welcome',
        'title': 'Welcome offer',
        'description': 'Flat 20% off on your first home service booking.',
        'code': 'WELCOME20',
        'discountLabel': '20% OFF',
        'validTill': '2026-07-31',
      },
      {
        'id': 'off_ac',
        'title': 'Beat the heat',
        'description': '₹150 off on AC service & repair.',
        'code': 'COOL150',
        'discountLabel': '₹150 OFF',
        'validTill': '2026-07-15',
      },
      {
        'id': 'off_clean',
        'title': 'Sparkling homes',
        'description': '15% off on deep cleaning, no minimum.',
        'code': 'SHINE15',
        'discountLabel': '15% OFF',
        'validTill': '2026-08-10',
      },
    ].map((e) => Offer.fromJson(e)).toList();
  }
}
