import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/theme/app_theme.dart';

/// The QuickServe brand mark — an arc (shelter) with a saffron service dot.
/// Sourced from the "QuickServe" Claude Design project as a bundled SVG asset.
enum QuickServeLogoVariant {
  /// Pine arc + saffron dot — on light surfaces.
  primary,

  /// White arc + saffron dot — on the pine/dark splash.
  light,

  /// Single-ink mark — for monochrome contexts.
  mono,

  /// Ring + check app-icon mark.
  appIcon,
}

class QuickServeLogo extends StatelessWidget {
  final double size; // height of the mark
  final QuickServeLogoVariant variant;

  const QuickServeLogo({
    super.key,
    this.size = 28,
    this.variant = QuickServeLogoVariant.primary,
  });

  String get _asset {
    switch (variant) {
      case QuickServeLogoVariant.primary:
        return 'assets/brand/quickserve_logo.svg';
      case QuickServeLogoVariant.light:
        return 'assets/brand/quickserve_logo_light.svg';
      case QuickServeLogoVariant.mono:
        return 'assets/brand/quickserve_logo_mono.svg';
      case QuickServeLogoVariant.appIcon:
        return 'assets/brand/quickserve_app_icon.svg';
    }
  }

  @override
  Widget build(BuildContext context) {
    // The arc artboard is 120x100; the app-icon is square 100x100.
    final aspect = variant == QuickServeLogoVariant.appIcon ? 1.0 : 120 / 100;
    return SvgPicture.asset(_asset, height: size, width: size * aspect);
  }
}

/// Brand lockup: the mark beside the "QuickServe" wordmark.
class QuickServeWordmark extends StatelessWidget {
  final double markSize;
  final Color textColor;
  final QuickServeLogoVariant variant;

  const QuickServeWordmark({
    super.key,
    this.markSize = 26,
    this.textColor = AppColors.ink,
    this.variant = QuickServeLogoVariant.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        QuickServeLogo(size: markSize, variant: variant),
        const SizedBox(width: AppSpacing.sm),
        Text(
          'QuickServe',
          style:
              AppText.h2.copyWith(color: textColor, fontSize: markSize * 0.72),
        ),
      ],
    );
  }
}
