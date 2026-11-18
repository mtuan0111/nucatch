import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'doodle_notebook_theme_walkthrough.dart';

/// Doodle Notebook theme capture — phone portrait. Forces the Doodle
/// Notebook Nu theme on (via `runDoodleNotebookThemeWalkthrough`), then
/// walks every reachable screen capturing a frame of each. Pass
/// `--dart-define=SHOT_DIR=<abs host path>` to write the PNGs there (works
/// under plain `flutter test` on an iOS simulator — the sandbox is a host
/// directory). See `screen_walkthrough.dart` for the walk itself and why
/// each form factor lives in its own single-`testWidgets` file.
///
/// NOTE: `NuThemeRegistry` doesn't register `NuThemeId.doodleNotebook` yet
/// (wiring it is the orchestrator's job per this task's guardline, not this
/// worktree's). Until that lands, `NuThemeCubit.initialize` silently stays
/// on the default Teal Glow theme (`NuThemeRegistry.isImplemented` gates
/// the emit) — so running this file today captures Teal Glow, not Doodle
/// Notebook, without crashing. This file is scaffolding for after the
/// registry wiring; `test/design/doodle_notebook_spec_test.dart`
/// (bypassing the registry entirely via a directly-built `NuThemeBundle`)
/// is the real evidence of this theme's own rendering today.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'Doodle Notebook theme renders across every reachable screen (phone portrait)',
      (tester) async {
    await runDoodleNotebookThemeWalkthrough(tester, binding,
        landscape: false, seedDemoData: true);
  });
}
