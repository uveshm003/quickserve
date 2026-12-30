import '../core/utils/json_utils.dart';

class PaymentOption {
  final String code;
  final String displayName;
  final bool enabled;

  PaymentOption({required this.code, required this.displayName, required this.enabled});

  factory PaymentOption.fromJson(Map<String, dynamic> json) {
    return PaymentOption(code: asString(json['code']), displayName: asString(json['displayName']), enabled: json['enabled'] == true);
  }
}
