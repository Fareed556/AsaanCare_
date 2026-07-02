import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../theme/app_colors.dart';
import '../../utils/image_cache_hints.dart';
import '../../utils/image_source.dart';
import 'app_loading.dart';

class DoctorAvatar extends StatelessWidget {
  const DoctorAvatar({
    super.key,
    required this.imageUrl,
    this.size = 56,
    this.borderRadius,
    this.heroTag,
  });

  final String imageUrl;
  final double size;
  final BorderRadius? borderRadius;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    Widget image;
    if (isAssetImage(imageUrl)) {
      image = Image.asset(
        imageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder(
          child: Icon(
            Iconsax.user,
            color: AppColors.primary,
            size: size * 0.45,
          ),
        ),
      );
    } else {
      final cache = imageCacheDimension(size, context);
      image = CachedNetworkImage(
        imageUrl: imageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        memCacheWidth: cache,
        memCacheHeight: cache,
        placeholder: (_, _) => _placeholder(
          child: AppLoading.inline(size: size * 0.35),
        ),
        errorWidget: (_, _, _) => _placeholder(
          child: Icon(
            Iconsax.user,
            color: AppColors.primary,
            size: size * 0.45,
          ),
        ),
      );
    }

    if (borderRadius != null) {
      image = ClipRRect(borderRadius: borderRadius!, child: image);
    } else {
      image = ClipOval(child: image);
    }

    if (heroTag != null) {
      image = Hero(tag: heroTag!, child: image);
    }

    return SizedBox(width: size, height: size, child: image);
  }

  Widget _placeholder({required Widget child}) {
    return Container(
      width: size,
      height: size,
      color: AppColors.lightBlue,
      alignment: Alignment.center,
      child: child,
    );
  }
}
