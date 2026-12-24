import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/tutorial_script.dart';
import 'package:nucatch/screens/menu_screens/player/nu_difficulty_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_pick_right_gameplay_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_select_play_mode_screen_wired.dart';

import 'tour_test_harness.dart';

/// Just-in-time Pick Right practice: a returning player (tour done, Pick
/// Right never taught) taps Pick Right on the difficulty screen for the
/// first time — the practice runs instead of the 3-2-1, walked forwards and
/// back with no Previous on its first card, and its **Play** starts a real
/// Pick Right round. A second visit then plays straight away.
///
/// One `testWidgets` per file (`app.main()` singletons). Same
/// `--dart-define`s as `tour_guide_test.dart`.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Pick Right practice starts on first Pick Right tap',
      (tester) async {
    final h = await TourHarness.launch(tester,
        prefs: TourHarness.returningPlayerPrefs(seen: {TutorialArc.regular}));

    await h.openPlayModePicker();
    expect(h.tour().isTourActive, isFalse, reason: 'tour already done');
    await h.tapChoiceCard(NuChoiceCardVariant.solo,
        within: find.byType(NuSelectPlayModeScreenWired));
    expect(await h.waitFor(find.byType(NuDifficultyScreenWired)), isTrue,
        reason: 'Solo should reach the difficulty picker');
    expect(h.tutorial().isActive, isFalse,
        reason: 'opening the difficulty screen alone teaches nothing');

    await h.tapChoiceCard(NuChoiceCardVariant.pickRight,
        within: find.byType(NuDifficultyScreenWired));
    expect(
        await h.waitFor(find.byType(NuPickRightGameplayScreenWired),
            maxSeconds: 20),
        isTrue,
        reason: 'first Pick Right tap should open the Pick Right screen');
    await h.walkArc(TutorialArc.pickRight);

    h.step('asserting a real Pick Right round after Play');
    await h.expectRealSoloRound(pickRight: true);
    expect(await h.persistedSeen(TutorialArc.pickRight), isTrue);
    expect(h.tour().isTourActive, isFalse);
    await h.stopAudio();
    h.step('done');
  });
}
