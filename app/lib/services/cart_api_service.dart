import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/cart_models.dart';

class CartApiService {
  // POST /cart/validate?city=&pincode=  (auth required)
  static Future<CartSummary> validateCart(List<CartItem> items) async {
    final res = await ApiClient.instance.post(
      '/cart/validate',
      query: {
        'city': LocationConfig.city,
        'pincode': LocationConfig.pincode,
      },
      body: items.map((e) => e.toJson()).toList(),
    );
    return CartSummary.fromJson(
      res.unwrapData(fallback: 'Cart validation failed'),
    );
  }
}
