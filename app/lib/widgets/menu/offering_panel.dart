import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/menu_models.dart';
import '../panel.dart';
import '../price_row.dart';
import '../whole_words.dart';
import 'package_rows.dart';

/// A service on the menu page: what it is, then every package with its price.
class OfferingPanel extends StatelessWidget {
  final MenuOffering offering;
  final void Function(ExtraOption extra, int delta) onChange;
  final VoidCallback onDetails;

  const OfferingPanel({super.key, required this.offering, required this.onChange, required this.onDetails});

  @override
  Widget build(BuildContext context) {
    final rating = ratingNote(offering.rating, offering.bookingLabel);
    final available = offering.extras.isNotEmpty;
    return Panel.rows(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onDetails,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: WholeWords(offering.name, style: available ? AppText.h2 : AppText.h2.copyWith(color: AppColors.inkSoft)),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text('Details', style: AppText.button.copyWith(fontSize: 16, color: AppColors.petrol)),
                      ),
                    ],
                  ),
                  if (rating.isNotEmpty) Text(rating, style: AppText.caption),
                  if (offering.description.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(offering.description, maxLines: 3, overflow: TextOverflow.ellipsis, style: AppText.body),
                  ],
                ],
              ),
            ),
          ),
          if (available) const Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg),
          PackageRows(offering: offering, onChange: onChange),
        ],
      ),
    );
  }
}
