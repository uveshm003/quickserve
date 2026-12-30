import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/theme/app_theme.dart';

/// The QuickServe mark: a Q that is also a clock, with one hand running out through the ring as the
/// tail. Drawn in white and marigold for petrol surfaces.
class QuickServeLogo extends StatelessWidget {
  final double size;

  const QuickServeLogo({super.key, this.size = 28});

  @override
  Widget build(BuildContext context) => SvgPicture.asset('assets/brand/quickserve_logo.svg', height: size, width: size, excludeFromSemantics: true);
}

/// The mark beside the name.
class QuickServeWordmark extends StatelessWidget {
  final double markSize;
  final Color textColor;

  const QuickServeWordmark({super.key, this.markSize = 28, this.textColor = AppColors.surface});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        QuickServeLogo(size: markSize),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            'QuickServe',
            style: AppText.h1.copyWith(color: textColor, fontSize: markSize * 0.82),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
