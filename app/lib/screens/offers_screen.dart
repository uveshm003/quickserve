import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/session.dart';
import '../core/utils/error_utils.dart';
import '../models/offer_models.dart';
import '../services/offers_api_service.dart';
import '../widgets/app_states.dart';
import '../widgets/offer_row.dart';
import '../widgets/panel.dart';

class OffersScreen extends StatefulWidget {
  const OffersScreen({super.key});

  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen> {
  String? _error;
  List<Offer>? _offers;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_error != null) setState(() => _error = null);
    try {
      final offers = await OffersApiService.fetchOffers();
      if (mounted) setState(() => _offers = offers);
    } on SessionExpiredException {
      if (mounted) goToLogin(context);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final offers = _offers;
    return Scaffold(
      appBar: AppBar(title: const Text('Offers')),
      body: _error != null
          ? AppErrorView(message: _error!, onRetry: _load)
          : offers == null
          ? const RowsLoader(rows: 3)
          : offers.isEmpty
          ? const EmptyState(title: 'No offers right now', message: 'New ones will show up here.')
          : PanelList(
              children: [
                Panel.rows(child: LinedRows(children: [for (final offer in offers) OfferRow(offer)])),
              ],
            ),
    );
  }
}
