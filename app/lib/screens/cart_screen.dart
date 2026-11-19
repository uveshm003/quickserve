import 'dart:async';

import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../core/utils/format_utils.dart';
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
  bool _revalidating = false;
  String? _error;
  CartSummary? _summary;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _validateCart();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _validateCart({bool showFullLoader = true}) async {
    try {
      setState(() {
        if (showFullLoader) _loading = true;
        _revalidating = true;
      });

      final summary = await CartApiService.validateCart(CartStateService.items);

      CartStateService.summary = summary;

      if (!mounted) return;

      setState(() {
        _summary = summary;
        _loading = false;
        _revalidating = false;
      });
    } on SessionExpiredException {
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false);
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = friendlyMessage(e);
        _loading = false;
        _revalidating = false;
      });
    }
  }

  /// Bumps the local quantity immediately (so the stepper responds instantly
  /// to every tap) and debounces the network re-validate so a burst of taps
  /// collapses into a single request instead of blanking the screen per tap.
  void _bumpQuantity(ValidatedCartItem item, int delta) {
    if (delta > 0) {
      CartStateService.increaseQuantity(item.offeringId, item.extraId);
    } else {
      CartStateService.decreaseQuantity(item.offeringId, item.extraId);
    }

    if (CartStateService.items.isEmpty) {
      _debounce?.cancel();
      setState(() {
        _summary = null;
        _loading = false;
        _revalidating = false;
      });
      return;
    }

    setState(() {}); // reflect the local quantity change immediately
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () => _validateCart(showFullLoader: false));
  }

  Future<void> _removeItem(ValidatedCartItem item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Remove item?'),
        content: Text('Remove "${item.offeringName}" from your cart?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Remove', style: AppText.title.copyWith(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    CartStateService.deleteItem(item.offeringId, item.extraId);

    if (!mounted) return;

    if (CartStateService.items.isEmpty) {
      setState(() {
        _summary = null;
        _loading = false;
      });
      return;
    }

    await _validateCart(showFullLoader: false);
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

    if (summary == null || summary.items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cart')),
        body: _emptyCart(),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      bottomNavigationBar: PayBar(
        label: 'Total payable',
        amount: summary.finalAmount,
        cta: 'Proceed to pay',
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => CheckoutScreen(summary: summary)));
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
              const Icon(Icons.verified_user_rounded, size: 15, color: AppColors.pine500),
              const SizedBox(width: 6),
              Text('Safe & secure payment', style: AppText.caption),
            ],
          ),
        ],
      ),
    );
  }

  Widget _emptyCart() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: const BoxDecoration(color: AppColors.pine50, shape: BoxShape.circle),
              child: const Icon(Icons.shopping_cart_outlined, color: AppColors.pine600, size: 36),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Your cart is empty', style: AppText.h2),
            const SizedBox(height: AppSpacing.sm),
            Text('Add a service to get started.', textAlign: TextAlign.center, style: AppText.bodyMuted),
            const SizedBox(height: AppSpacing.xl),
            OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Browse services')),
          ],
        ),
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(item.offeringName, style: AppText.title.copyWith(fontSize: 16)),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                onTap: () => _removeItem(item),
                child: const Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: Icon(Icons.delete_outline_rounded, size: 20, color: AppColors.slate),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(item.offeringExtraLabel, style: AppText.bodyMuted),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              _Stepper(quantity: item.quantity, onAdd: () => _bumpQuantity(item, 1), onRemove: () => _bumpQuantity(item, -1)),
              const Spacer(),
              Text(formatCurrency(item.finalPrice), style: AppText.mono(16, w: FontWeight.w600)),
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
            Text(label, style: bold ? AppText.title.copyWith(fontSize: 16) : AppText.bodyMuted),
            const Spacer(),
            Text(
              value,
              style: AppText.mono(bold ? 17 : 14, w: bold ? FontWeight.w600 : FontWeight.w500, color: bold ? AppColors.ink : AppColors.slate),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(color: AppColors.sand, borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: Column(
        children: [
          row('Item total', formatCurrency(summary.itemTotal)),
          row('Taxes & fees', formatCurrency(summary.totalTax)),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Divider(),
          ),
          row('Total', formatCurrency(summary.finalAmount), bold: true),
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
  const _Stepper({required this.quantity, required this.onAdd, required this.onRemove});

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
