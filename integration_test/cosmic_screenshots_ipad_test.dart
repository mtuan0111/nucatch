import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'cosmic_theme_walkthrough.dart';

/// Cosmic theme capture — iPad portrait. Forces the Cosmic Nu theme on, then
/// walks every reachable screen on the iPad Pro 13-inch (M4) logical/physical
/// profile (1032x1376pt @ 2.0 DPR → 2064x2752 px), matching the `ipad13`
/// reference mockup's aspect. Screenshots are prefixed `ipad_` so they never
/// collide with the phone suite's. Pass `--dart-define=SHOT_DIR=<abs host
/// path>` to write PNGs. Run on an iPad-class simulator so the app's tablet
/// layout branches engage.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'Cosmic theme renders across every reachable screen (iPad portrait)',
      (tester) async {
    await runCosmicThemeWalkthrough(
      tester,
      binding,
      landscape: false,
      physicalSize: const Size(2064, 2752),
      devicePixelRatio: 2.0,
      devicePrefix: 'ipad_',
      seedDemoData: true,
    );
  });
}
