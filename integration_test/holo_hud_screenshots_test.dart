import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'holo_hud_theme_walkthrough.dart';

/// Holo HUD theme capture — phone portrait. Forces the Holo HUD Nu theme on
/// (via `runHoloHudThemeWalkthrough`), then walks every reachable screen
/// capturing a frame of each. Pass `--dart-define=SHOT_DIR=<abs host path>`
/// to write the PNGs there. See `screen_walkthrough.dart` for the walk
/// itself and why each form factor lives in its own single-`testWidgets`
/// file.
///
/// NOTE: `NuThemeCubit.initialize()` only emits a forced theme id when
/// `NuThemeRegistry.isImplemented(id)` is true (`lib/design/theme/
/// nu_theme_cubit.dart`); it silently falls back to the default (Teal Glow)
/// otherwise rather than throwing. `NuThemeRegistry` is intentionally out
/// of scope for this theme's own worktree (orchestrator wires it later), so
/// until that registration lands, running this file through the full app
/// captures Teal Glow, not Holo HUD — this file is wired correctly and will
/// start capturing Holo HUD the moment the registry entry is added, but it
/// cannot be used as real Holo HUD evidence before then. The widget tests
/// in `test/design/holo_hud_*_test.dart` build `NuThemeBundle(holoHudTheme,
/// holoHudMotion)` directly, bypassing the registry, and are this theme's
/// actual verification evidence until the registry lands.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'Holo HUD theme renders across every reachable screen (phone portrait)',
      (tester) async {
    await runHoloHudThemeWalkthrough(tester, binding,
        landscape: false, seedDemoData: true);
  });
}
