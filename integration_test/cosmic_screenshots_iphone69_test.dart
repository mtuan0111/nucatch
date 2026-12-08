import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'cosmic_theme_walkthrough.dart';

/// Cosmic theme capture — iPhone 16 Pro Max class ("6.9-inch", ~430x932pt
/// logical). Forces the Cosmic Nu theme on, then captures just the 8 screens
/// shown in `design/refs/alternates/cosmic_screens_iphone69_en_v2.jpg`'s
/// montage (`.plans/cosmic-screens-montage-parity/PLAN.md`). Screenshots are
/// prefixed `iphone69_` so they never collide with the phone/ipad suites'.
/// Pass `--dart-define=SHOT_DIR=<abs host path>` to write PNGs.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'Cosmic theme renders across the montage screens (iPhone 16 Pro Max class)',
      (tester) async {
    await runCosmicThemeWalkthrough(
      tester,
      binding,
      landscape: false,
      physicalSize: const Size(1290, 2796),
      devicePixelRatio: 3.0,
      devicePrefix: 'iphone69_',
      seedDemoData: true,
      captureOnly: const {
        '01_home',
        '04_leaderboard',
        '05_select_play_mode',
        '07_play_screen',
        '08_game_over',
        '09_combat_setup',
        '12_combat_play',
        '13_combat_game_end',
      },
    );
  });
}
