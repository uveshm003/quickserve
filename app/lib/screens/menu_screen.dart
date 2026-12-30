import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/session.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../core/utils/format_utils.dart';
import '../core/utils/json_utils.dart';
import '../models/menu_models.dart';
import '../services/cart_state_service.dart';
import '../services/menu_api_service.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_states.dart';
import '../widgets/menu/add_to_cart_sheet.dart';
import '../widgets/menu/offering_card.dart';
import '../widgets/menu/offering_detail_sheet.dart';
import '../widgets/pay_bar.dart';

/// The services in one subcategory. Route arguments: `{'id': subcategoryId, 'name': title}`.
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  bool _started = false;
  String _subcategoryId = '';
  String _title = 'Services';
  String? _error;
  MenuResponse? _menu;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final args = asJson(ModalRoute.of(context)?.settings.arguments);
    _subcategoryId = asString(args['id']);
    _title = asString(args['name'], 'Services');
    _load();
  }

  Future<void> _load() async {
    if (_subcategoryId.isEmpty) {
      setState(() => _error = 'This service is not available right now.');
      return;
    }
    try {
      final menu = await MenuApiService.fetchMenu(_subcategoryId);
      if (!mounted) return;
      setState(() {
        _menu = menu;
        _error = null;
      });
    } on SessionExpiredException {
      if (mounted) goToLogin(context);
    } catch (e) {
      if (!mounted) return;
      if (_menu != null) {
        showMessage(context, friendlyMessage(e));
      } else {
        setState(() => _error = friendlyMessage(e));
      }
    }
  }

  void _retry() {
    setState(() => _error = null);
    _load();
  }

  Future<void> _add(MenuOffering offering) async {
    if (offering.extras.isEmpty) return;

    var extra = offering.extras.first;
    if (offering.extras.length > 1) {
      final chosen = await showModalBottomSheet<ExtraOption>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => AddToCartSheet(name: offering.name, extras: offering.extras),
      );
      if (chosen == null || !mounted) return;
      extra = chosen;
    }

    // One visit covers one kind of service. Asked last, so backing out never empties the cart.
    if (CartStateService.hasItems() && !CartStateService.canAddToSubcategory(_subcategoryId)) {
      final replace = await confirmDialog(
        context,
        title: 'Start a new cart?',
        body: 'Your cart has services from another category, and one booking covers one category. Adding this empties the cart first.',
        action: 'Start new cart',
      );
      if (!replace || !mounted) return;
      CartStateService.clearCart();
    }

    setState(() => CartStateService.addItem(offering, extra, _subcategoryId));
  }

  Future<void> _showDetails(MenuOffering offering) async {
    final add = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => OfferingDetailSheet(offering: offering),
    );
    if (add == true && mounted) await _add(offering);
  }

  Future<void> _openCart() async {
    await Navigator.pushNamed(context, '/cart');
    // Quantities may have changed there.
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final menu = _menu;
    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      bottomNavigationBar: CartStateService.hasItems()
          ? PayBar(
              label: '${formatCount(CartStateService.itemCount(), 'item')}, before tax',
              amount: CartStateService.subtotal(),
              cta: 'View cart',
              onPressed: _openCart,
            )
          : null,
      body: _error != null
          ? AppErrorView(message: _error!, onRetry: _subcategoryId.isEmpty ? null : _retry)
          : menu == null
          ? const AppLoader()
          : menu.offerings.isEmpty
          ? const EmptyState(
              icon: Icons.home_repair_service_outlined,
              title: 'Nothing to book here yet',
              message: 'Check back soon, or try another category.',
            )
          : RefreshIndicator(
              onRefresh: _load,
              color: AppColors.ink,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: menu.offerings.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                itemBuilder: (_, i) {
                  final offering = menu.offerings[i];
                  return OfferingCard(
                    offering: offering,
                    inCart: CartStateService.countOf(offering.id),
                    onAdd: () => _add(offering),
                    onViewDetails: () => _showDetails(offering),
                  );
                },
              ),
            ),
    );
  }
}
