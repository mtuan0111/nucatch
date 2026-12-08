import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'neon_arcade_theme_walkthrough.dart';

/// Neon Arcade theme capture — phone portrait. Forces the Neon Arcade Nu
/// theme on (via `runNeonArcadeThemeWalkthrough`), then walks every
/// reachable screen capturing a frame of each. Pass
/// `--dart-define=SHOT_DIR=<abs host path>` to write the PNGs there (works
/// under plain `flutter test` on an iOS simulator — the sandbox is a host
/// directory). See `screen_walkthrough.dart` for the walk itself and why
/// each form factor lives in its own single-`testWidgets` file. Same
/// pattern as `cosmic_screenshots_test.dart`.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'Neon Arcade theme renders across every reachable screen (phone portrait)',
      (tester) async {
    await runNeonArcadeThemeWalkthrough(tester, binding,
        landscape: false, seedDemoData: true);
  });
}
