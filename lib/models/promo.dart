import 'package:flutter/material.dart';

class Promo {
  const Promo({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.gradientStart,
    required this.gradientEnd,
    this.imageAsset,
    this.imageUrl,
  });

  final String id;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final Color gradientStart;
  final Color gradientEnd;
  final String? imageAsset;
  final String? imageUrl;
}
