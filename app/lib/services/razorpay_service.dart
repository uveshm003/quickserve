import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

/// Result of a Razorpay checkout attempt.
class RazorpayResult {
  final bool success;
  final String? paymentId;
  final String? orderId;
  final String? signature;
  final String? walletName;
  final String? error;

  const RazorpayResult({required this.success, this.paymentId, this.orderId, this.signature, this.walletName, this.error});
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
  String? _orderId;

  RazorpayService() {
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _onExternalWallet);
    // What the SDK sends for an answer it does not know.
    _razorpay.on('error', _onError);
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
    _orderId = orderId;

    final options = <String, dynamic>{
      'key': keyId,
      'amount': amountPaise,
      'currency': currency,
      'name': name,
      'description': description,
      'order_id': ?orderId,
      'theme': {'color': '#00566B'}, // AppColors.petrol
      'prefill': {if (contact != null && contact.isNotEmpty) 'contact': contact, if (email != null && email.isNotEmpty) 'email': email},
    };

    // The SDK's `open` cannot be awaited, so a failure in it would leave checkout waiting for ever.
    runZonedGuarded(() => _razorpay.open(options), (error, _) {
      debugPrint('Razorpay did not open: $error');
      _complete(const RazorpayResult(success: false, error: 'The payment page did not open. Try again, or pick another way to pay.'));
    });
    return _completer!.future;
  }

  void _onSuccess(PaymentSuccessResponse r) {
    // The SDK also hands over the answer to an earlier payment, if the app was closed during it.
    if (_orderId != null && r.orderId != null && r.orderId != _orderId) return;
    _complete(RazorpayResult(success: true, paymentId: r.paymentId, orderId: r.orderId, signature: r.signature));
  }

  void _onError(PaymentFailureResponse r) {
    // The SDK's own message is often raw JSON, so say it plainly.
    final cancelled = r.code == Razorpay.PAYMENT_CANCELLED;
    _complete(RazorpayResult(success: false, error: cancelled ? 'Payment cancelled' : 'The payment did not go through'));
  }

  void _onExternalWallet(ExternalWalletResponse r) {
    // Razorpay hands external wallets back to the app to complete, which it does not support.
    final wallet = r.walletName ?? 'That wallet';
    _complete(RazorpayResult(success: false, walletName: r.walletName, error: '$wallet is not supported yet. Pick another way to pay.'));
  }

  void _complete(RazorpayResult result) {
    if (_completer?.isCompleted == false) {
      _completer!.complete(result);
    }
  }

  void dispose() => _razorpay.clear();
}
