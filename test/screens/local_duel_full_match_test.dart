import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/combat/combat_nav_cubit.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/design/theme/nu_theme_id.dart';
import 'package:nucatch/design/theme/nu_theme_registry.dart';
import 'package:nucatch/design/widgets/nu_keypad.dart';
import 'package:nucatch/design/widgets/nu_link_button.dart';
import 'package:nucatch/design/widgets/nu_primary_button.dart';
import 'package:nucatch/helpers/const.dart' show kCombatInitialLives;
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/screens/menu_screens/player/nu_local_duel_screen_wired.dart';
import 'package:skeleton_core/skeleton_core.dart'
    show AudioBloc, SettingBloc, SettingEvent, SettingState, VibrationBloc;

/// Same "satisfy the constructor/ambient read without touching platform
/// plugins" test-double pattern as `test/blocs/combat_pause_sync_test.dart`
/// and `test/blocs/combat/local_duel_handshake_test.dart`.
class _SilentAudio implements AudioBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _SilentVibration implements VibrationBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// The screen's menu dialog reads Sound / Vibrate from the ambient
/// `SettingBloc` (Pass & Play Pause Menu, idea 2026-12-26-08).
class _StubSettingBloc extends Bloc<SettingEvent, SettingState>
    implements SettingBloc {
  _StubSettingBloc() : super(SettingState());

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// Wraps [NuLocalDuelScreenWired] with the ambient ctx it reads
/// (`context.read<AudioBloc>()`/`context.read<VibrationBloc>()` in
/// `_start()`, `context.read<CombatNavCubit>()` for the difficulty screen's
/// back action and the end-dialog's "Main menu" button, `context.read<
/// TutorialCubit>()` in `initState()` to check whether a practice lesson
/// seeded this screen — inactive by default here, same ambient-provider
/// assumption as every other `*ScreenWired` class) plus the
/// MaterialApp/theme/localization shell every `Nu*` screen needs — same
/// `NuThemeRegistry.of(NuThemeId.tealGlow)` + `AppLocalizations.delegate`
/// wiring as `test/design/nu_difficulty_screen_test.dart`.
Widget _wrap(Widget child) {
  final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: bundle.toThemeData(),
    home: RepositoryProvider<AudioBloc>.value(
      value: _SilentAudio(),
      child: RepositoryProvider<VibrationBloc>.value(
        value: _SilentVibration(),
        child: BlocProvider<CombatNavCubit>(
          create: (_) => CombatNavCubit(),
          child: BlocProvider<TutorialCubit>(
            create: (_) => TutorialCubit(),
            child: BlocProvider<SettingBloc>(
              create: (_) => _StubSettingBloc(),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  Future<void> runFullMatch(WidgetTester tester, Size size) async {
    // `tester.binding.setSurfaceSize` is a no-op in this Flutter test setup
    // (MediaQuery kept reporting the default 800x600 regardless of the
    // requested size) — `tester.view.physicalSize` is the pattern already
    // proven correct in `nu_combat_mode_screen_test.dart` and
    // `nu_local_duel_screen_test.dart`.
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrap(const NuLocalDuelScreenWired()));
    await tester.pump();
    expect(tester.takeException(), isNull);

    // Difficulty picker is showing first — tap Easy. Digits in Easy's
    // generated target (`Helper().generateRandomNumber` with the default
    // `minLengthOfNumber: 1`) are always drawn from 1-9, never 0, which is
    // what makes digit '0' a deterministically-wrong tap below.
    expect(find.text('Easy'), findsOneWidget);
    await tester.tap(find.text('Easy'));
    await tester.pump();
    expect(tester.takeException(), isNull);

    // Split screen with both players' independent keypads is now up.
    expect(find.byType(NuKeypad), findsNWidgets(2));

    // Host (_p1Bloc) always gets the first turn. Let its turn-start
    // sequence (challenge generation + the level-1 "show" delay) fully
    // settle before tapping — generous real-world margin, same spirit as
    // `local_duel_handshake_test.dart`'s 2000ms wait for the equivalent
    // handshake, with extra room since this also has to clear the UI
    // rebuild on top of the bloc transition.
    await tester.pump(const Duration(milliseconds: 3000));
    expect(tester.takeException(), isNull);

    // Host (_p1Bloc) always gets the first turn, so its keypad is the one
    // with a live `onDigit` callback — found by predicate rather than tree
    // order, since which half comes first differs by orientation
    // (`nu_local_duel_screen.dart`'s `split`: player 1 first in the
    // landscape Row, but player 2 first in the portrait Column, so it
    // reads right-side-up to whoever is sitting opposite).
    final hostKeypad = find.byWidgetPredicate(
      (widget) => widget is NuKeypad && widget.onDigit != null,
    );
    expect(hostKeypad, findsOneWidget);
    final wrongDigit =
        find.descendant(of: hostKeypad, matching: find.text('0'));
    expect(wrongDigit, findsOneWidget);

    // Host (player 1) is the one losing lives in this test, so its half
    // shows the loser's perspective title while player 2's half shows the
    // winner's — each half swaps to its own `NuLocalDuelResultData` panel
    // independently (see `nu_local_duel_screen_wired.dart`'s `_resultFor`).
    final winnerText = find.text('You Win!');
    var ended = false;

    // kCombatInitialLives wrong taps in a row exhaust the host's lives;
    // loop with margin in case an early tap lands before the bloc is
    // actually ready to accept it.
    for (var i = 0; i < kCombatInitialLives + 3; i++) {
      if (winnerText.evaluate().isNotEmpty) {
        ended = true;
        break;
      }
      await tester.tap(wrongDigit);
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
    }
    if (winnerText.evaluate().isNotEmpty) {
      ended = true;
    }

    expect(ended, isTrue,
        reason: 'match should have ended within the loop bound');

    // Each wrong tap fires CombatOpponentLifeUpdate on the other side's
    // bloc, which holds a 500ms `Future.delayed` open (combat_bloc.dart
    // `_onCombatOpponentLifeUpdate`) before resetting its blink-animation
    // flag. The last tap's 400ms pump above isn't always enough to drain
    // it, which leaves a pending Timer past the test's own teardown
    // unmount — settle it explicitly before finishing.
    await tester.pump(const Duration(milliseconds: 600));

    // Both halves have independently swapped to their own result panel —
    // player 2 (winner) sees "You Win!", player 1 (loser) sees "You Lose!".
    expect(find.text('You Win!'), findsOneWidget);
    expect(find.text('You Lose!'), findsOneWidget);
    // Each half's rematch panel has its own "Ready – Play Again" button
    // (NuPrimaryButton) and its own "Main menu" link (NuLinkButton) — no
    // more shared NuDialog with a single "Main menu" action.
    expect(
      tester
          .widgetList<NuPrimaryButton>(find.byType(NuPrimaryButton))
          .map((w) => w.label),
      everyElement('Ready – Play Again'),
    );
    expect(find.byType(NuPrimaryButton), findsNWidgets(2));
    expect(
      tester
          .widgetList<NuLinkButton>(find.byType(NuLinkButton))
          .map((w) => w.label),
      everyElement('Main menu'),
    );
    expect(find.byType(NuLinkButton), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  }

  testWidgets(
    'host losing all lives ends a real Pass & Play match with Player 2 '
    'declared the winner (tablet landscape)',
    (tester) async {
      // Tablet-landscape size — same family `test/design/
      // nu_local_duel_screen_test.dart` sizes its surface to; the
      // already-shipped case, unchanged Row/left-right split.
      await runFullMatch(tester, const Size(1024, 768));
    },
  );

  testWidgets(
    'host losing all lives ends a real Pass & Play match with Player 2 '
    'declared the winner (phone portrait, Column/top-bottom split)',
    (tester) async {
      // Larger phone portrait (428x926) — above `fitsLocalDuel`'s floor
      // (confirmed in `.plans/local-duel-orientation-split/PLAN-LOG.md`
      // Step 5b), exercises the new Column/top-bottom split end to end.
      await runFullMatch(tester, const Size(428, 926));
    },
  );

  testWidgets(
    'rotating mid-match reflows the split axis instantly with no timer '
    'pause and the keypad stays immediately tappable',
    (tester) async {
      // Starts landscape (Row/left-right, 926x428 — above the floor), then
      // rotates to the same device's portrait size (428x926, also above
      // the floor) mid-round. `NuLocalDuelScreenWired`'s State does not mix
      // in `GamePauseGuard` (confirmed by reading the file — no such
      // mixin), so there is no layout-change pause hold to trigger here;
      // this test guards that invariant rather than exercising a pause
      // path that would need to be un-done.
      tester.view.physicalSize = const Size(926, 428);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_wrap(const NuLocalDuelScreenWired()));
      await tester.pump();
      await tester.tap(find.text('Easy'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 3000));
      expect(tester.takeException(), isNull);
      expect(find.byType(NuKeypad), findsNWidgets(2));

      // Landscape: player 2's keypad sits to the right of player 1's.
      final p1CenterBefore = tester.getCenter(find.byType(NuKeypad).at(0));
      final p2CenterBefore = tester.getCenter(find.byType(NuKeypad).at(1));
      expect(p2CenterBefore.dx, greaterThan(p1CenterBefore.dx));

      // Rotate — a single resize + one pump, no settle delay, to prove the
      // reflow itself is instant (no countdown/overlay in between).
      tester.view.physicalSize = const Size(428, 926);
      await tester.pump();
      expect(tester.takeException(), isNull,
          reason: 'rotation must reflow without throwing');

      // No end-of-match result panel appeared from the rotation itself (the
      // match hasn't ended — the only thing that would show a
      // NuPrimaryButton/"You Win!"/"You Lose!" result panel on this screen
      // is a half whose own match has ended, which neither has).
      expect(find.byType(NuPrimaryButton), findsNothing);
      expect(find.byType(NuKeypad), findsNWidgets(2));

      // Portrait: the split axis has flipped to top/bottom — which half
      // lands on top swaps too (player 2 first in the portrait Column vs.
      // player 1 first in the landscape Row, see
      // `nu_local_duel_screen.dart`'s `split`), so re-identify each half
      // by index position only after confirming the axis flipped, not by
      // reusing the pre-rotation `.at(0)`/`.at(1)` meaning.
      final keypadAfter0Center = tester.getCenter(find.byType(NuKeypad).at(0));
      final keypadAfter1Center = tester.getCenter(find.byType(NuKeypad).at(1));
      expect(keypadAfter1Center.dy, greaterThan(keypadAfter0Center.dy),
          reason: 'split axis should have flipped to top/bottom');

      // The host's keypad is immediately tappable post-rotation — no pause
      // is blocking input (a paused timer wouldn't itself disable taps
      // here, but a successful tap registering proves the screen rebuilt
      // into a fully live, interactive state right away, not a frozen
      // one). Found by its live `onDigit` rather than tree index, since
      // index no longer identifies the host after the axis flip above.
      final hostKeypad = find.byWidgetPredicate(
        (widget) => widget is NuKeypad && widget.onDigit != null,
      );
      expect(hostKeypad, findsOneWidget);
      final digit = find.descendant(of: hostKeypad, matching: find.text('0'));
      expect(digit, findsOneWidget);
      await tester.tap(digit);
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);

      // Same pending-Timer drain as `runFullMatch` above (combat_bloc.dart's
      // `_onCombatOpponentLifeUpdate` 500ms blink-reset) — settle it before
      // the test's own teardown unmounts the tree.
      await tester.pump(const Duration(milliseconds: 600));
    },
  );
}
