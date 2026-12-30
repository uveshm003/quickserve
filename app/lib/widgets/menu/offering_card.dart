import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/format_utils.dart';
import '../../models/menu_models.dart';
import '../app_card.dart';
import '../app_image.dart';
import '../service_card.dart';

/// A service on the menu page: what it is, what it costs, and the way to add it.
class OfferingCard extends StatelessWidget {
  final MenuOffering offering;
  final int inCart;
  final VoidCallback onAdd;
  final VoidCallback onViewDetails;

  const OfferingCard({super.key, required this.offering, required this.inCart, required this.onAdd, required this.onViewDetails});

  @override
  Widget build(BuildContext context) {
    final prices = [for (final extra in offering.extras) extra.price];
    final lowest = prices.isEmpty ? null : prices.reduce((a, b) => a < b ? a : b);

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onViewDetails,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(borderRadius: BorderRadius.circular(AppRadius.sm), child: AppImage(offering.imageUrl, width: 96, height: 96)),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(offering.name, style: AppText.title.copyWith(fontSize: 17)),
                        const SizedBox(height: AppSpacing.xs),
                        RatingLine(rating: offering.rating, note: offering.bookingLabel),
                        if (offering.description.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(offering.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.bodyMuted.copyWith(fontSize: 14)),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              children: [
                if (lowest == null)
                  Text('Not available right now', style: AppText.caption)
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (prices.length > 1) Text('From', style: AppText.caption),
                      Text(formatCurrency(lowest), style: AppText.figures(20)),
                    ],
                  ),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  children: [
                    if (inCart > 0) AppTag('$inCart in cart'),
                    TextButton(onPressed: onViewDetails, child: const Text('Details')),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(minimumSize: const Size(72, 48)),
                      onPressed: lowest == null ? null : onAdd,
                      child: const Text('Add'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
