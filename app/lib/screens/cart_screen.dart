import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/theme/app_theme.dart';
import '../models/cart_models.dart';
import '../services/cart_api_service.dart';
import '../services/cart_state_service.dart';
import '../widgets/app_states.dart';
import '../widgets/pay_bar.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _loading = true;
  String? _error;
  CartSummary? _summary;

  @override
  void initState() {
    super.initState();
    _validateCart();
  }

  Future<void> _validateCart() async {
    try {
      setState(() {
        _loading = true;
      });

      final summary = await CartApiService.validateCart(
        CartStateService.items,
      );

      CartStateService.summary = summary;

      if (!mounted) return;

      setState(() {
        _summary = summary;
        _loading = false;
      });
    } on SessionExpiredException {
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false);
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e is ApiException ? e.message : e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _increase(
      ValidatedCartItem item,
      ) async {
    CartStateService.increaseQuantity(
      item.offeringId,
      item.extraId,
    );

    await _validateCart();
  }

  Future<void> _decrease(
      ValidatedCartItem item,
      ) async {
    CartStateService.decreaseQuantity(
      item.offeringId,
      item.extraId,
    );

    if (CartStateService.items.isEmpty) {
      if (!mounted) return;
      Navigator.pop(context);
      return;
    }

    await _validateCart();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cart')),
        body: const AppLoader(),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cart')),
        body: AppErrorView(message: _error!, onRetry: _validateCart),
      );
    }

    final summary = _summary;

    if (summary == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cart')),
        body: const Center(child: Text('Cart is empty')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      bottomNavigationBar: PayBar(
        label: 'Total payable',
        amount: summary.finalAmount,
        cta: 'Proceed to pay',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CheckoutScreen(summary: summary),
            ),
          );
        },
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          ...summary.items.map((item) => _cartItem(item)),
          const SizedBox(height: AppSpacing.xs),
          _summaryCard(summary),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.verified_user_rounded,
                  size: 15, color: AppColors.pine500),
              const SizedBox(width: 6),
              Text('Safe & secure payment', style: AppText.caption),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cartItem(ValidatedCartItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.stone),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.offeringName, style: AppText.title.copyWith(fontSize: 16)),
          const SizedBox(height: AppSpacing.xs),
          Text(item.offeringExtraLabel, style: AppText.bodyMuted),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              _Stepper(
                quantity: item.quantity,
                onAdd: () => _increase(item),
                onRemove: () => _decrease(item),
              ),
              const Spacer(),
              Text('₹${item.finalPrice}',
                  style: AppText.mono(16, w: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(CartSummary summary) {
    Widget row(String label, String value, {bool bold = false}) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Text(label,
                style: bold
                    ? AppText.title.copyWith(fontSize: 16)
                    : AppText.bodyMuted),
            const Spacer(),
            Text(value,
                style: AppText.mono(bold ? 17 : 14,
                    w: bold ? FontWeight.w600 : FontWeight.w500,
                    color: bold ? AppColors.ink : AppColors.slate)),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        children: [
          row('Item total', '₹${summary.itemTotal}'),
          row('Taxes & fees', '₹${summary.totalTax}'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Divider(),
          ),
          row('Total', '₹${summary.finalAmount}', bold: true),
        ],
      ),
    );
  }
}

/// Compact pill quantity stepper.
class _Stepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  const _Stepper({
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.pine50,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.pine200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _btn(Icons.remove_rounded, onRemove),
          SizedBox(
            width: 32,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: AppText.title.copyWith(color: AppColors.pine700),
            ),
          ),
          _btn(Icons.add_rounded, onAdd),
        ],
      ),
    );
  }

  Widget _btn(IconData icon, VoidCallback onTap) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(icon, size: 18, color: AppColors.pine700),
      ),
    );
  }
}

