import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/theme/app_theme.dart';
import '../models/home_responses.dart';

/// Neutral empty placeholder shown while a category icon loads or if it fails.
Widget _catIconFallback(double box) => Container(
      height: box,
      width: box,
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
    );

class CategoryGrid extends StatelessWidget {
  final List<Category> categories;

  const CategoryGrid({required this.categories, super.key});

  // ── Opens a bottom sheet showing subcategories in a grid ─────────────────
  void _showSubcategorySheet(BuildContext context, Category category) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,        // allows half-page height
      backgroundColor: Colors.transparent,
      builder: (_) => _SubcategorySheet(category: category),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(), // parent scrolls
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.9,
        ),
        itemCount: categories.length,
        itemBuilder: (ctx, i) {
          final cat = categories[i];
          return GestureDetector(
            onTap: () => _showSubcategorySheet(ctx, cat),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
                boxShadow: AppShadows.card,
              ),
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Category icon
                  CachedNetworkImage(
                    imageUrl: cat.imageUrl,
                    height: 52,
                    width: 52,
                    fit: BoxFit.contain,
                    placeholder: (_, __) => _catIconFallback(52),
                    errorWidget: (_, __, ___) => _catIconFallback(52),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cat.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(color: AppColors.ink900),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Bottom sheet widget ───────────────────────────────────────────────────────
class _SubcategorySheet extends StatelessWidget {
  final Category category;

  const _SubcategorySheet({required this.category});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.5,   // opens as half page
      minChildSize: 0.3,
      maxChildSize: 0.85,
      builder: (_, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.warmWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
          ),
          child: Column(
            children: [
              // ── Handle bar ──────────────────────────────────────────────
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.stone,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),

              // ── Title ───────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(category.name, style: AppText.h2),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              const Divider(),

              // ── Subcategory grid ─────────────────────────────────────────
              Expanded(
                child: GridView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: category.subcategories.length,
                  itemBuilder: (ctx, i) {
                    final sub = category.subcategories[i];
                    return GestureDetector(
                      onTap: () {
                        Navigator.pop(context); // close bottom sheet first
                        Navigator.pushNamed(
                          context,
                          '/menu',
                          arguments: {
                            'id': sub.id,
                            'name': sub.name,
                          },
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.sand,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.stone),
                        ),
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CachedNetworkImage(
                              imageUrl: sub.imageUrl,
                              height: 48,
                              width: 48,
                              fit: BoxFit.contain,
                              placeholder: (_, __) => _catIconFallback(48),
                              errorWidget: (_, __, ___) =>
                                  _catIconFallback(48),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              sub.name,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.caption
                                  .copyWith(color: AppColors.ink900),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
