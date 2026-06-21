import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/home_responses.dart';
import 'service_card.dart';

class SectionRow extends StatelessWidget {
  final HomeSection section;

  const SectionRow({required this.section, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section header ────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.xl, AppSpacing.lg, AppSpacing.xs),
          child: Text(section.title, style: AppText.h2),
        ),
        if (section.subtitle.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
            child: Text(section.subtitle, style: AppText.bodyMuted),
          ),

        // ── Horizontal scroll of service cards ────────────────────────────
        SizedBox(
          height: 215,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: section.offerings.length,
            itemBuilder: (ctx, i) => ServiceCard(offering: section.offerings[i]),
          ),
        ),
      ],
    );
  }
}
