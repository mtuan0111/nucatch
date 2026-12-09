import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nucatch/design/nu_design.dart'
    show
        NuChoiceCard,
        NuChoiceCardVariant,
        NuKeypad,
        NuLinkButton,
        NuPrimaryButton;
import 'package:nucatch/helpers/const.dart' show kCombatInitialLives;
import 'package:nucatch/localization/app_localizations.dart';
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

/// Real on-device walkthrough of the "Pass & Play" same-device Combat duel
/// at a **phone-portrait** window, forced the same way
/// `local_duel_walkthrough_test.dart` forces tablet-landscape — the feature
/// is now gated on `fitsLocalDuel(context)`
/// (`.plans/local-duel-orientation-split/`), which a larger phone portrait
/// window (428x926) clears (confirmed in that plan's PLAN-LOG Step 5b; a
/// small phone like 390x844 does not and is intentionally left untested
/// here since it should stay hidden). One `testWidgets` per file (CLAUDE.md
/// "Integration tests" — `app.main()` sets up process-wide singletons that
/// don't tear down between calls).
///
/// Drives the full real path: Home -> Start -> Combat Mode -> "Pass & Play"
/// card -> Easy difficulty -> a real match to completion through the new
/// `Column`/top-bottom split, taps routed through the actual widget tree /
/// real `CombatBloc` pair (via `LocalLoopbackCombatService`), not seeded.
/// Mirrors `local_duel_walkthrough_test.dart` and
/// `test/screens/local_duel_full_match_test.dart`'s win-condition drive.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'Pass & Play (phone portrait): Home -> Combat Mode -> local duel '
      'reaches a real win/lose end state', (tester) async {
    FcmService.disablePermissionRequestForTest = true;
    AiGreetingService.disableForTest = true;
    CombatBleService.disableForTest = true;

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    // Larger-phone-portrait window (428x926 logical) — above
    // `fitsLocalDuel`'s floor, so the "Pass & Play" card actually renders
    // on the Combat Mode screen and the new top/bottom split is exercised.
    tester.view.physicalSize = const Size(856, 1852);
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

    // Dispatching `SelectOption` directly on the real `MenuBloc` is the
    // same fallback `screen_walkthrough.dart`'s `tapMenuOptionAndWait`
    // uses after a flaky synthetic tap — it is exactly what a real tap on
    // the "Start" menu button triggers, just without depending on
    // gesture/hit-testing timing.
    tester
        .element(find.byType(NuHomeScreenWired))
        .read<MenuBloc>()
        .add(SelectOption(option: MenuOption.start));
    expect(await waitFor(find.byType(NuSelectPlayModeScreenWired)), isTrue,
        reason: 'Start should reach the play-mode picker');

    // `nu_combat_mode_screen.dart` reuses `NuChoiceCardVariant.combat` for
    // both the top-level "Combat Mode" selector card (on Select Play Mode)
    // and the nested "Pass & Play" card (on Combat Mode) — a global,
    // unscoped variant search can match the outer screen's now-hidden-but-
    // still-mounted card instead of the new one (Flutter's declarative
    // `Navigator` keeps lower pages in the element tree). Scoping each
    // search to its own screen's subtree via [within] disambiguates.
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
        reason: '"Pass & Play" should reach the local-duel wired screen '
            'even at phone-portrait size');

    await tapCard(NuChoiceCardVariant.easy,
        within: find.byType(NuLocalDuelScreenWired));
    expect(await waitFor(find.byType(NuKeypad)), isTrue,
        reason: 'picking Easy should start the match and show the keypads');
    expect(find.byType(NuKeypad), findsNWidgets(2),
        reason: 'both players should have their own independent keypad');

    // Player 2's half is stacked below player 1's in the new top/bottom
    // split (portrait) — the direct-widget-test equivalent of this is
    // `test/design/nu_local_duel_screen_test.dart`'s "phone portrait
    // splits top/bottom" case; this confirms the same axis on-device,
    // through the real navigation path.
    final p1Center = tester.getCenter(find.byType(NuKeypad).at(0));
    final p2Center = tester.getCenter(find.byType(NuKeypad).at(1));
    expect(p2Center.dy, greaterThan(p1Center.dy),
        reason: 'phone portrait should stack player 2 below player 1');

    // Host (player 1, top/unrotated half) always gets the first turn —
    // give its turn-start sequence time to settle before tapping.
    await tester.pump(const Duration(milliseconds: 3000));

    final hostKeypad = find.byType(NuKeypad).at(0);
    final wrongDigit =
        find.descendant(of: hostKeypad, matching: find.text('0'));
    expect(wrongDigit, findsOneWidget);

    // Host (player 1) is the one losing lives here, so its half swaps to
    // the loser's result panel ("You Lose!") while player 2's half swaps to
    // the winner's ("You Win!") — each half swaps independently, no shared
    // end-of-match dialog (see `nu_local_duel_screen_wired.dart`'s
    // `_resultFor`, mirrored in `test/screens/local_duel_full_match_test.dart`).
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
        reason: 'match should have ended within the loop bound');
    // Settle the 500ms opponent-life-update animation-flag timer
    // (combat_bloc.dart `_onCombatOpponentLifeUpdate`) before asserting.
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('You Win!'), findsOneWidget);
    expect(find.text('You Lose!'), findsOneWidget);

    final appL10n = AppLocalizations.of(
        tester.element(find.byType(NuLocalDuelScreenWired)))!;
    expect(
      tester
          .widgetList<NuPrimaryButton>(find.byType(NuPrimaryButton))
          .map((w) => w.label),
      everyElement(appL10n.readyPlayAgain),
    );
    expect(find.byType(NuPrimaryButton), findsNWidgets(2));
    expect(
      tester
          .widgetList<NuLinkButton>(find.byType(NuLinkButton))
          .map((w) => w.label),
      everyElement(appL10n.mainMenu),
    );
    expect(find.byType(NuLinkButton), findsNWidgets(2));

    // Confirm the winner's "Main menu" link actually returns to the mode
    // picker — invoking its onPressed directly is equivalent to a real tap
    // landing on the button (same proven pattern as `tapChoiceCard` above),
    // and closes both CombatBlocs via `_backToMenu` exactly as a real tap
    // would.
    tester
        .widget<NuLinkButton>(find.byType(NuLinkButton).first)
        .onPressed
        ?.call();
    expect(await waitFor(find.byType(NuCombatModeScreenWired)), isTrue,
        reason: 'Main menu should return to the Combat Mode setup screen');
  });
}
