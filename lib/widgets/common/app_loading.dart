import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class AppLoading {
  AppLoading._();

  static Widget indicator({double size = 28, double strokeWidth = 2.5}) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        color: AppColors.primary,
      ),
    );
  }

  static Widget fullScreen({String? message}) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          indicator(size: 36),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message,
              style: const TextStyle(color: AppColors.grey),
            ),
          ],
        ],
      ),
    );
  }

  static Widget inline({double size = 20}) => indicator(size: size, strokeWidth: 2);
}
