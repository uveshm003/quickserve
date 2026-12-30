import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/home_responses.dart';
import 'app_card.dart';
import 'app_image.dart';

/// Categories on Home. Each opens a sheet with the services inside it.
class CategoryGrid extends StatelessWidget {
  final List<Category> categories;

  const CategoryGrid({required this.categories, super.key});

  void _open(BuildContext context, Category category) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _SubcategorySheet(category: category),
    );
  }

  @override
  Widget build(BuildContext context) => TileGrid(
    children: [for (final c in categories) _Tile(name: c.name, imageUrl: c.imageUrl, onTap: () => _open(context, c))],
  );
}

class _Tile extends StatelessWidget {
  final String name;
  final String imageUrl;
  final VoidCallback onTap;
  const _Tile({required this.name, required this.imageUrl, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: AppImage(imageUrl, width: 56, height: 56, fit: BoxFit.contain),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(name, textAlign: TextAlign.center, style: AppText.title.copyWith(fontSize: 14)),
        ],
      ),
    );
  }
}

class _SubcategorySheet extends StatelessWidget {
  final Category category;

  const _SubcategorySheet({required this.category});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(category.name, style: AppText.h2),
            const SizedBox(height: AppSpacing.lg),
            if (category.subcategories.isEmpty)
              Text('Nothing to book here yet.', style: AppText.bodyMuted)
            else
              TileGrid(
                children: [
                  for (final sub in category.subcategories)
                    _Tile(
                      name: sub.name,
                      imageUrl: sub.imageUrl,
                      onTap: () => Navigator.popAndPushNamed(context, '/menu', arguments: {'id': sub.id, 'name': sub.name}),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
