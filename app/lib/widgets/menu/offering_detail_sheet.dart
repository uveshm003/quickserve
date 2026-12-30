import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/format_utils.dart';
import '../../models/menu_models.dart';
import '../app_card.dart';
import '../app_image.dart';
import '../service_card.dart';
import 'content_section_view.dart';

/// Everything about one service. Closes with true when the user wants to add it.
class OfferingDetailSheet extends StatelessWidget {
  final MenuOffering offering;

  const OfferingDetailSheet({super.key, required this.offering});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, controller) => Column(
        children: [
          Expanded(
            child: ListView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xxl),
              children: [
                ClipRRect(
                  borderRadius: AppRadius.card,
                  child: AppImage(offering.imageUrl, width: double.infinity, height: 200),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(offering.name, style: AppText.h1),
                const SizedBox(height: AppSpacing.xs),
                RatingLine(rating: offering.rating, note: offering.bookingLabel),
                if (offering.description.isNotEmpty) ...[const SizedBox(height: AppSpacing.md), Text(offering.description, style: AppText.body)],
                if (offering.extras.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xxl),
                  Text('Packages', style: AppText.h2),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final (i, extra) in offering.extras.indexed) ...[
                          if (i > 0) const Divider(),
                          ListTile(
                            title: Text(extra.label),
                            subtitle: extra.duration > 0 ? Text(formatMinutes(extra.duration)) : null,
                            trailing: Text(formatCurrency(extra.price), style: AppText.figures(17)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                for (final section in offering.offeringContent.sections) ContentSectionView(section),
              ],
            ),
          ),
          if (offering.extras.isNotEmpty)
            DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.line)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Add to cart')),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
