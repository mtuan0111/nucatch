import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'bold_swiss_theme_walkthrough.dart';

/// Bold Swiss theme capture — phone portrait. Forces the Bold Swiss Nu
/// theme on (via `runBoldSwissThemeWalkthrough`), then walks every reachable
/// screen capturing a frame of each. Pass `--dart-define=SHOT_DIR=<abs host
/// path>` to write the PNGs there (works under plain `flutter test` on an
/// iOS simulator — the sandbox is a host directory). See
/// `screen_walkthrough.dart` for the walk itself and why each form factor
/// lives in its own single-`testWidgets` file.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'Bold Swiss theme renders across every reachable screen (phone portrait)',
      (tester) async {
    await runBoldSwissThemeWalkthrough(tester, binding,
        landscape: false, seedDemoData: true);
  });
}
