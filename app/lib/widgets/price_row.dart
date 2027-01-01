import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/format_utils.dart';
import '../models/home_responses.dart';
import 'panel.dart';
import 'whole_words.dart';

/// "4.8 rated, 12k bookings". Leaves out the rating when there is none yet.
String ratingNote(double rating, String bookings) =>
    [if (rating > 0) '${rating.toStringAsFixed(1)} rated', if (bookings.isNotEmpty) bookings].join(', ');

/// A service that opens its menu, with what it costs on the right.
class PriceRow extends StatelessWidget {
  final String name;
  final String note;

  /// The lowest price, or null when it is not known yet.
  final int? from;
  final VoidCallback onTap;

  const PriceRow({super.key, required this.name, required this.note, required this.from, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Builder(
        builder: (context) {
          final price = from == null
              ? const Icon(Icons.chevron_right, color: AppColors.petrol)
              : Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: 'from ', style: AppText.caption),
                      TextSpan(text: formatCurrency(from!)),
                    ],
                  ),
                  style: AppText.figures(18),
                );
          final under = from != null && AppLayout.isLargeText(context);
          return Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WholeWords(name, style: AppText.title),
                    if (note.isNotEmpty) Text(note, style: AppText.caption),
                    if (under) price,
                  ],
                ),
              ),
              if (!under) ...[const SizedBox(width: AppSpacing.md), price],
            ],
          );
        },
      ),
    ),
  );
}

/// A titled list of services chosen by the server, such as "Booked most near you".
class SectionPanel extends StatelessWidget {
  final HomeSection section;
  const SectionPanel({super.key, required this.section});

  @override
  Widget build(BuildContext context) => Panel.rows(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PanelTitle(
          section.title,
          trailing: section.subtitle.isEmpty ? null : Text(section.subtitle, textAlign: TextAlign.end, style: AppText.caption),
        ),
        LinedRows(
          children: [
            for (final offering in section.offerings)
              PriceRow(
                name: offering.name,
                note: ratingNote(offering.rating, offering.bookingLabel),
                from: offering.displayPrice,
                onTap: () => Navigator.pushNamed(context, '/menu', arguments: {'id': offering.subcategoryId, 'name': offering.name}),
              ),
          ],
        ),
      ],
    ),
  );
}
