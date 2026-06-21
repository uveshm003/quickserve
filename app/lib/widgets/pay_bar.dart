import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Sticky bottom payment bar: amount on the left, saffron CTA on the right.
class PayBar extends StatelessWidget {
  final String label;
  final num amount;
  final String cta;
  final VoidCallback? onPressed;
  final bool busy;
  const PayBar({
    super.key,
    required this.label,
    required this.amount,
    required this.cta,
    required this.onPressed,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        border: const Border(top: BorderSide(color: AppColors.stone)),
        boxShadow: AppShadows.raised,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(label, style: AppText.caption),
                  Text('₹$amount', style: AppText.mono(20, w: FontWeight.w600)),
                ],
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: ElevatedButton(
                  onPressed: busy ? null : onPressed,
                  child: busy
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.4, color: AppColors.ink),
                        )
                      : Text(cta),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
