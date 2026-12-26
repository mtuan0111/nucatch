import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/screens/nu_local_duel_screen.dart';
import 'package:nucatch/design/widgets/nu_dialog.dart';
import 'package:nucatch/design/widgets/nu_keypad.dart';
import 'package:nucatch/design/theme/nu_theme_id.dart';
import 'package:nucatch/design/theme/nu_theme_registry.dart';
import 'package:nucatch/localization/app_localizations.dart';

import '../support/nu_test_l10n.dart';

/// [NuLocalDuelScreen] smoke test — same `_Harness`/theme-wrapping/
/// surface-sizing pattern as `test/design/christmas_new_year_smoke_test.dart`
/// (Teal Glow instead of Christmas & New Year, since this screen has no
/// seasonal content of its own).
///
/// Drives real device size through [WidgetTester.view] (same pattern as
/// `test/design/nu_combat_mode_screen_test.dart`'s `_pumpAtSize`) rather
/// than an explicit nested `MediaQuery` override, so `MediaQuery.sizeOf`
/// inside the screen — which `resolveNuLayout`/`NuSizes.resolve` and this
/// screen's own orientation branch all read — actually matches the
/// intended test size instead of defaulting to `Size.zero`.
class _Harness extends StatelessWidget {
  final Widget child;

  const _Harness({required this.child});

  @override
  Widget build(BuildContext context) {
    final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
    return withNuL10n(Directionality(
      textDirection: TextDirection.ltr,
      child: Theme(
        data: bundle.toThemeData(),
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child,
        ),
      ),
    ));
  }
}

Future<void> _pumpAtSize(
    WidgetTester tester, Size size, NuLocalDuelScreen screen) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_Harness(child: screen));
  await tester.pump();
  await tester.pump();
}

void main() {
  // Tablet-landscape size (`NuSizes.resolve`'s tablet-land/ipad-land
  // family) — the original, already-shipped case; must keep rendering via
  // its original unchanged code path (see PLAN-LOG Step 3).
  const tabletLandscape = Size(1024, 768);

  testWidgets('renders both halves with two independent keypads, no throw',
      (tester) async {
    await _pumpAtSize(
      tester,
      tabletLandscape,
      NuLocalDuelScreen(
        player1: const NuLocalDuelPlayerData(
          label: 'Player 1',
          level: '4 · 1/3',
          score: '6',
          stars: 2,
          active: true,
          ringValue: '12',
          ringProgress: 0.8,
        ),
        player2: const NuLocalDuelPlayerData(
          label: 'Player 2',
          level: '3 · 2/3',
          score: '4',
          stars: 1,
          active: false,
          ringValue: '7',
          ringProgress: 0.5,
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(NuKeypad), findsNWidgets(2));
  });

  testWidgets(
      'rotated player-2 keypad still forwards taps through Transform.rotate',
      (tester) async {
    String? tappedDigit;
    await _pumpAtSize(
      tester,
      tabletLandscape,
      NuLocalDuelScreen(
        player1: const NuLocalDuelPlayerData(label: 'Player 1'),
        player2: NuLocalDuelPlayerData(
          label: 'Player 2',
          active: true,
          onDigit: (d) => tappedDigit = d,
        ),
      ),
    );
    expect(tester.takeException(), isNull);

    // The second NuKeypad in the tree is player 2's — rotated 180° via
    // Transform.rotate. Tapping its '5' key should still reach onDigit:
    // RenderTransform hit-tests against the inverse of its transform
    // matrix, not just the paint layer, so a rotated subtree's gestures
    // still route correctly.
    final player2Keypad = find.byType(NuKeypad).at(1);
    final digitFive =
        find.descendant(of: player2Keypad, matching: find.text('5'));
    expect(digitFive, findsOneWidget);

    await tester.tap(digitFive);
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(tappedDigit, '5');
  });

  group('orientation-aware split (phone + portrait support)', () {
    Future<void> expectSplitRenders(
      WidgetTester tester,
      Size size, {
      required bool expectColumnSplit,
    }) async {
      String? tappedDigit;
      await _pumpAtSize(
        tester,
        size,
        NuLocalDuelScreen(
          player1: const NuLocalDuelPlayerData(label: 'Player 1'),
          player2: NuLocalDuelPlayerData(
            label: 'Player 2',
            active: true,
            onDigit: (d) => tappedDigit = d,
          ),
        ),
      );

      expect(tester.takeException(), isNull,
          reason: 'no overflow/exception at $size');
      expect(find.byType(NuKeypad), findsNWidgets(2));

      // Which half comes first in the tree depends on split axis
      // (`nu_local_duel_screen.dart`'s `split`: player 1 first in the
      // landscape Row, but player 2 first in the portrait Column, so it
      // reads right-side-up to whoever is sitting opposite) — `onDigit`
      // isn't a reliable discriminator here (`_playerHalf` always wraps it
      // in a non-null closure when `active` is true, and both players are
      // active in this harness), so instead walk up from each player's own
      // `NuPlayerPanel` label to its half's `LayoutBuilder`
      // (`_playerHalf`'s root) and search down from there.
      Finder keypadFor(String label) => find.descendant(
            of: find
                .ancestor(
                  of: find.text(label),
                  matching: find.byType(LayoutBuilder),
                )
                .first,
            matching: find.byType(NuKeypad),
          );
      final player1Keypad = keypadFor('Player 1');
      final player2Keypad = keypadFor('Player 2');
      final digitFive =
          find.descendant(of: player2Keypad, matching: find.text('5'));
      expect(digitFive, findsOneWidget);
      await tester.tap(digitFive);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(tappedDigit, '5',
          reason: 'rotated player-2 keypad must still be tappable at $size');

      final center1 = tester.getCenter(player1Keypad);
      final center2 = tester.getCenter(player2Keypad);
      if (expectColumnSplit) {
        // Player 2's half renders first (top) in the portrait Column —
        // the non-rotated instigator (player 1) sits at the bottom,
        // nearest whoever is holding the device, while player 2's
        // rotated half is up top, reading right-side-up to someone
        // sitting opposite (see `nu_local_duel_screen.dart`'s `split`).
        expect(center1.dy, greaterThan(center2.dy),
            reason: 'portrait should stack player 1 below player 2 at $size');
      } else {
        expect(center2.dx, greaterThan(center1.dx),
            reason:
                'landscape should place player 2 to the right of player 1 at $size');
      }
    }

    testWidgets('tablet portrait splits top/bottom, no overflow',
        (tester) async {
      // ipad portrait reference (NuSizes.resolve's single `_ipad` bucket).
      await expectSplitRenders(tester, const Size(834, 1194),
          expectColumnSplit: true);
    });

    testWidgets('phone landscape splits left/right, no overflow',
        (tester) async {
      // `_phoneLand` reference (844×390).
      await expectSplitRenders(tester, const Size(844, 390),
          expectColumnSplit: false);
    });

    testWidgets('phone portrait splits top/bottom, no overflow',
        (tester) async {
      // Small-phone reference (390×844) — the tightest budget this screen
      // supports; exercises the whole-block FittedBox fallback path in
      // `_playerHalf` (see PLAN-LOG Step 3).
      await expectSplitRenders(tester, const Size(390, 844),
          expectColumnSplit: true);
    });

    testWidgets('larger phone portrait splits top/bottom, no overflow',
        (tester) async {
      await expectSplitRenders(tester, const Size(428, 926),
          expectColumnSplit: true);
    });
  });

  // Pass & Play Pause Menu (idea 2026-12-26-08): the same Menu dialog as
  // the Combat duel, over the whole split.
  group('menu dialog', () {
    Future<void> pumpMenu(WidgetTester tester, NuLocalDuelScreen screen) async {
      tester.view.physicalSize = tabletLandscape;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
        home: screen,
      ));
      await tester.pump();
    }

    Transform dialogTransform(WidgetTester tester) =>
        tester.widget<Transform>(find
            .ancestor(
                of: find.byType(NuDialog), matching: find.byType(Transform))
            .first);

    testWidgets(
        'shows Resume / Sound / Vibrate / Main menu and blocks the '
        'split underneath', (tester) async {
      var resumed = false;
      var mainMenu = false;
      var digits = 0;
      await pumpMenu(
        tester,
        NuLocalDuelScreen(
          player1: NuLocalDuelPlayerData(onDigit: (_) => digits++),
          menuOpen: true,
          onResume: () => resumed = true,
          onMainMenu: () => mainMenu = true,
        ),
      );
      expect(find.text('Menu'), findsOneWidget);
      expect(find.text('Sound on'), findsOneWidget);
      expect(find.text('Vibrate'), findsOneWidget);
      // Player 1 opened it (the only active seat): upright.
      expect(dialogTransform(tester).transform.isIdentity(), isTrue);

      await tester.tap(find.text('5').first, warnIfMissed: false);
      await tester.pump();
      expect(digits, 0);

      await tester.tap(find.text('RESUME'));
      await tester.pump();
      expect(resumed, isTrue);
      await tester.tap(find.text('MAIN MENU'));
      await tester.pump();
      expect(mainMenu, isTrue);
    });

    testWidgets(
        'mainMenuArmed swaps the same button to "Tap again to leave" in the '
        'error tone', (tester) async {
      await pumpMenu(
        tester,
        const NuLocalDuelScreen(menuOpen: true, mainMenuArmed: true),
      );
      expect(find.text('MAIN MENU'), findsNothing);
      expect(find.text('TAP AGAIN TO LEAVE'), findsOneWidget);
      expect(tester.widget<NuDialog>(find.byType(NuDialog)).secondaryDanger,
          isTrue);
    });

    testWidgets('faces player 2 when only player 2 is active', (tester) async {
      await pumpMenu(
        tester,
        const NuLocalDuelScreen(
          player1: NuLocalDuelPlayerData(active: false),
          player2: NuLocalDuelPlayerData(active: true),
          menuOpen: true,
        ),
      );
      expect(dialogTransform(tester).transform.isIdentity(), isFalse);
    });
  });
}
