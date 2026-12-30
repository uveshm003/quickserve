import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/home_responses.dart';
import 'app_image.dart';
import 'app_sheet.dart';
import 'panel.dart';

/// Everything that can be booked, in two columns. A category with one service opens it; the others
/// ask which one.
class ServiceList extends StatelessWidget {
  final List<Category> categories;
  const ServiceList({super.key, required this.categories});

  static void _menu(BuildContext context, Subcategory sub) => Navigator.pushNamed(context, '/menu', arguments: {'id': sub.id, 'name': sub.name});

  Future<void> _open(BuildContext context, Category category) async {
    if (category.subcategories.length == 1) return _menu(context, category.subcategories.single);
    final chosen = await showAppSheet<Subcategory>(
      context,
      title: category.name,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: category.subcategories.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text('Nothing to book here yet.', style: AppText.bodyMuted),
              )
            : LinedRows(
                children: [
                  for (final sub in category.subcategories)
                    ListTile(
                      leading: AppImage(sub.imageUrl, width: 28, height: 28, fit: BoxFit.contain, plain: true),
                      title: Text(sub.name),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.pop(context, sub),
                    ),
                ],
              ),
      ),
    );
    if (chosen != null && context.mounted) _menu(context, chosen);
  }

  @override
  Widget build(BuildContext context) {
    final columns = AppLayout.isLargeText(context) ? 1 : 2;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
      child: Column(
        children: [
          for (var start = 0; start < categories.length; start += columns)
            DecoratedBox(
              decoration: BoxDecoration(
                border: start == 0 ? null : const Border(top: BorderSide(color: AppColors.line)),
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = start; i < start + columns; i++) ...[
                      if (i > start) const VerticalDivider(width: 1),
                      Expanded(
                        child: i < categories.length
                            ? _Service(categories[i], first: i == start, onTap: () => _open(context, categories[i]))
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Service extends StatelessWidget {
  final Category category;

  /// The first in its row lines up with the page's margin.
  final bool first;
  final VoidCallback onTap;
  const _Service(this.category, {required this.first, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: EdgeInsets.fromLTRB(first ? 0 : AppSpacing.md, AppSpacing.md, AppSpacing.sm, AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppImage(category.imageUrl, width: 26, height: 26, fit: BoxFit.contain, plain: true),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(category.name, style: AppText.title),
                if (category.subcategories.length > 1)
                  Text(category.subcategories.map((s) => s.name).join(', '), maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.caption),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
