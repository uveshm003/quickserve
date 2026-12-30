import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/network/api_exception.dart';
import '../core/session.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../core/utils/format_utils.dart';
import '../models/offer_models.dart';
import '../services/offers_api_service.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_card.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_states.dart';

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

  Future<void> _copy(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) showMessage(context, '$code copied');
  }

  @override
  Widget build(BuildContext context) {
    final offers = _offers;
    return Scaffold(
      appBar: AppBar(title: const Text('Offers')),
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
      body: _error != null
          ? AppErrorView(message: _error!, onRetry: _load)
          : offers == null
          ? const AppLoader()
          : offers.isEmpty
          ? const EmptyState(icon: Icons.sell_outlined, title: 'No offers right now', message: 'New ones will show up here.')
          : ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: offers.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (_, i) => _OfferCard(offers[i], onCopy: _copy),
            ),
    );
  }
}

/// A coupon: the discount on a yellow stub, the terms beside it.
class _OfferCard extends StatelessWidget {
  final Offer offer;
  final void Function(String code) onCopy;
  const _OfferCard(this.offer, {required this.onCopy});

  @override
  Widget build(BuildContext context) {
    final ends = DateTime.tryParse(offer.validTill);
    return AppCard(
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 96,
              color: AppColors.yellow,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Text(offer.discountLabel, textAlign: TextAlign.center, style: AppText.h2),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(offer.title, style: AppText.title),
                    const SizedBox(height: AppSpacing.xs),
                    Text(offer.description, style: AppText.bodyMuted),
                    if (ends != null) ...[const SizedBox(height: AppSpacing.xs), Text('Until ${formatDate(ends)}', style: AppText.caption)],
                    if (offer.code.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Expanded(child: Text(offer.code, style: AppText.figures(16))),
                          TextButton(onPressed: () => onCopy(offer.code), child: const Text('Copy')),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
