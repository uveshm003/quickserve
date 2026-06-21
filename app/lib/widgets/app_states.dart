import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Branded full-screen loading spinner.
class AppLoader extends StatelessWidget {
  const AppLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.pine500),
    );
  }
}

/// Branded error state with an icon, message and retry action.
class AppErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const AppErrorView({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: const BoxDecoration(
                color: AppColors.dangerSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.wifi_off_rounded,
                  color: AppColors.danger, size: 36),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Something went wrong',
                textAlign: TextAlign.center, style: AppText.h2),
            const SizedBox(height: AppSpacing.sm),
            Text(message.replaceFirst('Exception: ', ''),
                textAlign: TextAlign.center, style: AppText.bodyMuted),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: 180,
                child: ElevatedButton(
                  onPressed: onRetry,
                  child: const Text('Try again'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
