import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/home_responses.dart';
import 'app_image.dart';

/// Promotions at the top of Home. They turn over by themselves until someone swipes.
class BannerCarousel extends StatefulWidget {
  final List<BannerItem> banners;

  const BannerCarousel({required this.banners, super.key});

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  final PageController _controller = PageController();
  int _index = 0;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _start();
  }

  @override
  void didUpdateWidget(BannerCarousel old) {
    super.didUpdateWidget(old);
    // A refresh can bring back fewer banners.
    if (_index >= widget.banners.length) {
      _index = 0;
      if (_controller.hasClients) _controller.jumpToPage(0);
    }
    _start();
  }

  void _start() {
    _timer?.cancel();
    if (widget.banners.length < 2 || MediaQuery.disableAnimationsOf(context)) return;
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_controller.hasClients) return;
      _controller.animateToPage((_index + 1) % widget.banners.length, duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) return const SizedBox.shrink();
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);

    return Column(
      children: [
        SizedBox(
          height: 80 + 84 * scale,
          child: NotificationListener<ScrollStartNotification>(
            onNotification: (n) {
              if (n.dragDetails != null) _timer?.cancel();
              return false;
            },
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.banners.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: _Banner(widget.banners[i]),
              ),
            ),
          ),
        ),
        if (widget.banners.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < widget.banners.length; i++)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    width: 18,
                    height: 4,
                    color: i == _index ? AppColors.ink : AppColors.line,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  final BannerItem banner;
  const _Banner(this.banner);

  @override
  Widget build(BuildContext context) {
    // The server can also send banners that point to a web page, which the app has no page for.
    final opensMenu = banner.navigateValue.isNotEmpty && banner.navigateType.toUpperCase() != 'URL';
    void open() => Navigator.pushNamed(context, '/menu', arguments: {'id': banner.navigateValue, 'name': banner.title});

    return Material(
      color: AppColors.yellow,
      borderRadius: AppRadius.card,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: opensMenu ? open : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(banner.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.h2),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              banner.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.caption.copyWith(color: AppColors.ink),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (opensMenu)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                        decoration: BoxDecoration(color: AppColors.ink, borderRadius: AppRadius.card),
                        child: Text(
                          banner.ctaLabel.isEmpty ? 'Book now' : banner.ctaLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.tag.copyWith(color: AppColors.surface, fontSize: 14),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(flex: 2, child: AppImage(banner.imageUrl, height: double.infinity)),
          ],
        ),
      ),
    );
  }
}
