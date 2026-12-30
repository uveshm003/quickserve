import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// A picture from the server. A missing or broken one leaves an icon.
class AppImage extends StatelessWidget {
  final String url;
  final double? width;
  final double height;
  final BoxFit fit;

  /// For small icons that sit straight on the panel, with no block behind them.
  final bool plain;

  const AppImage(this.url, {super.key, this.width, required this.height, this.fit = BoxFit.cover, this.plain = false});

  static bool isUsable(String url) {
    final uri = Uri.tryParse(url);
    return uri != null && uri.hasScheme && uri.host.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    if (!isUsable(url)) return _block(Icons.home_repair_service_outlined);
    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      fadeInDuration: const Duration(milliseconds: 150),
      placeholder: (_, _) => _block(null),
      errorWidget: (_, _, _) => _block(Icons.home_repair_service_outlined),
    );
  }

  Widget _block(IconData? icon) => Container(
    width: width,
    height: height,
    color: plain ? null : AppColors.floor,
    alignment: Alignment.center,
    child: icon == null ? null : Icon(icon, color: plain ? AppColors.petrol : AppColors.inkSoft, size: height < 60 ? 24 : 32),
  );
}
