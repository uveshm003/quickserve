import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/booking_models.dart';

/// How far along a booking is, as three steps. The current one is bold as well as coloured.
class StatusTrack extends StatelessWidget {
  final BookingStatus status;
  const StatusTrack({super.key, required this.status});

  static const _steps = [BookingStatus.confirmed, BookingStatus.inProgress, BookingStatus.completed];

  @override
  Widget build(BuildContext context) {
    final at = _steps.indexOf(status);
    // Three names side by side would break mid-word, so large text gets only the current one.
    final large = AppLayout.isLargeText(context);
    return Semantics(
      label: 'Status: ${status.label}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, step) in _steps.indexed) ...[
                if (i > 0) const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 6,
                        color: i > at
                            ? AppColors.line
                            : step == BookingStatus.inProgress && i == at
                            ? AppColors.marigold
                            : AppColors.petrol,
                      ),
                      if (!large) ...[const SizedBox(height: AppSpacing.xs), Text(step.label, style: i == at ? AppText.label : AppText.caption)],
                    ],
                  ),
                ),
              ],
            ],
          ),
          if (large) ...[const SizedBox(height: AppSpacing.xs), Text(status.label, style: AppText.label)],
        ],
      ),
    );
  }
}
