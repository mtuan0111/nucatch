import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'christmas_new_year_theme_walkthrough.dart';

/// Christmas & New Year theme capture — phone portrait. Forces the theme on
/// (via `runChristmasNewYearThemeWalkthrough`), then walks every reachable
/// screen capturing a frame of each. Mirrors `teal_glow_screenshots_test.dart`
/// — the audit-evidence capture for this seasonal theme
/// (`.plans/seasonal-holiday-themes/PLAN.md` AC-4).
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'Christmas & New Year theme renders across every reachable screen (phone portrait)',
      (tester) async {
    await runChristmasNewYearThemeWalkthrough(tester, binding,
        landscape: false, seedDemoData: true);
  });
}
