import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:skeleton_core/skeleton_core.dart' show TourStep;

import 'package:nucatch/blocs/objects/tutorial/tutorial_state.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/tutorial_script.dart';
import 'package:nucatch/screens/menu_screens/player/nu_difficulty_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_pick_right_gameplay_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_select_play_mode_screen_wired.dart';

import 'tour_test_harness.dart';

/// A brand-new player skips the onboarding tour on its very first card —
/// Pick Right is still taught the first time they open it (skipping the
/// tour never costs them the just-in-time arcs). Skip on the Pick Right
/// practice itself then drops straight into a real Pick Right round, since
/// that's the mode they just chose.
///
/// One `testWidgets` per file (`app.main()` singletons). Same
/// `--dart-define`s as `tour_guide_test.dart`.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('skip the tour on first run, then Pick Right still teaches',
      (tester) async {
    // Fresh install: no prefs, so the tour auto-starts.
    final h = await TourHarness.launch(tester);

    await h.checkMenuStep(TourStep.welcome);
    h.step('skipping the tour on its first card');
    await h.tapInCard(h.skipText, 'menu welcome');
    expect(await h.waitUntil(() => !h.tour().isTourActive), isTrue,
        reason: 'Skip should end the tour');
    expect(h.tutorial().isActive, isFalse,
        reason: 'skipping the menu tour starts no practice');

    await h.openPlayModePicker();
    await h.tapChoiceCard(NuChoiceCardVariant.solo,
        within: find.byType(NuSelectPlayModeScreenWired));
    expect(await h.waitFor(find.byType(NuDifficultyScreenWired)), isTrue,
        reason: 'Solo should reach the difficulty picker');
    await h.tapChoiceCard(NuChoiceCardVariant.pickRight,
        within: find.byType(NuDifficultyScreenWired));

    expect(
        await h.waitFor(find.byType(NuPickRightGameplayScreenWired),
            maxSeconds: 20),
        isTrue,
        reason: 'first Pick Right tap should open the Pick Right screen');
    await h.expectArcStarted(TutorialArc.pickRight);
    final first = TutorialScript.firstIndexOf(TutorialArc.pickRight);
    await h.checkSeed(first);
    await h.checkLesson(first, TutorialPhase.explain);
    await h.expectNoPreviousOnFirstLesson(TutorialArc.pickRight);

    h.step('skipping the Pick Right practice');
    await h.tapInCard(h.skipText, h.lessonKey(first));
    expect(await h.waitUntil(() => !h.tutorial().isActive), isTrue,
        reason: 'Skip should end the Pick Right practice');
    expect(h.tutorial().skipped, isTrue);
    await h.expectRealSoloRound(pickRight: true);
    expect(await h.persistedSeen(TutorialArc.pickRight), isTrue,
        reason: 'a skipped arc counts as seen');
    expect(h.tour().isTourActive, isFalse);
    await h.stopAudio();
    h.step('done');
  });
}
