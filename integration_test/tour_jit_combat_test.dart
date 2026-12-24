import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/tutorial_script.dart';
import 'package:nucatch/screens/menu_screens/player/nu_combat_duel_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_combat_mode_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_select_play_mode_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_you_win_screen_wired.dart';

import 'tour_test_harness.dart';

/// Just-in-time Combat practice: a returning player (tour done, Combat
/// never taught) opens Combat Mode for the first time — the practice duel
/// starts straight away (no Host/Join), is walked forwards and back with
/// no Previous on its first card, and **Done** lands back on the Combat
/// Mode screen with nothing of the practice left behind.
///
/// One `testWidgets` per file (`app.main()` singletons). Same
/// `--dart-define`s as `tour_guide_test.dart`.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Combat practice starts on first Combat Mode open',
      (tester) async {
    final h = await TourHarness.launch(tester,
        prefs: TourHarness.returningPlayerPrefs(
            seen: {TutorialArc.regular, TutorialArc.pickRight}));

    await h.openPlayModePicker();
    await h.tapChoiceCard(NuChoiceCardVariant.combat,
        within: find.byType(NuSelectPlayModeScreenWired));
    expect(
        await h.waitFor(find.byType(NuCombatDuelScreenWired), maxSeconds: 20),
        isTrue,
        reason: 'first Combat Mode open should go into the practice duel');
    await h.walkArc(TutorialArc.combat);

    h.step('asserting Done returned to Combat Mode');
    bool onTop(Type type) => find
        .byWidgetPredicate((w) => w.runtimeType == type)
        .evaluate()
        .any((e) => ModalRoute.of(e)?.isCurrent ?? false);
    expect(await h.waitUntil(() => onTop(NuCombatModeScreenWired)), isTrue,
        reason: 'Done should land back on the Combat Mode screen');
    await h.expectGone(find.byType(NuCombatDuelScreenWired),
        reason: 'the practice duel should be torn down');
    await h.expectGone(find.byType(NuYouWinScreenWired),
        reason: 'the practice result screen should be torn down');
    expect(find.text(h.skipText), findsNothing,
        reason: 'no tour card should be left behind');
    expect(await h.persistedSeen(TutorialArc.combat), isTrue);
    expect(h.tutorial().hasSeen(TutorialArc.localDuel), isFalse,
        reason: 'Pass & Play is still taught on its own first tap');

    // Coming back to Combat Mode later never re-teaches it.
    await h.doWait(2);
    expect(h.tutorial().isActive, isFalse,
        reason: 'Combat Mode must not start the practice again');
    await h.stopAudio();
    h.step('done');
  });
}
