import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/network/api_exception.dart';
import '../core/theme/app_theme.dart';
import '../models/offer_models.dart';
import '../services/offers_api_service.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_states.dart';

class OffersScreen extends StatefulWidget {
  const OffersScreen({super.key});

  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen> {
  bool _loading = true;
  String? _error;
  List<Offer> _offers = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final offers = await OffersApiService.fetchOffers();
      if (!mounted) return;
      setState(() {
        _offers = offers;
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

  void _copyCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Code "$code" copied')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Offers')),
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
      body: _loading
          ? const AppLoader()
          : _error != null
              ? AppErrorView(message: _error!, onRetry: _load)
              : _offers.isEmpty
                  ? _empty()
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      itemCount: _offers.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (_, i) =>
                          _OfferCard(_offers[i], onCopy: _copyCode),
                    ),
    );
  }

  Widget _empty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: const BoxDecoration(
                color: AppColors.saffron50,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.local_offer_rounded,
                  color: AppColors.saffron700, size: 36),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('No offers right now', style: AppText.h2),
            const SizedBox(height: AppSpacing.sm),
            Text('Check back soon for deals on home services.',
                textAlign: TextAlign.center, style: AppText.bodyMuted),
          ],
        ),
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  final Offer offer;
  final void Function(String code) onCopy;
  const _OfferCard(this.offer, {required this.onCopy});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.stone),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.saffron50,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(offer.discountLabel,
                    style: AppText.caption.copyWith(
                        color: AppColors.saffron700,
                        fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (offer.validTill.isNotEmpty)
                Flexible(
                  child: Text('Valid till ${_formatDate(offer.validTill)}',
                      textAlign: TextAlign.right,
                      style: AppText.caption,
                      overflow: TextOverflow.ellipsis),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(offer.title, style: AppText.title),
          const SizedBox(height: AppSpacing.xs),
          Text(offer.description, style: AppText.bodyMuted),
          if (offer.code.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _CodeRow(code: offer.code, onCopy: onCopy),
          ],
        ],
      ),
    );
  }

  /// "2026-07-31" -> "31 Jul 2026"; raw string if unparseable.
  static String _formatDate(String iso) {
    final d = DateTime.tryParse(iso);
    if (d == null) return iso;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}

class _CodeRow extends StatelessWidget {
  final String code;
  final void Function(String code) onCopy;
  const _CodeRow({required this.code, required this.onCopy});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.stone),
      ),
      child: Row(
        children: [
          const Icon(Icons.confirmation_number_outlined,
              size: 18, color: AppColors.pine600),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(code, style: AppText.mono(14, w: FontWeight.w700)),
          ),
          TextButton(
            onPressed: () => onCopy(code),
            child: const Text('Copy'),
          ),
        ],
      ),
    );
  }
}
