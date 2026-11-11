import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nucatch/services/fcm_service.dart';

import 'screen_walkthrough.dart';

/// Store-listing screenshot capture (App Store + Play Store).
///
/// This is NOT a pass/fail test — it's the source of the marketing frames
/// uploaded to both stores. It reuses the exact same navigation/seeding engine
/// as the post-upgrade smoke suites ([runScreenWalkthrough] in
/// `screen_walkthrough.dart`), but with three store-specific behaviours:
///
///  1. `nativeViewport: true` — no viewport override, so each frame comes out at
///     the real simulator/emulator's native pixel resolution (App Store Connect
///     requires exact per-device dimensions; `deliver` maps a PNG to a display
///     type by its resolution).
///  2. `seedDemoData: true` — the leaderboard is swapped for a curated demo one
///     so no real player's username reaches a public frame. Combined with the
///     walkthrough already running signed-out (it clears prefs before
///     `app.main()`, so the `Signed in as …` row never shows), this is how
///     the "redact sensitive information" requirement is met — by construction.
///  3. `captureOnly: …` — only the curated marketing subset below is written
///     (Play caps at 8 screenshots per device; App Store allows 10). Every other
///     screen is still navigated to and asserted, just not captured. Set
///     `--dart-define=ALL_SCREEN=true` (`capture.sh`'s `ALL_SCREEN` flag) to
///     capture every screen instead.
///  4. `forceDefaultTheme: true` by default — skeleton_core's SeasonalTheme
///     otherwise swaps in a holiday palette based on the real calendar date
///     (e.g. Halloween in late October), which would leak into marketing
///     frames unpredictably. Set `--dart-define=TRACK_CURRENT_THEME=true`
///     (`capture.sh`'s `TRACK_CURRENT_THEME` flag) to capture today's actual
///     seasonal theme instead.
///
/// Run per device via `tool/screenshots/capture.sh`, which drives it with
/// `test_driver/screenshot_driver.dart` (that driver writes each screenshot's
/// bytes to `$NUCATCH_SHOT_DIR/<name>.png`). Do NOT run it under a plain
/// `flutter test` — `takeScreenshot` needs the `flutter drive` driver to
/// receive the bytes.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Disable FCM permission requests during integration tests
  FcmService.disablePermissionRequestForTest = true;

  testWidgets('captures store screenshots of the main screens', (tester) async {
    // --dart-define=ALL_SCREEN=true (tool/screenshots/capture.sh's ALL_SCREEN
    // flag) captures every screen the walkthrough visits instead of just the
    // curated store subset below.
    const allScreen = bool.fromEnvironment('ALL_SCREEN', defaultValue: false);
    // --dart-define=TRACK_CURRENT_THEME=true (tool/screenshots/capture.sh's
    // TRACK_CURRENT_THEME flag) opts into whatever skeleton_core's
    // SeasonalTheme would naturally pick for today's real date; default
    // false forces the plain default theme so marketing frames stay
    // deterministic.
    const trackCurrentTheme =
        bool.fromEnvironment('TRACK_CURRENT_THEME', defaultValue: false);
    await runScreenWalkthrough(
      tester,
      binding,
      landscape: false,
      nativeViewport: true,
      seedDemoData: true,
      forceDefaultTheme: !trackCurrentTheme,
      // Base names (the part after the 'portrait_' prefix). Keep ≤ 8 for Play.
      captureOnly: allScreen
          ? null
          : const {
              '01_home',
              '05_select_play_mode',
              '07_play_screen',
              '08_game_over',
              '04_leaderboard',
              '09_combat_setup',
              '12_combat_play',
              '13_combat_game_end',
            },
    );
  });
}
