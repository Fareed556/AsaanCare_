import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      border: Border.all(color: AppColors.lightBlue),
      boxShadow: [
        BoxShadow(
          color: AppColors.dark.withValues(alpha: 0.04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );

    final resolvedPadding =
        padding ?? const EdgeInsets.all(AppSpacing.cardPadding);
    final content = Padding(
      padding: resolvedPadding,
      child: child,
    );

    if (onTap == null) {
      return Container(
        width: double.infinity,
        margin: margin,
        decoration: decoration,
        child: content,
      );
    }

    return Container(
      width: double.infinity,
      margin: margin,
      decoration: decoration,
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          child: content,
        ),
      ),
    );
  }
}
