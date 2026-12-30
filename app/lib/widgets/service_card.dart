import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/format_utils.dart';
import '../models/home_responses.dart';
import 'app_card.dart';
import 'app_image.dart';

class ServiceCard extends StatelessWidget {
  final Offering offering;

  const ServiceCard({required this.offering, super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 172,
      child: AppCard(
        padding: EdgeInsets.zero,
        onTap: () => Navigator.pushNamed(context, '/menu', arguments: {'id': offering.subcategoryId, 'name': offering.name}),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppImage(offering.imageUrl, width: 172, height: 112),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(offering.name, maxLines: 3, overflow: TextOverflow.ellipsis, style: AppText.title),
                  const SizedBox(height: AppSpacing.xs),
                  Text(formatCurrency(offering.displayPrice), style: AppText.figures(17)),
                  const SizedBox(height: AppSpacing.xs),
                  RatingLine(rating: offering.rating, note: offering.bookingLabel),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "★ 4.8  12k booked". Leaves out the rating when there is none yet.
class RatingLine extends StatelessWidget {
  final double rating;
  final String note;
  const RatingLine({super.key, required this.rating, this.note = ''});

  @override
  Widget build(BuildContext context) {
    if (rating <= 0 && note.isEmpty) return const SizedBox.shrink();
    return Text.rich(
      TextSpan(
        children: [
          if (rating > 0) ...[
            const WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Icon(Icons.star, size: 15, color: AppColors.ink),
            ),
            TextSpan(text: ' ${rating.toStringAsFixed(1)}', style: AppText.tag),
            if (note.isNotEmpty) const TextSpan(text: '   '),
          ],
          TextSpan(text: note),
        ],
      ),
      semanticsLabel: [if (rating > 0) 'Rated ${rating.toStringAsFixed(1)} out of 5', if (note.isNotEmpty) note].join(', '),
      style: AppText.caption,
    );
  }
}
