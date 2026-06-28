import '../core/network/api_client.dart';
import '../models/cart_models.dart';
import 'location_service.dart';

class CartApiService {
  // POST /cart/validate?city=&pincode=  (auth required)
  static Future<CartSummary> validateCart(List<CartItem> items) async {
    final res = await ApiClient.instance.post(
      '/cart/validate',
      query: {
        'city': LocationService.city,
        'pincode': LocationService.pincode,
      },
      body: items.map((e) => e.toJson()).toList(),
    );
    return CartSummary.fromJson(
      res.unwrapData(fallback: 'Cart validation failed'),
    );
  }
}
