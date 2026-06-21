import 'dart:async';

import 'package:razorpay_flutter/razorpay_flutter.dart';

/// Result of a Razorpay checkout attempt.
class RazorpayResult {
  final bool success;
  final String? paymentId;
  final String? orderId;
  final String? signature;
  final String? walletName;
  final String? error;

  const RazorpayResult({
    required this.success,
    this.paymentId,
    this.orderId,
    this.signature,
    this.walletName,
    this.error,
  });
}

/// Thin Future-based wrapper around the event-driven `razorpay_flutter` SDK.
///
/// Production flow this is built for:
///   1. backend creates a Razorpay order  → returns { key, razorpayOrderId, amount }
///   2. [open] launches the Razorpay sheet with that order id
///   3. on success, hand `paymentId`/`orderId`/`signature` back to the backend to verify
///
/// Construct one instance, [open] as many times as needed, then [dispose].
class RazorpayService {
  final Razorpay _razorpay = Razorpay();
  Completer<RazorpayResult>? _completer;

  RazorpayService() {
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _onExternalWallet);
  }

  /// Opens the Razorpay checkout sheet and completes when the user finishes.
  ///
  /// [amountPaise] is the amount in the smallest currency unit (₹1 = 100).
  /// [orderId] is the Razorpay order id from the backend (strongly recommended;
  /// required in live mode).
  Future<RazorpayResult> open({
    required String keyId,
    required int amountPaise,
    String? orderId,
    String name = 'QuickServe',
    String description = 'Home service booking',
    String? contact,
    String? email,
    String currency = 'INR',
  }) {
    // Guard against overlapping opens.
    if (_completer?.isCompleted == false) {
      return _completer!.future;
    }
    _completer = Completer<RazorpayResult>();

    final options = <String, dynamic>{
      'key': keyId,
      'amount': amountPaise,
      'currency': currency,
      'name': name,
      'description': description,
      'order_id': ?orderId,
      'theme': {'color': '#137E5E'}, // QuickServe pine
      'prefill': {
        if (contact != null && contact.isNotEmpty) 'contact': contact,
        if (email != null && email.isNotEmpty) 'email': email,
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      _complete(RazorpayResult(success: false, error: e.toString()));
    }
    return _completer!.future;
  }

  void _onSuccess(PaymentSuccessResponse r) {
    _complete(RazorpayResult(
      success: true,
      paymentId: r.paymentId,
      orderId: r.orderId,
      signature: r.signature,
    ));
  }

  void _onError(PaymentFailureResponse r) {
    _complete(RazorpayResult(
      success: false,
      error: r.message ?? 'Payment failed (code ${r.code})',
    ));
  }

  void _onExternalWallet(ExternalWalletResponse r) {
    // The user chose an external wallet; the actual result still arrives via
    // the success/error events, so just record the wallet name.
    _complete(RazorpayResult(success: false, walletName: r.walletName));
  }

  void _complete(RazorpayResult result) {
    if (_completer?.isCompleted == false) {
      _completer!.complete(result);
    }
  }

  void dispose() => _razorpay.clear();
}
