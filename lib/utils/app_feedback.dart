import 'package:flutter/material.dart';

import '../widgets/common/app_snackbar.dart';

void showComingSoonSnackBar(BuildContext context, {String? feature}) {
  final label = feature ?? 'This feature';
  AppSnackBar.show(context, message: '$label is coming soon');
}
