import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/format_utils.dart';

/// Fixed to the bottom while something is being ordered: the amount, what it is for, and the one
/// next step.
class Dock extends StatelessWidget {
  final int amount;
  final String note;
  final String action;
  final VoidCallback? onPressed;
  final bool busy;

  /// False when something below the dock already keeps clear of the bottom of the screen.
  final bool atBottom;

  const Dock({
    super.key,
    required this.amount,
    required this.note,
    required this.action,
    required this.onPressed,
    this.busy = false,
    this.atBottom = true,
  });

  @override
  Widget build(BuildContext context) {
    final total = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(formatCurrency(amount), style: AppText.figures(22, color: AppColors.surface)),
        Text(note, style: AppText.caption.copyWith(color: AppColors.onPetrolSoft)),
      ],
    );
    final button = FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.deep,
        disabledBackgroundColor: AppColors.petrol,
        disabledForegroundColor: AppColors.onPetrolSoft,
      ),
      onPressed: busy ? null : onPressed,
      child: busy
          ? const SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.surface, semanticsLabel: 'Working'),
            )
          : Text(action, textAlign: TextAlign.center),
    );

    return Material(
      color: AppColors.deep,
      child: SafeArea(
        top: false,
        bottom: atBottom,
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.contentWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md - 2, AppSpacing.md, AppSpacing.md - 2),
              child: AppLayout.isLargeText(context)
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
                        Expanded(child: total),
                        const SizedBox(width: AppSpacing.md),
                        button,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
