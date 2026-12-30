import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// A white sheet with a thin border, the surface for everything on the grey page.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// Marks the chosen one of several cards.
  final bool selected;

  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(AppSpacing.lg), this.onTap, this.selected = false});

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: BorderSide(color: selected ? AppColors.ink : AppColors.line, width: selected ? 2 : 1),
      ),
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}

/// A small label such as a booking's status.
class AppTag extends StatelessWidget {
  final String text;
  final Color color;
  final Color background;

  const AppTag(this.text, {super.key, this.color = AppColors.ink, this.background = AppColors.yellow});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: Text(text, style: AppText.tag.copyWith(color: color)),
    );
  }
}

/// The square behind an icon that stands for a service, an address or a payment method.
class IconPlate extends StatelessWidget {
  final IconData icon;
  const IconPlate(this.icon, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(color: AppColors.fill, borderRadius: AppRadius.card),
      child: Icon(icon, size: 22, color: AppColors.ink),
    );
  }
}

/// Equal-width tiles in rows. Rows grow with their tallest tile, so long names and large text fit.
class TileGrid extends StatelessWidget {
  final List<Widget> children;
  const TileGrid({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final columns = MediaQuery.textScalerOf(context).scale(1) > 1.3 ? 2 : 3;
    return Column(
      children: [
        for (var start = 0; start < children.length; start += columns)
          Padding(
            padding: EdgeInsets.only(top: start == 0 ? 0 : AppSpacing.sm),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = start; i < start + columns; i++) ...[
                    if (i > start) const SizedBox(width: AppSpacing.sm),
                    Expanded(child: i < children.length ? children[i] : const SizedBox.shrink()),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
