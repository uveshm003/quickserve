import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/menu_models.dart';
import '../app_image.dart';
import '../price_row.dart';
import 'content_section_view.dart';
import 'package_rows.dart';

/// Everything about one service, with the same packages to add as on the menu.
class OfferingDetailSheet extends StatelessWidget {
  final MenuOffering offering;
  final void Function(ExtraOption extra, int delta) onChange;

  const OfferingDetailSheet({super.key, required this.offering, required this.onChange});

  @override
  Widget build(BuildContext context) {
    final rating = ratingNote(offering.rating, offering.bookingLabel);
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (rating.isNotEmpty) Text(rating, style: AppText.caption),
                if (AppImage.isUsable(offering.imageUrl))
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: ClipRRect(
                      borderRadius: AppRadius.controls,
                      child: AppImage(offering.imageUrl, width: double.infinity, height: 180),
                    ),
                  ),
                if (offering.description.isNotEmpty) ...[const SizedBox(height: AppSpacing.md), Text(offering.description, style: AppText.body)],
              ],
            ),
          ),
          if (offering.extras.isNotEmpty) const Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg),
          PackageRows(offering: offering, onChange: onChange),
          for (final section in offering.offeringContent.sections) ContentSectionView(section),
        ],
      ),
    );
  }
}
