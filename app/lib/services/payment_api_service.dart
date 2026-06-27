import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/payment_models.dart';

class PaymentApiService {
  // GET /payments/options  (auth required)
  // Note: this endpoint has no {success, data} envelope — it returns
  // { "options": [...] } and is considered successful only on 200.
  static Future<List<PaymentOption>> getPaymentOptions() async {
    final res = await ApiClient.instance.get('/payments/options');

    if (res.statusCode != 200) {
      throw ApiException('Unable to fetch payment options', res.statusCode);
    }

    final options =
        (res.body is Map ? res.body['options'] as List? : null) ?? [];
    return options.map((e) => PaymentOption.fromJson(e)).toList();
  }
}
