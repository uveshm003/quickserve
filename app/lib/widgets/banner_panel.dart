import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/home_responses.dart';
import 'app_image.dart';
import 'panel.dart';
import 'whole_words.dart';

/// Promotions from the server, all in view at once instead of taking turns.
class BannerPanel extends StatelessWidget {
  final List<BannerItem> banners;
  const BannerPanel({super.key, required this.banners});

  @override
  Widget build(BuildContext context) => Panel.rows(child: LinedRows(children: [for (final b in banners) _Banner(b)]));
}

class _Banner extends StatelessWidget {
  final BannerItem banner;
  const _Banner(this.banner);

  @override
  Widget build(BuildContext context) {
    // The server can also send banners that point to a web page, which the app has no page for.
    final opensMenu = banner.navigateValue.isNotEmpty && banner.navigateType.toUpperCase() != 'URL';
    return InkWell(
      onTap: opensMenu ? () => Navigator.pushNamed(context, '/menu', arguments: {'id': banner.navigateValue, 'name': banner.title}) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        child: Row(
          children: [
            if (AppImage.isUsable(banner.imageUrl)) ...[
              ClipRRect(borderRadius: AppRadius.controls, child: AppImage(banner.imageUrl, width: 56, height: 56)),
              const SizedBox(width: AppSpacing.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WholeWords(banner.title, style: AppText.title),
                  if (banner.subtitle.isNotEmpty) Text(banner.subtitle, style: AppText.caption),
                ],
              ),
            ),
            if (opensMenu) ...[
              const SizedBox(width: AppSpacing.md),
              Flexible(
                flex: 0,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.textScalerOf(context).scale(120).clamp(0, MediaQuery.sizeOf(context).width * 0.36),
                  ),
                  child: WholeWords(
                    banner.ctaLabel,
                    textAlign: TextAlign.end,
                    style: AppText.button.copyWith(fontSize: 16, color: AppColors.petrol),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
