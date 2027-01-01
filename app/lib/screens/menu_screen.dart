import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/session.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../core/utils/format_utils.dart';
import '../core/utils/json_utils.dart';
import '../models/menu_models.dart';
import '../services/cart_state_service.dart';
import '../services/location_service.dart';
import '../services/menu_api_service.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_states.dart';
import '../widgets/app_sheet.dart';
import '../widgets/dock.dart';
import '../widgets/menu/offering_detail_sheet.dart';
import '../widgets/menu/offering_panel.dart';
import '../widgets/panel.dart';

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

  Future<void> _change(MenuOffering offering, ExtraOption extra, int delta) async {
    if (CartStateService.getQuantity(offering.id, extra.priceId) > 0) {
      if (delta > 0) {
        CartStateService.increaseQuantity(offering.id, extra.priceId);
      } else {
        CartStateService.decreaseQuantity(offering.id, extra.priceId);
      }
      return;
    }

    // One visit covers one kind of service.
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
    CartStateService.addItem(offering, extra, _subcategoryId);
  }

  void _showDetails(MenuOffering offering) => showAppSheet<void>(
    context,
    title: offering.name,
    builder: (_) => OfferingDetailSheet(offering: offering, onChange: (extra, delta) => _change(offering, extra, delta)),
  );

  @override
  Widget build(BuildContext context) {
    final menu = _menu;
    return Scaffold(
      appBar: AppBar(
        // Two lines, as the name of a service is what the page is about.
        toolbarHeight: 12 + MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.34).scale(50),
        title: Text(_title, maxLines: 2, softWrap: true),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.lg),
            child: Text(LocationService.pincode, style: AppText.caption.copyWith(color: AppColors.onPetrolSoft)),
          ),
        ],
      ),
      bottomNavigationBar: ValueListenableBuilder(
        valueListenable: CartStateService.revision,
        builder: (context, _, _) => CartStateService.hasItems()
            ? Dock(
                amount: CartStateService.subtotal(),
                note: '${formatCount(CartStateService.itemCount(), 'service')}, before tax',
                action: 'View cart',
                onPressed: () => Navigator.pushNamed(context, '/cart'),
              )
            : const SizedBox.shrink(),
      ),
      body: _error != null
          ? AppErrorView(message: _error!, onRetry: _subcategoryId.isEmpty ? null : _retry)
          : menu == null
          ? const RowsLoader()
          : menu.offerings.isEmpty
          ? const EmptyState(title: 'Nothing to book here yet', message: 'Check back soon, or try another category.')
          : PanelList(
              onRefresh: _load,
              children: [
                for (final offering in menu.offerings)
                  OfferingPanel(
                    offering: offering,
                    onChange: (extra, delta) => _change(offering, extra, delta),
                    onDetails: () => _showDetails(offering),
                  ),
              ],
            ),
    );
  }
}
