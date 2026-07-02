import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../theme/app_colors.dart';
import '../../utils/image_cache_hints.dart';
import '../../utils/image_source.dart';
import 'app_loading.dart';

class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackIcon = Iconsax.image,
    this.fallbackIconSize,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final IconData fallbackIcon;
  final double? fallbackIconSize;

  @override
  Widget build(BuildContext context) {
    final rawSize = width ?? height ?? 56.0;
    final double finiteSize = rawSize.isFinite ? rawSize : 56.0;
    final cache = rawSize.isFinite
        ? imageCacheDimension(rawSize, context)
        : null;

    Widget image;
    if (isAssetImage(imageUrl)) {
      image = Image.asset(
        imageUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _placeholder(
          finiteSize,
          Icon(
            fallbackIcon,
            color: AppColors.primary,
            size: fallbackIconSize ?? finiteSize * 0.45,
          ),
        ),
      );
    } else {
      image = CachedNetworkImage(
        imageUrl: imageUrl,
        width: width,
        height: height,
        fit: fit,
        memCacheWidth: cache,
        memCacheHeight: cache,
        placeholder: (_, _) => _placeholder(
          finiteSize,
          AppLoading.inline(size: finiteSize * 0.35),
        ),
        errorWidget: (_, _, _) => _placeholder(
          finiteSize,
          Icon(
            fallbackIcon,
            color: AppColors.primary,
            size: fallbackIconSize ?? finiteSize * 0.45,
          ),
        ),
      );
    }

    if (borderRadius != null) {
      image = ClipRRect(borderRadius: borderRadius!, child: image);
    }

    if (width != null || height != null) {
      return SizedBox(width: width, height: height, child: image);
    }

    return SizedBox(width: finiteSize, height: finiteSize, child: image);
  }

  Widget _placeholder(double logicalSize, Widget child) {
    return Container(
      width: width,
      height: height,
      color: AppColors.lightBlue,
      alignment: Alignment.center,
      child: child,
    );
  }
}
