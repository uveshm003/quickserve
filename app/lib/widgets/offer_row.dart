import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/format_utils.dart';
import '../models/offer_models.dart';
import 'app_feedback.dart';

/// An offer: what it gives, until when, and its code to copy.
class OfferRow extends StatelessWidget {
  final Offer offer;
  const OfferRow(this.offer, {super.key});

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: offer.code));
    if (context.mounted) showMessage(context, '${offer.code} copied');
  }

  @override
  Widget build(BuildContext context) {
    final ends = DateTime.tryParse(offer.validTill);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.sm, AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(offer.title, style: AppText.title),
                Text(offer.description, style: AppText.body),
                Text(
                  [if (offer.code.isNotEmpty) 'Code ${offer.code}', if (ends != null) 'until ${formatDate(ends)}'].join(', '),
                  style: AppText.caption,
                ),
              ],
            ),
          ),
          if (offer.code.isNotEmpty) TextButton(onPressed: () => _copy(context), child: const Text('Copy')),
        ],
      ),
    );
  }
}
