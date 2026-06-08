class CartItem {
  final String offeringId;
  final String offeringName;
  final String offeringExtraLabel;
  final String extraId;
  int quantity;

  CartItem({
    required this.offeringId,
    required this.offeringName,
    required this.offeringExtraLabel,
    required this.extraId,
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

  factory ValidatedCartItem.fromJson(
      Map<String, dynamic> json,
      ) {
    return ValidatedCartItem(
      offeringId: json['offeringId'] ?? '',
      offeringName: json['offeringName'] ?? '',
      offeringExtraLabel:
      json['offeringExtraLabel'] ?? '',
      extraId: json['extraId'] ?? '',
      quantity: json['quantity'] ?? 0,
      unitPrice: json['unitPrice'] ?? 0,
      totalPrice: json['totalPrice'] ?? 0,
      tax: json['tax'] ?? 0,
      finalPrice: json['finalPrice'] ?? 0,
    );
  }
}

class CartSummary {
  final List<ValidatedCartItem> items;
  final int itemTotal;
  final int totalTax;
  final int finalAmount;

  CartSummary({
    required this.items,
    required this.itemTotal,
    required this.totalTax,
    required this.finalAmount,
  });

  factory CartSummary.fromJson(
      Map<String, dynamic> json,
      ) {
    return CartSummary(
      items: (json['items'] as List? ?? [])
          .map(
            (e) => ValidatedCartItem.fromJson(e),
      )
          .toList(),
      itemTotal: json['itemTotal'] ?? 0,
      totalTax: json['totalTax'] ?? 0,
      finalAmount: json['finalAmount'] ?? 0,
    );
  }
}