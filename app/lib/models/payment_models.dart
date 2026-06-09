class PaymentOption {
  final String code;
  final String displayName;
  final bool enabled;

  PaymentOption({
    required this.code,
    required this.displayName,
    required this.enabled,
  });

  factory PaymentOption.fromJson(
      Map<String, dynamic> json,
      ) {
    return PaymentOption(
      code: json['code'] ?? '',
      displayName: json['displayName'] ?? '',
      enabled: json['enabled'] ?? false,
    );
  }
}