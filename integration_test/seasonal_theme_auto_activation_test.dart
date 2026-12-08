import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/main.dart' as app;
import 'package:nucatch/screens/menu_screens/nu_home_screen_wired.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart' show PreferencesKey;

/// Real, unforced app boot (no `forceNuTheme`, unlike every other
/// `*_theme_walkthrough.dart` in this directory) — proves
/// `NuThemeCubit.initialize()` actually auto-activates the Christmas & New
/// Year theme from the real clock on a day inside its window
/// (`resolveSeasonalTheme`'s Dec 25 +/- 40/7 window; see
/// `lib/design/theme/nu_seasonal_theme.dart`), not just that the pure
/// resolver function returns the right id in a unit test. One `testWidgets`
/// per file (CLAUDE.md "Integration tests" — `app.main()` sets up
/// process-wide singletons that don't tear down between calls).
///
/// This test is only valid while today's real date sits inside the
/// Christmas & New Year window (Nov 15 -> Jan 1 relative to whichever
/// calendar year is nearest) — outside that window it should fail, which is
/// expected and not a regression; retire or re-date it once this seasonal
/// theme is no longer current.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'a clean install auto-activates the Christmas & New Year theme today, with no theme forced',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await prefs.setBool(PreferencesKey.IS_MUTED, true);
    // Skip the onboarding tour so its spotlight overlay can't steal the
    // first tap/assertion below — this test is about the theme, not the
    // tour.
    await prefs.setBool('has_completed_tour', true);
    await prefs.setString(PreferencesKey.LOCALE, 'en');

    app.main();

    // A cold Firebase/FCM init (ahead of the first frame, in `onInit`) can
    // occasionally run much slower than the home screen's own render time —
    // give it a generous budget rather than racing it.
    bool foundHome = false;
    for (int i = 0; i < 180; i++) {
      await tester.pump(const Duration(milliseconds: 500));
      if (find.byType(NuHomeScreenWired).evaluate().isNotEmpty) {
        foundHome = true;
        break;
      }
    }
    expect(foundHome, isTrue, reason: 'home screen never appeared');

    final themeId = tester
        .element(find.byType(NuHomeScreenWired))
        .read<NuThemeCubit>()
        .state;
    expect(themeId, NuThemeId.christmasNewYear,
        reason: 'today is inside the Christmas & New Year window, and nothing '
            'was saved to SharedPreferences, so the real NuThemeCubit.'
            'initialize() should auto-activate it with no forcing');
  });
}
