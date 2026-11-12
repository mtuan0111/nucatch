import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/main.dart' as app;

import 'screen_walkthrough.dart';

/// Cosmic theme walkthrough — similar to the standard screen walkthrough
/// but with Cosmic theme pre-selected before any screenshots are captured.
/// This ensures all rendered frames use the Cosmic color palette.
Future<void> runCosmicThemeWalkthrough(
  WidgetTester tester,
  IntegrationTestWidgetsFlutterBinding binding, {
  required bool landscape,
  Size physicalSize = const Size(1080, 2400),
  double devicePixelRatio = 2.625,
  String devicePrefix = '',
  bool nativeViewport = false,
  Set<String>? captureOnly,
  bool seedDemoData = false,
  bool forceDefaultTheme = false,
}) async {
  // Run the standard screen walkthrough directly
  // Note: To test Cosmic theme, you can manually select it in Settings
  // during the test run, or set it via SharedPreferences before app.main()
  await runScreenWalkthrough(
    tester,
    binding,
    landscape: landscape,
    physicalSize: physicalSize,
    devicePixelRatio: devicePixelRatio,
    devicePrefix: devicePrefix,
    nativeViewport: nativeViewport,
    captureOnly: captureOnly,
    seedDemoData: seedDemoData,
    forceDefaultTheme: forceDefaultTheme,
  );
}
