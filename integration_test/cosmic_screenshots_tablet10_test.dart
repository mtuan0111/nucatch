import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'cosmic_theme_walkthrough.dart';

/// Cosmic theme capture — Android 10-inch tablet landscape class (`NuSizes
/// ._tabletLand`, 1280x800pt logical). Simulated via a `physicalSize`
/// override on whatever iOS simulator this runs on — no Android emulator
/// needed, same approach the existing ipad test already uses. Captures just
/// the 8 screens shown in
/// `design/refs/alternates/cosmic_screens_tablet10_en_v2.jpg`'s montage
/// (`.plans/cosmic-screens-montage-parity/PLAN.md`). Screenshots are
/// prefixed `tablet10_` so they never collide with the other suites'. Pass
/// `--dart-define=SHOT_DIR=<abs host path>` to write PNGs.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'Cosmic theme renders across the montage screens (10-inch tablet landscape)',
      (tester) async {
    await runCosmicThemeWalkthrough(
      tester,
      binding,
      landscape: true,
      // runScreenWalkthrough's landscape branch swaps width/height of
      // whatever [physicalSize] it's given, so this must be passed in
      // portrait shape (1600x2560) to come out as 2560x1600 physical ->
      // 1280x800 logical @2.0 DPR, the Android-10"-tablet-landscape class.
      physicalSize: const Size(1600, 2560),
      devicePixelRatio: 2.0,
      devicePrefix: 'tablet10_',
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
