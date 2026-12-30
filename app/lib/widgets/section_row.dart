import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/home_responses.dart';
import 'service_card.dart';

/// A titled row of services that scrolls sideways, such as "Most booked".
class SectionRow extends StatelessWidget {
  final HomeSection section;

  const SectionRow({required this.section, super.key});

  @override
  Widget build(BuildContext context) {
    if (section.offerings.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xxl, AppSpacing.lg, AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(section.title, style: AppText.h2),
              if (section.subtitle.isNotEmpty) Text(section.subtitle, style: AppText.bodyMuted),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, offering) in section.offerings.indexed) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.md),
                  ServiceCard(offering: offering),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
