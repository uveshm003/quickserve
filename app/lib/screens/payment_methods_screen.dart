import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/session.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../models/saved_payment_models.dart';
import '../services/saved_payment_service.dart';
import '../widgets/app_card.dart';
import '../widgets/app_states.dart';

/// Payment methods used before. New ones are entered in Razorpay's own checkout.
class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  String? _error;
  List<SavedPaymentMethod>? _methods;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_error != null) setState(() => _error = null);
    try {
      final methods = await SavedPaymentService.fetchMethods();
      if (mounted) setState(() => _methods = methods);
    } on SessionExpiredException {
      if (mounted) goToLogin(context);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyMessage(e));
    }
  }

  static IconData _icon(String type) => switch (type) {
    'upi' => Icons.account_balance_outlined,
    'card' => Icons.credit_card,
    _ => Icons.account_balance_wallet_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final methods = _methods;
    return Scaffold(
      appBar: AppBar(title: const Text('Payment methods')),
      body: _error != null
          ? AppErrorView(message: _error!, onRetry: _load)
          : methods == null
          ? const AppLoader()
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                for (final method in methods)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: AppCard(
                      child: Row(
                        children: [
                          IconPlate(_icon(method.type)),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(method.title, style: AppText.title),
                                Text(method.subtitle, style: AppText.caption),
                              ],
                            ),
                          ),
                          if (method.isDefault) const AppTag('Default'),
                        ],
                      ),
                    ),
                  ),
                Text('To use another card or UPI ID, enter it when you pay for a booking.', style: AppText.bodyMuted),
              ],
            ),
    );
  }
}
