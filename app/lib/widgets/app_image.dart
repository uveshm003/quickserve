import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// A picture from the server. A missing or broken one leaves a plain grey block with an icon.
class AppImage extends StatelessWidget {
  final String url;
  final double? width;
  final double height;
  final BoxFit fit;

  const AppImage(this.url, {super.key, this.width, required this.height, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return _block(Icons.home_repair_service_outlined);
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
    color: AppColors.fill,
    alignment: Alignment.center,
    child: icon == null ? null : Icon(icon, color: AppColors.muted, size: height < 60 ? 24 : 32),
  );
}
