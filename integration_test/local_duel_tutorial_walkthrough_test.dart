import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/tutorial_script.dart';
import 'package:nucatch/screens/menu_screens/player/nu_combat_mode_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_local_duel_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_select_play_mode_screen_wired.dart';

import 'tour_test_harness.dart';

/// Just-in-time Pass & Play practice on real hardware: a returning player
/// who has already seen the Combat practice opens Combat Mode (nothing
/// starts) and taps **Pass & Play** for the first time — the Local Duel
/// practice runs instead of the real local duel, with the real
/// tap-to-answer on `LocalDuelTap`, the real "Ready" tap on
/// `LocalDuelRematch`, Previous/Next inside the arc and none on its first
/// card. **Done** lands back on the Combat Mode screen.
///
/// One `testWidgets` per file (`app.main()` singletons). Same
/// `--dart-define`s as `tour_guide_test.dart`.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Pass & Play practice starts on first Pass & Play tap',
      (tester) async {
    final h = await TourHarness.launch(tester,
        prefs: TourHarness.returningPlayerPrefs(seen: {
          TutorialArc.regular,
          TutorialArc.pickRight,
          TutorialArc.combat,
        }));

    await h.openPlayModePicker();
    await h.tapChoiceCard(NuChoiceCardVariant.combat,
        within: find.byType(NuSelectPlayModeScreenWired));
    expect(await h.waitFor(find.byType(NuCombatModeScreenWired)), isTrue,
        reason: 'Combat Mode card should reach the combat setup screen');
    await h.doWait(1.5);
    expect(h.tutorial().isActive, isFalse,
        reason: 'Combat already taught: opening Combat Mode starts nothing');

    // Combat Mode reuses `NuChoiceCardVariant.combat` for its Pass & Play
    // card — scoped to this screen's subtree.
    await h.tapChoiceCard(NuChoiceCardVariant.combat,
        within: find.byType(NuCombatModeScreenWired));
    expect(await h.waitFor(find.byType(NuLocalDuelScreenWired), maxSeconds: 20),
        isTrue,
        reason: 'first Pass & Play tap should open the local duel practice');
    await h.walkArc(TutorialArc.localDuel);

    h.step('asserting Done returned to Combat Mode');
    bool onTop(Type type) => find
        .byWidgetPredicate((w) => w.runtimeType == type)
        .evaluate()
        .any((e) => ModalRoute.of(e)?.isCurrent ?? false);
    expect(await h.waitUntil(() => onTop(NuCombatModeScreenWired)), isTrue,
        reason: 'Done should land back on the Combat Mode screen');
    await h.expectGone(find.byType(NuLocalDuelScreenWired),
        reason: 'the practice local duel should be torn down');
    expect(find.text(h.skipText), findsNothing,
        reason: 'no tour card should be left behind');
    expect(await h.persistedSeen(TutorialArc.localDuel), isTrue);

    // A second Pass & Play tap now opens the real local duel.
    await h.tapChoiceCard(NuChoiceCardVariant.combat,
        within: find.byType(NuCombatModeScreenWired));
    expect(await h.waitFor(find.byType(NuLocalDuelScreenWired), maxSeconds: 20),
        isTrue,
        reason: 'second Pass & Play tap should open the real local duel');
    expect(h.tutorial().isActive, isFalse,
        reason: 'Pass & Play must not be taught twice');
    await h.stopAudio();
    h.step('done');
  });
}
