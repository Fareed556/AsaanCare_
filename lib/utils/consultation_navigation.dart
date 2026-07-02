import 'package:flutter/material.dart';

import '../routes/app_routes.dart';

/// Central navigation helpers for the consultation flow.
class ConsultationNavigation {
  ConsultationNavigation._();

  /// Lands on MainShell (home) without touching login/onboarding beneath it.
  static void exitToHome(BuildContext context) {
    Navigator.of(context).popUntil(
      (route) => route.settings.name == AppRoutes.home,
    );
  }
}
