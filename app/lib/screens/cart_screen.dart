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
import '../widgets/app_feedback.dart';
import '../widgets/app_states.dart';
import '../widgets/dock.dart';
import '../widgets/panel.dart';
import '../widgets/quantity_control.dart';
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
          title: 'Your cart is empty',
          message: 'Add a service and it will show up here.',
          action: FilledButton(onPressed: () => Navigator.maybePop(context), child: const Text('Find a service')),
        ),
      );
    }
    if (summary == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cart')),
        body: _error == null
            ? const RowsLoader(rows: 3)
            : AppErrorView(
                message: _error!,
                onRetry: _price,
                secondary: TextButton(onPressed: _emptyCart, child: const Text('Empty the cart')),
              ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      bottomNavigationBar: Dock(
        amount: summary.finalAmount,
        note: '${formatCount(CartStateService.itemCount(), 'service')}, with tax',
        action: 'Choose a time',
        busy: _pricing,
        onPressed: _error != null || summary.items.isEmpty
            ? null
            : () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => CheckoutScreen(summary: summary))),
      ),
      body: PanelList(
        children: [
          if (_error != null) ProblemPanel(message: 'The total is out of date. ${_error!}', onRetry: _price),
          Panel.rows(
            child: LinedRows(
              children: [
                for (final item in items)
                  _CartRow(
                    item: item,
                    priced: _priced(item),
                    pricing: _pricing || _error != null,
                    onChange: (delta) => _change(item, delta),
                    onRemove: () => _remove(item),
                  ),
              ],
            ),
          ),
          Panel.rows(
            child: Column(
              children: [
                ValueRow('Services', formatCurrency(summary.itemTotal), valueStyle: AppText.figures(17)),
                ValueRow('Tax', formatCurrency(summary.totalTax), valueStyle: AppText.figures(17)),
                ValueRow('Total', formatCurrency(summary.finalAmount), labelStyle: AppText.title, valueStyle: AppText.figures(20)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CartRow extends StatelessWidget {
  final CartItem item;
  final ValidatedCartItem? priced;
  final bool pricing;
  final ValueChanged<int> onChange;
  final VoidCallback onRemove;

  const _CartRow({required this.item, required this.priced, required this.pricing, required this.onChange, required this.onRemove});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.offeringName, style: AppText.title),
                  Text(item.offeringExtraLabel, style: AppText.bodyMuted),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Text(
              priced == null ? 'Not available' : formatCurrency(priced!.totalPrice),
              style: AppText.figures(18, color: pricing ? AppColors.inkSoft : AppColors.ink),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Lines the word up with the text above it.
              Transform.translate(
                offset: const Offset(-AppSpacing.sm, 0),
                child: TextButton(
                  onPressed: onRemove,
                  child: Text('Remove', semanticsLabel: 'Remove ${item.offeringName}'),
                ),
              ),
              QuantityControl(quantity: item.quantity, name: '${item.offeringName}, ${item.offeringExtraLabel}', onChange: onChange),
            ],
          ),
        ),
      ],
    ),
  );
}
