import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../models/menu_models.dart';
import '../services/cart_state_service.dart';
import '../services/menu_api_service.dart';
import '../widgets/app_states.dart';
import '../widgets/menu/add_to_cart_sheet.dart';
import '../widgets/menu/offering_card.dart';
import '../widgets/menu/offering_detail_sheet.dart';
import '../widgets/pay_bar.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  bool _loading = true;
  String? _error;
  MenuResponse? _menu;
  bool _loaded = false;

  Future<void> _loadMenu() async {
    try {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

      final subcategoryId = args?['id'];

      if (subcategoryId == null) {
        throw Exception('Subcategory Id missing');
      }

      final menu = await MenuApiService.fetchMenu(subcategoryId);

      if (!mounted) return;

      setState(() {
        _menu = menu;
        _loading = false;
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
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_loaded) {
      _loaded = true;
      _loadMenu();
    }
  }

  Future<void> _handleAdd(MenuOffering offering) async {
    final subcategoryId = _menu!.subcategoryId;

    if (!CartStateService.canAddToSubcategory(subcategoryId) && CartStateService.hasItems()) {
      final shouldClear = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Replace Cart?'),
            content: const Text('You already have services from another category in your cart. Clear cart and continue?'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context, false);
                },
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, true);
                },
                child: const Text('Clear Cart'),
              ),
            ],
          );
        },
      );

      if (shouldClear != true) {
        return;
      }

      await CartStateService.clearCart();
    }

    if (offering.extras.length == 1) {
      CartStateService.addItem(offering, offering.extras.first, subcategoryId);

      setState(() {});

      return;
    }

    if (!mounted) return;

    final selectedExtra = await showModalBottomSheet<ExtraOption>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AddToCartSheet(extras: offering.extras),
    );

    if (selectedExtra == null) {
      return;
    }

    CartStateService.addItem(offering, selectedExtra, subcategoryId);

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    final title = args?['name'] ?? 'Services';

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const AppLoader(),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: AppErrorView(
          message: _error!,
          onRetry: () {
            setState(() {
              _loading = true;
              _error = null;
            });
            _loadMenu();
          },
        ),
      );
    }

    if (_menu!.offerings.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: _emptyOfferings(),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(title)),

      bottomNavigationBar: CartStateService.hasItems()
          ? PayBar(
              label: '${CartStateService.itemCount()} item(s)',
              amount: _localSubtotal(),
              cta: 'Checkout',
              onPressed: () => Navigator.pushNamed(context, '/cart'),
            )
          : null,

      body: RefreshIndicator(
        onRefresh: _loadMenu,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: _menu!.offerings.length,
          itemBuilder: (context, index) {
            final offering = _menu!.offerings[index];

            return Column(
              children: [
                OfferingCard(
                  offering: offering,

                  onAdd: () async {
                    await _handleAdd(offering);
                  },

                  onViewDetails: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      useSafeArea: true,
                      builder: (_) => OfferingDetailSheet(offering: offering),
                    );
                  },
                ),

                if (CartStateService.items.where((item) => item.offeringId == offering.id).isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'Added (${CartStateService.items.where((item) => item.offeringId == offering.id).fold(0, (sum, item) => sum + item.quantity)})',
                        style: AppText.caption.copyWith(color: AppColors.success, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _emptyOfferings() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: const BoxDecoration(color: AppColors.pine50, shape: BoxShape.circle),
              child: const Icon(Icons.inbox_outlined, color: AppColors.pine600, size: 36),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('No services available here right now', style: AppText.h2, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Text('Check back soon, or try another category.', textAlign: TextAlign.center, style: AppText.bodyMuted),
          ],
        ),
      ),
    );
  }

  /// Sums local cart-item quantities against this subcategory's known
  /// prices. Cart is single-subcategory at a time (see
  /// [CartStateService.canAddToSubcategory]), so every item here should
  /// match an offering/extra already loaded on this screen.
  int _localSubtotal() {
    var total = 0;
    for (final item in CartStateService.items) {
      for (final offering in _menu!.offerings) {
        if (offering.id != item.offeringId) continue;
        for (final extra in offering.extras) {
          if (extra.priceId == item.extraId) {
            total += extra.price * item.quantity;
          }
        }
      }
    }
    return total;
  }
}
