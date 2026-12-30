import '../core/network/api_client.dart';
import '../core/utils/json_utils.dart';
import '../models/payment_models.dart';

class PaymentApiService {
  // GET /payments/options  (auth required)
  // Note: this endpoint has no {success, data} envelope — it returns
  // { "options": [...] } and is considered successful only on 200.
  static Future<List<PaymentOption>> getPaymentOptions() async {
    final res = await ApiClient.instance.get('/payments/options');

    if (res.statusCode != 200) {
      throw res.error('Could not load payment options');
    }

    return asListOf(asJson(res.body)['options'], PaymentOption.fromJson);
  }
}
