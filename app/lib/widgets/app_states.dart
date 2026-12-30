import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class AppLoader extends StatelessWidget {
  const AppLoader({super.key});

  @override
  Widget build(BuildContext context) => const Center(child: CircularProgressIndicator());
}

/// Says that there is nothing here, and what to do about it. Scrolls when it does not fit.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const EmptyState({super.key, required this.icon, required this.title, required this.message, this.action});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          children: [
            Icon(icon, color: AppColors.ink, size: 40),
            const SizedBox(height: AppSpacing.lg),
            Text(title, style: AppText.h2, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Text(message, style: AppText.bodyMuted, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: AppSpacing.xl), action!],
          ],
        ),
      ),
    );
  }
}

/// A page that could not load.
class AppErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  /// A way out when trying again will not help.
  final Widget? secondary;

  const AppErrorView({super.key, required this.message, this.onRetry, this.secondary});

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.error_outline,
      title: 'This did not load',
      message: message,
      action: Column(
        children: [
          if (onRetry != null) ElevatedButton(onPressed: onRetry, child: const Text('Try again')),
          if (secondary != null) ...[const SizedBox(height: AppSpacing.sm), secondary!],
        ],
      ),
    );
  }
}
