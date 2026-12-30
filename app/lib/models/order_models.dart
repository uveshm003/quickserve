import '../core/utils/json_utils.dart';

/// What `POST /orders/place` returns.
class PlacedOrder {
  final String orderId;
  final int finalAmount; // rupees

  /// Null when the server does not say; the payment method decides then.
  final bool? paymentRequired;
  final String razorpayOrderId;
  final String razorpayKey;

  const PlacedOrder({required this.orderId, required this.finalAmount, this.paymentRequired, this.razorpayOrderId = '', this.razorpayKey = ''});

  factory PlacedOrder.fromJson(Json json) => PlacedOrder(
    orderId: asString(json['orderId']),
    finalAmount: asInt(json['finalAmount']),
    paymentRequired: json['paymentRequired'] is bool ? json['paymentRequired'] as bool : null,
    razorpayOrderId: asString(json['razorpayOrderId']),
    razorpayKey: asString(json['razorpayKey']),
  );
}
