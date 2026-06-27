import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';

class HomeApiService {
  // GET /homepage?city=&pincode=  (auth required)
  static Future<Map<String, dynamic>> fetchHomepage({
    String city = LocationConfig.city,
    String pincode = LocationConfig.pincode,
  }) async {
    final res = await ApiClient.instance.get(
      '/homepage',
      query: {'city': city, 'pincode': pincode},
    );
    return res.unwrapData(fallback: 'Failed to load homepage');
  }
}
