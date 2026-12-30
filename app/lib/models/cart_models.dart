import '../core/utils/json_utils.dart';

class CartItem {
  final String offeringId;
  final String offeringName;
  final String offeringExtraLabel;
  final String extraId;

  /// Menu price, for the running total before the server prices the cart. Not sent.
  final int unitPrice;
  int quantity;

  CartItem({
    required this.offeringId,
    required this.offeringName,
    required this.offeringExtraLabel,
    required this.extraId,
    required this.unitPrice,
    required this.quantity,
  });

  Map<String, dynamic> toJson() {
    return {
      'offeringId': offeringId,
      'offeringName': offeringName,
      'offeringExtraLabel': offeringExtraLabel,
      'extraId': extraId,
      'quantity': quantity,
    };
  }
}

class ValidatedCartItem {
  final String offeringId;
  final String offeringName;
  final String offeringExtraLabel;
  final String extraId;
  final int quantity;
  final int unitPrice;
  final int totalPrice;
  final int tax;
  final int finalPrice;

  ValidatedCartItem({
    required this.offeringId,
    required this.offeringName,
    required this.offeringExtraLabel,
    required this.extraId,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.tax,
    required this.finalPrice,
  });

  factory ValidatedCartItem.fromJson(Map<String, dynamic> json) {
    return ValidatedCartItem(
      offeringId: asString(json['offeringId']),
      offeringName: asString(json['offeringName']),
      offeringExtraLabel: asString(json['offeringExtraLabel']),
      extraId: asString(json['extraId']),
      quantity: asInt(json['quantity']),
      unitPrice: asInt(json['unitPrice']),
      totalPrice: asInt(json['totalPrice']),
      tax: asInt(json['tax']),
      finalPrice: asInt(json['finalPrice']),
    );
  }
}

class CartSummary {
  final List<ValidatedCartItem> items;
  final int itemTotal;
  final int totalTax;
  final int finalAmount;

  CartSummary({required this.items, required this.itemTotal, required this.totalTax, required this.finalAmount});

  factory CartSummary.fromJson(Map<String, dynamic> json) {
    return CartSummary(
      items: asListOf(json['items'], ValidatedCartItem.fromJson),
      itemTotal: asInt(json['itemTotal']),
      totalTax: asInt(json['totalTax']),
      finalAmount: asInt(json['finalAmount']),
    );
  }
}
