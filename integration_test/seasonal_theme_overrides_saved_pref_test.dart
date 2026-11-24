import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/main.dart' as app;
import 'package:nucatch/screens/menu_screens/nu_home_screen_wired.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart' show PreferencesKey;

/// Real, unforced app boot proving the stronger half of
/// `NuThemeCubit.initialize()`'s seasonal override
/// (`lib/design/theme/nu_theme_cubit.dart`): the active season wins even
/// when a *different* theme is already saved to SharedPreferences (e.g. the
/// user picked Neon Arcade in Settings last month) — the season isn't just
/// a fallback for a fresh install, it displaces an existing choice for as
/// long as its window is active. Companion to
/// `seasonal_theme_auto_activation_test.dart` (the clean-install case). One
/// `testWidgets` per file (CLAUDE.md "Integration tests").
///
/// Only valid while today's real date sits inside the Christmas & New Year
/// window — see that companion file's docs for why.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'the Christmas & New Year season overrides a saved Neon Arcade preference',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await prefs.setBool(PreferencesKey.IS_MUTED, true);
    await prefs.setBool('has_completed_tour', true);
    await prefs.setString(PreferencesKey.LOCALE, 'en');
    // Simulate a user who manually picked a non-seasonal theme in Settings
    // before this seasonal window began.
    await prefs.setString('nu_theme_id', NuThemeId.neonArcade.name);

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
        reason: 'the season must override the saved Neon Arcade preference '
            'while its window is active');

    expect(prefs.getString('nu_theme_id'), NuThemeId.neonArcade.name,
        reason: 'the seasonal override must not overwrite the stored '
            'preference, so it resumes once the season ends');
  });
}
