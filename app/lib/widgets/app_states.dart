import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'panel.dart';

/// A page that is loading: a moving bar, over rows shaped like the ones on their way.
class RowsLoader extends StatelessWidget {
  final int rows;
  const RowsLoader({super.key, this.rows = 6});

  static Widget _block(double width, double height) => Container(width: width, height: height, color: AppColors.floor);

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    physics: const NeverScrollableScrollPhysics(),
    child: Column(
      children: [
        const LinearProgressIndicator(minHeight: 3, semanticsLabel: 'Loading'),
        Panel.rows(
          child: LinedRows(
            children: [
              for (var i = 0; i < rows; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _block(i.isEven ? 168 : 128, 16),
                            const SizedBox(height: AppSpacing.sm),
                            _block(i.isEven ? 96 : 120, 12),
                          ],
                        ),
                      ),
                      _block(56, 18),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Says that there is nothing here, and what to do about it. Reads from the top like every other page.
class EmptyState extends StatelessWidget {
  final String title;
  final String message;
  final Widget? action;

  const EmptyState({super.key, required this.title, required this.message, this.action});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: SingleChildScrollView(
      child: Panel(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xxl, AppSpacing.lg, AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppText.h1),
            const SizedBox(height: AppSpacing.xs),
            Text(message, style: AppText.bodyMuted),
            if (action != null) ...[const SizedBox(height: AppSpacing.xl), action!],
          ],
        ),
      ),
    ),
  );
}

/// A page that could not load.
class AppErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  /// A way out when trying again will not help.
  final Widget? secondary;

  const AppErrorView({super.key, required this.message, this.onRetry, this.secondary});

  @override
  Widget build(BuildContext context) => EmptyState(
    title: 'This did not load',
    message: message,
    action: onRetry == null && secondary == null
        ? null
        : Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (onRetry != null) FilledButton(onPressed: onRetry, child: const Text('Try again')),
              ?secondary,
            ],
          ),
  );
}

/// Part of a page that is out of date or did not load, above the parts that did.
class ProblemPanel extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ProblemPanel({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Panel(
    color: AppColors.dangerSoft,
    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.sm, AppSpacing.sm),
    child: Row(
      children: [
        Expanded(child: Text(message, style: AppText.body)),
        TextButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    ),
  );
}
