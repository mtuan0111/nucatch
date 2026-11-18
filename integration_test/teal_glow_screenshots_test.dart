import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'teal_glow_theme_walkthrough.dart';

/// Teal Glow theme capture — phone portrait. Forces the Teal Glow Nu theme
/// on (via `runTealGlowThemeWalkthrough`), then walks every reachable screen
/// capturing a frame of each. Pass `--dart-define=SHOT_DIR=<abs host path>`
/// to write the PNGs there (works under plain `flutter test` on an iOS
/// simulator — the sandbox is a host directory). See `screen_walkthrough.dart`
/// for the walk itself and why each form factor lives in its own single-
/// `testWidgets` file. Mirrors `cosmic_screenshots_test.dart`'s pattern —
/// this is the audit-evidence capture for the Teal Glow parity pass
/// (`design/refs/html/teal_registry.html` / `teal_screens_*.html`).
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'Teal Glow theme renders across every reachable screen (phone portrait)',
      (tester) async {
    await runTealGlowThemeWalkthrough(tester, binding,
        landscape: false, seedDemoData: true);
  });
}
