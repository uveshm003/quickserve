import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/theme/app_theme.dart';
import '../models/saved_payment_models.dart';
import '../services/saved_payment_service.dart';
import '../widgets/app_states.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  bool _loading = true;
  String? _error;
  List<SavedPaymentMethod> _methods = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final methods = await SavedPaymentService.fetchMethods();
      if (!mounted) return;
      setState(() {
        _methods = methods;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is ApiException ? e.message : e.toString();
        _loading = false;
      });
    }
  }

  void _comingSoon() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
          const SnackBar(content: Text('Adding payment methods — coming soon')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Methods')),
      body: _loading
          ? const AppLoader()
          : _error != null
              ? AppErrorView(message: _error!, onRetry: _load)
              : ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    ..._methods.map((m) => Padding(
                          padding:
                              const EdgeInsets.only(bottom: AppSpacing.md),
                          child: _MethodCard(m),
                        )),
                    const SizedBox(height: AppSpacing.sm),
                    OutlinedButton.icon(
                      onPressed: _comingSoon,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add payment method'),
                    ),
                  ],
                ),
    );
  }
}

class _MethodCard extends StatelessWidget {
  final SavedPaymentMethod method;
  const _MethodCard(this.method);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
            color: method.isDefault ? AppColors.pine300 : AppColors.stone,
            width: method.isDefault ? 1.5 : 1),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.pine50,
            child: Icon(_icon(method.type), color: AppColors.pine600, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(method.title,
                    style: AppText.title, overflow: TextOverflow.ellipsis),
                Text(method.subtitle, style: AppText.caption),
              ],
            ),
          ),
          if (method.isDefault)
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.pine50,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text('Default',
                  style: AppText.caption.copyWith(
                      color: AppColors.pine700,
                      fontWeight: FontWeight.w700,
                      fontSize: 11)),
            ),
        ],
      ),
    );
  }

  IconData _icon(String type) {
    switch (type) {
      case 'upi':
        return Icons.account_balance_wallet_rounded;
      case 'card':
        return Icons.credit_card_rounded;
      default:
        return Icons.payments_rounded;
    }
  }
}
