import '../core/network/api_client.dart';
import '../models/menu_models.dart';

class MenuApiService {
  // GET /menu?subcategoryId=  (auth required)
  static Future<MenuResponse> fetchMenu(String subcategoryId) async {
    final res = await ApiClient.instance.get(
      '/menu',
      query: {'subcategoryId': subcategoryId},
    );
    return MenuResponse.fromJson(
      res.unwrapData(fallback: 'Failed to load menu'),
    );
  }
}
