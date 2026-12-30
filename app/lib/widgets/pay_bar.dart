import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/format_utils.dart';

/// Fixed to the bottom of the ordering pages: the amount and the one next step.
class PayBar extends StatelessWidget {
  final String label;
  final int amount;
  final String cta;
  final VoidCallback? onPressed;
  final bool busy;
  const PayBar({super.key, required this.label, required this.amount, required this.cta, required this.onPressed, this.busy = false});

  @override
  Widget build(BuildContext context) {
    final total = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppText.caption.copyWith(color: AppColors.onInkMuted)),
        Text(formatCurrency(amount), style: AppText.figures(22, color: AppColors.surface)),
      ],
    );
    final button = ElevatedButton(
      style: ElevatedButton.styleFrom(disabledBackgroundColor: AppColors.inkSoft, disabledForegroundColor: AppColors.onInkMuted),
      onPressed: busy ? null : onPressed,
      child: busy
          ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.surface))
          : Text(cta, textAlign: TextAlign.center),
    );
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.3;

    return Material(
      color: AppColors.ink,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: large
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    total,
                    const SizedBox(height: AppSpacing.sm),
                    button,
                  ],
                )
              : Row(
                  children: [
                    total,
                    const SizedBox(width: AppSpacing.xl),
                    Expanded(child: button),
                  ],
                ),
        ),
      ),
    );
  }
}
