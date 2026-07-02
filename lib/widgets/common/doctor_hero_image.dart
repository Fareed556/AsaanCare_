import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'app_network_image.dart';

class DoctorHeroImage extends StatelessWidget {
  const DoctorHeroImage({
    super.key,
    required this.imageUrl,
    this.height = 220,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.heroTag,
  });

  final String imageUrl;
  final double height;
  final BorderRadius borderRadius;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    Widget image = AppNetworkImage(
      imageUrl: imageUrl,
      width: double.infinity,
      height: height,
      fit: BoxFit.cover,
      borderRadius: borderRadius,
      fallbackIcon: Iconsax.user,
      fallbackIconSize: height * 0.25,
    );

    if (heroTag != null) {
      image = Hero(tag: heroTag!, child: image);
    }

    return RepaintBoundary(child: image);
  }
}
