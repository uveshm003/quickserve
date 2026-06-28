import '../core/network/api_client.dart';
import 'location_service.dart';

class HomeApiService {
  // GET /homepage?city=&pincode=  (auth required)
  // Uses the user's currently selected location (LocationService).
  static Future<Map<String, dynamic>> fetchHomepage({
    String? city,
    String? pincode,
  }) async {
    final res = await ApiClient.instance.get(
      '/homepage',
      query: {
        'city': city ?? LocationService.city,
        'pincode': pincode ?? LocationService.pincode,
      },
    );
    return res.unwrapData(fallback: 'Failed to load homepage');
  }
}
