import 'dart:async';

import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/session.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../core/utils/format_utils.dart';
import '../models/cart_models.dart';
import '../services/cart_api_service.dart';
import '../services/cart_state_service.dart';
import '../widgets/app_card.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_states.dart';
import '../widgets/pay_bar.dart';
import 'checkout_screen.dart';

/// The cart, priced by the server. Paying is possible only while the price on screen matches the
/// quantities on screen.
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  CartSummary? _summary;
  String? _error;

  /// True from the moment a quantity changes until the server has priced it.
  bool _pricing = true;
  Timer? _debounce;

  /// Counts requests, so a slow answer for older quantities never replaces a newer one.
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _price();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _price() async {
    _debounce?.cancel();
    final request = ++_request;
    if (!CartStateService.hasItems()) {
      setState(() {
        _summary = null;
        _error = null;
        _pricing = false;
      });
      return;
    }

    setState(() {
      _pricing = true;
      _error = null;
    });
    try {
      final summary = await CartApiService.validateCart(List.of(CartStateService.items));
      if (!mounted || request != _request) return;
      CartStateService.summary = summary;
      setState(() {
        _summary = summary;
        _pricing = false;
      });
    } on SessionExpiredException {
      if (mounted) goToLogin(context);
    } catch (e) {
      if (!mounted || request != _request) return;
      setState(() {
        _error = friendlyMessage(e);
        _pricing = false;
      });
    }
  }

  /// The new quantity shows at once; a burst of taps is priced in one request.
  void _change(CartItem item, int delta) {
    setState(() {
      if (delta > 0) {
        CartStateService.increaseQuantity(item.offeringId, item.extraId);
      } else {
        CartStateService.decreaseQuantity(item.offeringId, item.extraId);
      }
      _pricing = true;
      _request++;
    });
    _debounce?.cancel();
    if (!CartStateService.hasItems()) {
      _price();
    } else {
      _debounce = Timer(const Duration(milliseconds: 500), _price);
    }
  }

  Future<void> _remove(CartItem item) async {
    final yes = await confirmDialog(
      context,
      title: 'Remove this service?',
      body: '${item.offeringName}, ${item.offeringExtraLabel}',
      action: 'Remove',
      destructive: true,
    );
    if (!yes || !mounted) return;
    CartStateService.deleteItem(item.offeringId, item.extraId);
    await _price();
  }

  Future<void> _emptyCart() async {
    final yes = await confirmDialog(
      context,
      title: 'Empty the cart?',
      body: 'Every service in it is removed.',
      action: 'Empty cart',
      destructive: true,
    );
    if (!yes || !mounted) return;
    CartStateService.clearCart();
    await _price();
  }

  ValidatedCartItem? _priced(CartItem item) => _summary?.items.where((p) => p.offeringId == item.offeringId && p.extraId == item.extraId).firstOrNull;

  @override
  Widget build(BuildContext context) {
    final summary = _summary;
    final items = CartStateService.items;

    if (items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cart')),
        body: EmptyState(
          icon: Icons.shopping_cart_outlined,
          title: 'Your cart is empty',
          message: 'Add a service and it will show up here.',
          action: OutlinedButton(onPressed: () => Navigator.maybePop(context), child: const Text('Find a service')),
        ),
      );
    }
    if (summary == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cart')),
        body: _error == null
            ? const AppLoader()
            : AppErrorView(
                message: _error!,
                onRetry: _price,
                secondary: TextButton(onPressed: _emptyCart, child: const Text('Empty the cart')),
              ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      bottomNavigationBar: PayBar(
        label: 'Total',
        amount: summary.finalAmount,
        cta: 'Choose a time',
        busy: _pricing,
        onPressed: _error != null || summary.items.isEmpty
            ? null
            : () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => CheckoutScreen(summary: summary))),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(color: AppColors.dangerSoft, borderRadius: AppRadius.card),
                child: Row(
                  children: [
                    Expanded(child: Text('The total is out of date. ${_error!}', style: AppText.body)),
                    TextButton(onPressed: _price, child: const Text('Try again')),
                  ],
                ),
              ),
            ),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _CartItemCard(
                item: item,
                priced: _priced(item),
                pricing: _pricing || _error != null,
                onChange: (delta) => _change(item, delta),
                onRemove: () => _remove(item),
              ),
            ),
          AppCard(
            child: Column(
              children: [
                _TotalRow('Services', summary.itemTotal),
                _TotalRow('Tax', summary.totalTax),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Divider(),
                ),
                _TotalRow('Total', summary.finalAmount, strong: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItem item;
  final ValidatedCartItem? priced;
  final bool pricing;
  final ValueChanged<int> onChange;
  final VoidCallback onRemove;

  const _CartItemCard({required this.item, required this.priced, required this.pricing, required this.onChange, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.sm, AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.offeringName, style: AppText.title),
                      Text(item.offeringExtraLabel, style: AppText.bodyMuted),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Remove ${item.offeringName}',
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline, color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: AppSpacing.sm,
              children: [
                _Stepper(quantity: item.quantity, name: item.offeringName, onChange: onChange),
                Text(
                  priced == null ? 'Not available' : formatCurrency(priced!.totalPrice),
                  style: AppText.figures(17, color: pricing ? AppColors.muted : AppColors.ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final int quantity;
  final String name;
  final ValueChanged<int> onChange;
  const _Stepper({required this.quantity, required this.name, required this.onChange});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.lineStrong),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(tooltip: 'One less $name', onPressed: () => onChange(-1), icon: const Icon(Icons.remove, size: 20)),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 28),
            child: Text('$quantity', textAlign: TextAlign.center, style: AppText.figures(17)),
          ),
          IconButton(tooltip: 'One more $name', onPressed: () => onChange(1), icon: const Icon(Icons.add, size: 20)),
        ],
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final int amount;
  final bool strong;
  const _TotalRow(this.label, this.amount, {this.strong = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: strong ? AppText.h2 : AppText.body)),
          Text(formatCurrency(amount), style: AppText.figures(strong ? 20 : 16)),
        ],
      ),
    );
  }
}
