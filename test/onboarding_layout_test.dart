import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:asaancare/screens/onboarding/onboarding_screen.dart';

void main() {
  const viewports = <String, Size>{
    'iphone_se': Size(375, 667),
    'iphone_14': Size(390, 844),
    'android_67': Size(412, 915),
  };

  for (final entry in viewports.entries) {
    testWidgets('onboarding fits ${entry.key} without overflow', (tester) async {
      tester.view.physicalSize = entry.value;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: OnboardingScreen(),
        ),
      );
      // Bounded pumps — network images never settle in widget tests.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final exception = tester.takeException();
      if (exception != null) {
        debugPrint(exception.toString());
      }
      expect(exception, isNull);
    });
  }
}
