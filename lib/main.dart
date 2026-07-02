import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:asaancare/routes/app_routes.dart';
import 'package:asaancare/services/user_profile_store.dart';
import 'package:asaancare/theme/app_theme.dart';
import 'package:asaancare/utils/page_transitions.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock app to portrait mode
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Status bar & Navigation bar style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Global Flutter Error Handler
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);

    // TODO:
    // FirebaseCrashlytics.instance.recordFlutterFatalError(details);
  };

  // Load user data
  try {
    final prefs = await SharedPreferences.getInstance();

    await UserProfileStore.instance.load(
      prefs: prefs,
    );
  } catch (e, stackTrace) {
    debugPrint("Initialization Error: $e");
    debugPrintStack(stackTrace: stackTrace);
  }

  runApp(const AsaanCare());
}

class AsaanCare extends StatelessWidget {
  const AsaanCare({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'AsaanCare',

      theme: AppTheme.lightTheme,

      // Uncomment after creating Dark Theme
      // darkTheme: AppTheme.darkTheme,
      // themeMode: ThemeMode.system,

      initialRoute: AppRoutes.onboarding,

      onGenerateRoute: AppRoutes.onGenerateRoute,

      themeAnimationDuration: PageTransitions.forward,

      themeAnimationCurve: Curves.easeInOutCubic,

      builder: (context, child) {
        final media = MediaQuery.of(context);

        return MediaQuery(
          data: media.copyWith(
            textScaler: media.textScaler.clamp(
              minScaleFactor: 0.90,
              maxScaleFactor: 1.20,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}