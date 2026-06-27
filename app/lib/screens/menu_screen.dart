import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../models/menu_models.dart';
import '../services/cart_state_service.dart';
import '../services/menu_api_service.dart';
import '../widgets/app_states.dart';
import '../widgets/menu/add_to_cart_sheet.dart';
import '../widgets/menu/offering_card.dart';
import '../widgets/menu/offering_detail_sheet.dart';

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
      final args =
      ModalRoute.of(context)?.settings.arguments
      as Map<String, dynamic>?;

      final subcategoryId = args?['id'];

      if (subcategoryId == null) {
        throw Exception('Subcategory Id missing');
      }

      final menu =
      await MenuApiService.fetchMenu(
        subcategoryId,
      );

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
        _error = e is ApiException ? e.message : e.toString();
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

  Future<void> _handleAdd(
      MenuOffering offering,
      ) async {
    final subcategoryId =
        _menu!.subcategoryId;

    if (!CartStateService
        .canAddToSubcategory(
      subcategoryId,
    ) &&
        CartStateService.hasItems()) {
      final shouldClear =
      await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title:
            const Text('Replace Cart?'),
            content: const Text(
              'You already have services from another category in your cart. Clear cart and continue?',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(
                    context,
                    false,
                  );
                },
                child: const Text(
                  'Cancel',
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(
                    context,
                    true,
                  );
                },
                child: const Text(
                  'Clear Cart',
                ),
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
      CartStateService.addItem(
        offering,
        offering.extras.first,
        subcategoryId,
      );

      setState(() {});

      return;
    }

    if (!mounted) return;

    final selectedExtra =
    await showModalBottomSheet<
        ExtraOption>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AddToCartSheet(
        extras: offering.extras,
      ),
    );

    if (selectedExtra == null) {
      return;
    }

    CartStateService.addItem(
      offering,
      selectedExtra,
      subcategoryId,
    );

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final args =
    ModalRoute.of(context)
        ?.settings
        .arguments
    as Map<String, dynamic>?;

    final title =
        args?['name'] ?? 'Services';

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

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),

      bottomNavigationBar:
      CartStateService.hasItems()
          ? Container(
        padding:
        const EdgeInsets
            .all(16),
        child:
        ElevatedButton(
          onPressed: () {
            Navigator
                .pushNamed(
              context,
              '/cart',
            );
          },
          child: Text(
            '${CartStateService.itemCount()} item(s) • Checkout',
          ),
        ),
      )
          : null,

      body: ListView.builder(
        padding:
        const EdgeInsets.all(16),
        itemCount:
        _menu!.offerings.length,
        itemBuilder:
            (context, index) {
          final offering =
          _menu!.offerings[index];

          return Column(
            children: [
              OfferingCard(
                offering: offering,

                onAdd: () async {
                  await _handleAdd(
                    offering,
                  );
                },

                onViewDetails: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled:
                    true,
                    useSafeArea: true,
                    builder: (_) =>
                        OfferingDetailSheet(
                          offering:
                          offering,
                        ),
                  );
                },
              ),

              if (CartStateService.items
                  .where(
                    (item) =>
                item.offeringId ==
                    offering.id,
              )
                  .isNotEmpty)
                Padding(
                  padding:
                  const EdgeInsets
                      .only(
                    bottom: 12,
                  ),
                  child: Align(
                    alignment:
                    Alignment
                        .centerRight,
                    child: Text(
                      'Added (${CartStateService.items.where((item) => item.offeringId == offering.id).fold(0, (sum, item) => sum + item.quantity)})',
                      style:
                      const TextStyle(
                        fontWeight:
                        FontWeight
                            .bold,
                        color: Colors
                            .green,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}