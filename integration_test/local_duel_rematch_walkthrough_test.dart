import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nucatch/design/nu_design.dart'
    show NuChoiceCard, NuChoiceCardVariant, NuKeypad, NuPrimaryButton;
import 'package:nucatch/helpers/const.dart'
    show kCombatCountDown, kCombatInitialLives;
import 'package:nucatch/main.dart' as app;
import 'package:nucatch/screens/menu_screens/nu_home_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_combat_mode_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_local_duel_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_select_play_mode_screen_wired.dart';
import 'package:nucatch/services/ai_greeting_service.dart';
import 'package:nucatch/services/combat_ble_service.dart';
import 'package:nucatch/services/fcm_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart'
    show MenuBloc, MenuOption, PreferencesKey, SelectOption;

/// Real on-device walkthrough of the "Pass & Play" rematch handshake —
/// plays 3 full matches back to back, tapping each side's own "Ready –
/// Play Again" button between matches 1->2 and 2->3 (the real
/// `CombatRestartReady` flow, see `nu_local_duel_screen.dart`'s
/// `_resultHalf`/`nu_local_duel_screen_wired.dart`'s `_resultFor`), rather
/// than returning to the main menu like `local_duel_walkthrough_test.dart`
/// does. One `testWidgets` per file (CLAUDE.md "Integration tests" —
/// `app.main()` sets up process-wide singletons that don't tear down
/// between calls), same tablet-landscape boot sequence as
/// `local_duel_walkthrough_test.dart`.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'Pass & Play: 3 matches in a row, tapping Ready to restart between '
      'each', (tester) async {
    FcmService.disablePermissionRequestForTest = true;
    AiGreetingService.disableForTest = true;
    CombatBleService.disableForTest = true;

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    // iPad-sized, landscape — satisfies `nuIsTablet(context) && land` so
    // the "Pass & Play" card actually renders on the Combat Mode screen.
    tester.view.physicalSize = const Size(2360, 1640);
    tester.view.devicePixelRatio = 2.0;

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await prefs.setBool(PreferencesKey.IS_MUTED, true);
    await prefs.setBool('has_completed_tour', true);
    await prefs.setString(PreferencesKey.LOCALE, 'en');

    app.main();

    Future<bool> waitFor(Finder finder, {int maxSeconds = 25}) async {
      for (int i = 0; i < maxSeconds * 2; i++) {
        if (finder.evaluate().isNotEmpty) return true;
        await tester.pump(const Duration(milliseconds: 500));
      }
      return finder.evaluate().isNotEmpty;
    }

    expect(await waitFor(find.byType(NuHomeScreenWired)), isTrue,
        reason: 'home screen never appeared');

    tester
        .element(find.byType(NuHomeScreenWired))
        .read<MenuBloc>()
        .add(SelectOption(option: MenuOption.start));
    expect(await waitFor(find.byType(NuSelectPlayModeScreenWired)), isTrue,
        reason: 'Start should reach the play-mode picker');

    // `nu_combat_mode_screen.dart` reuses `NuChoiceCardVariant.combat` for
    // both the top-level "Combat Mode" selector card (on Select Play Mode)
    // and the nested "Pass & Play" card (on Combat Mode) — scope each
    // search to its own screen's subtree to disambiguate (same fix as
    // `local_duel_walkthrough_test.dart`).
    Finder choiceCard(NuChoiceCardVariant variant, {Finder? within}) {
      final predicate = find
          .byWidgetPredicate((w) => w is NuChoiceCard && w.variant == variant);
      return within == null
          ? predicate
          : find.descendant(of: within, matching: predicate);
    }

    Future<void> tapCard(NuChoiceCardVariant variant, {Finder? within}) async {
      final finder = choiceCard(variant, within: within);
      expect(await waitFor(finder), isTrue,
          reason: 'expected a NuChoiceCard with variant $variant');
      tester.widget<NuChoiceCard>(finder.first).onPressed?.call();
      await tester.pump(const Duration(milliseconds: 500));
    }

    await tapCard(NuChoiceCardVariant.combat,
        within: find.byType(NuSelectPlayModeScreenWired));
    expect(await waitFor(find.byType(NuCombatModeScreenWired)), isTrue,
        reason: 'Combat Mode card should reach the combat setup screen');

    await tapCard(NuChoiceCardVariant.combat,
        within: find.byType(NuCombatModeScreenWired));
    expect(await waitFor(find.byType(NuLocalDuelScreenWired)), isTrue,
        reason: '"Pass & Play" should reach the local-duel wired screen');

    await tapCard(NuChoiceCardVariant.easy,
        within: find.byType(NuLocalDuelScreenWired));
    expect(await waitFor(find.byType(NuKeypad)), isTrue,
        reason: 'picking Easy should start the match and show the keypads');

    // Host (player 1) always loses every match in this script (we only
    // ever tap the wrong digit on its keypad), so `willStartFirst` keeps
    // choosing the host to go first again after every restart
    // (`combat_bloc.dart`'s `_restartGame`: the loser starts first) —
    // meaning this same "find the active keypad, tap '0' until it loses"
    // routine is valid across all 3 matches, not just the first.
    Future<void> playOneMatchToResultPanel(int matchNumber) async {
      expect(find.byType(NuKeypad), findsNWidgets(2),
          reason: 'match $matchNumber should show both independent keypads');

      // Match 1's host turn starts immediately (`_start()` dispatches
      // `CombatTurnStarted` directly), so its keypad goes active within a
      // couple of seconds. Matches 2+ remount both keypads during the
      // restart's intro/countdown phase (`_dataFor`'s `result` only depends
      // on `hasGameEnded`, not `combatStatus`) well before either goes
      // active — `isMyTurn` stays false until the real 6-second
      // `kCombatCountDown` finishes and `_restartGame` dispatches the next
      // `CombatTurnStarted`. Poll instead of a fixed settle so both cases
      // are covered without guessing which one this is.
      final hostKeypad = find.byWidgetPredicate(
        (widget) => widget is NuKeypad && widget.onDigit != null,
      );
      expect(
        await waitFor(hostKeypad, maxSeconds: kCombatCountDown + 10),
        isTrue,
        reason: 'match $matchNumber should have exactly one active keypad',
      );
      final wrongDigit =
          find.descendant(of: hostKeypad, matching: find.text('0'));
      expect(wrongDigit, findsOneWidget);

      // Each half swaps to its own perspective-based result panel once its
      // own match ends — host (player 1) loses here, so "You Win!" (shown
      // on player 2's half) is this match's actual end signal.
      final winnerText = find.text('You Win!');
      var ended = false;
      for (var i = 0; i < kCombatInitialLives + 3; i++) {
        if (winnerText.evaluate().isNotEmpty) {
          ended = true;
          break;
        }
        await tester.tap(wrongDigit);
        await tester.pump(const Duration(milliseconds: 400));
      }
      if (winnerText.evaluate().isNotEmpty) ended = true;

      expect(ended, isTrue,
          reason: 'match $matchNumber should have ended within the loop bound');
      // Settle the 500ms opponent-life-update animation-flag timer
      // (combat_bloc.dart `_onCombatOpponentLifeUpdate`) before asserting.
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('You Win!'), findsOneWidget,
          reason: 'match $matchNumber winner panel should show');
      expect(find.text('You Lose!'), findsOneWidget,
          reason: 'match $matchNumber loser panel should show');
      expect(find.byType(NuPrimaryButton), findsNWidgets(2),
          reason: 'match $matchNumber should offer a Ready button per half');
    }

    // Tap both halves' "Ready – Play Again" button — the real
    // `CombatRestartReady` handshake (`_resultFor`'s `onReady`) — then wait
    // for both sides' real `CombatBloc`s to restart (6s countdown,
    // `kCombatCountDown`, via `_restartGame`) and the next match's keypads
    // to reappear.
    Future<void> confirmRestart(int afterMatchNumber) async {
      final readyButtons = find.byType(NuPrimaryButton);
      expect(readyButtons, findsNWidgets(2));
      for (var i = 0; i < 2; i++) {
        final btn = find.byType(NuPrimaryButton).at(i);
        expect(tester.widget<NuPrimaryButton>(btn).onPressed, isNotNull,
            reason: 'Ready button $i after match $afterMatchNumber should '
                'still be tappable');
        await tester.tap(btn);
        await tester.pump(const Duration(milliseconds: 300));
      }

      // Both sides are now ready — `CombatBloc._restartGame` emits the
      // intro countdown immediately, then flips to `playing` after
      // `kCombatCountDown` real seconds. Real device message-exchange and
      // widget-rebuild overhead on top of that mandatory wait can eat
      // several more seconds, so budget well past the bare minimum rather
      // than the tightest theoretical bound.
      expect(
        await waitFor(find.byType(NuKeypad), maxSeconds: kCombatCountDown + 20),
        isTrue,
        reason: 'match ${afterMatchNumber + 1} should start after the '
            'restart countdown',
      );
      expect(find.byType(NuKeypad), findsNWidgets(2),
          reason: 'restarted match should show both independent keypads '
              'again');
      expect(find.byType(NuPrimaryButton), findsNothing,
          reason: 'result panel should be gone once the next match starts');
    }

    for (var match = 1; match <= 3; match++) {
      await playOneMatchToResultPanel(match);
      if (match < 3) {
        await confirmRestart(match);
      }
    }
  });
}
