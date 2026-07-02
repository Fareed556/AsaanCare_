import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

enum AppSnackBarType { info, success, error }

class AppSnackBar {
  AppSnackBar._();

  static void show(
    BuildContext context, {
    required String message,
    AppSnackBarType type = AppSnackBarType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: duration,
        backgroundColor: switch (type) {
          AppSnackBarType.success => AppColors.green,
          AppSnackBarType.error => AppColors.danger,
          AppSnackBarType.info => AppColors.dark,
        },
      ),
    );
  }

  static void success(BuildContext context, String message) {
    show(context, message: message, type: AppSnackBarType.success);
  }

  static void error(BuildContext context, String message) {
    show(context, message: message, type: AppSnackBarType.error);
  }
}
