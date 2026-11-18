import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nucatch/design/nu_design.dart';

import 'screen_walkthrough.dart';

/// Holo HUD theme walkthrough — the standard screen walkthrough with the
/// Holo HUD Nu theme forced on before `app.main()`, so every captured frame
/// renders in the Holo HUD palette. Forcing happens via
/// `runScreenWalkthrough`'s `forceNuTheme` hook (which seeds the
/// `nu_theme_id` pref *after* the walkthrough's own `prefs.clear()` —
/// seeding it any earlier would be wiped). Mirrors
/// `cosmic_theme_walkthrough.dart`'s pattern exactly.
Future<void> runHoloHudThemeWalkthrough(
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
    forceNuTheme: NuThemeId.holoHud,
  );
}
