import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('en')}) {
  final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: bundle.toThemeData(),
    builder: (context, c) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: c!,
    ),
    home: child,
  );
}

Future<void> _pumpAtSize(WidgetTester tester, Size size, Widget child,
    {Locale locale = const Locale('en')}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_wrap(child, locale: locale));
  await tester.pump();
  await tester.pump();
}

void main() {
  group('portrait (phone)', () {
    testWidgets('digit taps report the typed character', (tester) async {
      final taps = <String>[];
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuCombatDuelScreen(onDigit: taps.add),
      );
      await tester.tap(find.text('5'));
      await tester.pump();
      expect(taps, ['5']);
    });

    testWidgets('keypad pause key opens the menu dialog', (tester) async {
      var opened = false;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuCombatDuelScreen(onMenuOpen: () => opened = true),
      );
      await tester.tap(find.byIcon(Icons.pause));
      await tester.pump();
      expect(opened, true);
    });

    testWidgets('menu dialog shows Resume / Sound / Vibrate / Main menu',
        (tester) async {
      var resumed = false;
      var mainMenu = false;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuCombatDuelScreen(
          menuOpen: true,
          onResume: () => resumed = true,
          onMainMenu: () => mainMenu = true,
        ),
      );
      expect(find.text('Menu'), findsOneWidget);
      expect(find.text('Sound on'), findsOneWidget);
      expect(find.text('Vibrate'), findsOneWidget);
      // NuPrimaryButton caps its label by default.
      await tester.tap(find.text('RESUME'));
      await tester.pump();
      expect(resumed, true);
      await tester.tap(find.text('MAIN MENU'));
      await tester.pump();
      expect(mainMenu, true);
    });

    testWidgets(
        'mainMenuArmed swaps the same button to "Tap again to forfeit" '
        'in the error tone', (tester) async {
      var taps = 0;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuCombatDuelScreen(
          menuOpen: true,
          mainMenuArmed: true,
          onMainMenu: () => taps++,
        ),
      );
      expect(find.text('MAIN MENU'), findsNothing);
      expect(find.text('TAP AGAIN TO FORFEIT'), findsOneWidget);
      final dialog = tester.widget<NuDialog>(find.byType(NuDialog));
      expect(dialog.secondaryDanger, isTrue);
      await tester.tap(find.text('TAP AGAIN TO FORFEIT'));
      await tester.pump();
      expect(taps, 1);
    });
  });

  group('Pick Right mode', () {
    testWidgets('tapping an equation reports its index', (tester) async {
      int? tapped;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuCombatDuelScreen(
          isPickRightMode: true,
          questionExpression: '12 + 7 = ?',
          equations: const ['19', '17', '21'],
          onSelectEquation: (i) => tapped = i,
        ),
      );
      expect(find.text('12 + 7 = ?'), findsOneWidget);
      await tester.tap(find.text('17'));
      await tester.pump();
      expect(tapped, 1);
    });

    testWidgets('pause key opens the menu dialog (no keypad to host it)',
        (tester) async {
      var opened = false;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuCombatDuelScreen(
          isPickRightMode: true,
          equations: const ['19', '17', '21'],
          onMenuOpen: () => opened = true,
        ),
      );
      await tester.tap(find.byIcon(Icons.pause));
      await tester.pump();
      expect(opened, true);
    });

    testWidgets('no overflow in landscape', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(844, 390),
        const NuCombatDuelScreen(
          isPickRightMode: true,
          questionExpression: '12 + 7 = ?',
          equations: ['19', '17', '21'],
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('landscape', () {
    testWidgets('renders a split keypad with the ring between', (tester) async {
      await _pumpAtSize(
          tester, const Size(844, 390), const NuCombatDuelScreen());
      final leftKey = tester.getCenter(find.text('1'));
      final rightKey = tester.getCenter(find.text('9'));
      expect(leftKey.dx, lessThan(rightKey.dx));
    });

    testWidgets('no overflow at 844x390 with VI locale', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(844, 390),
        const NuCombatDuelScreen(),
        locale: const Locale('vi'),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow at phone-land panel height (smallest panel)',
        (tester) async {
      // phoneLand's duelPanelHeight (104) is the tightest fit for
      // NuPlayerPanel's content — regression check for the FittedBox fix.
      await _pumpAtSize(
          tester, const Size(844, 390), const NuCombatDuelScreen());
      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow at 1280x800 (tablet landscape)', (tester) async {
      await _pumpAtSize(
          tester, const Size(1280, 800), const NuCombatDuelScreen());
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('no overflow on a short portrait phone (iPhone SE)',
      (tester) async {
    // 375×667 is shorter than the 390×844 every other portrait test uses —
    // regression check for the ring swap: the ring reserves a guaranteed
    // (non-flex) chunk of height above the keypad, unlike the old 74px-tall
    // answer box, so this is the size most likely to starve the keypad.
    await _pumpAtSize(tester, const Size(375, 667), const NuCombatDuelScreen());
    expect(tester.takeException(), isNull);
  });

  testWidgets('Vietnamese locale renders the VI strings (portrait)',
      (tester) async {
    await _pumpAtSize(
      tester,
      const Size(390, 844),
      const NuCombatDuelScreen(),
      locale: const Locale('vi'),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Bạn'), findsOneWidget);
    expect(find.text('Đối thủ'), findsNothing);
  });

  group('single active panel', () {
    testWidgets('shows only the "you" panel on your turn, no VS mark',
        (tester) async {
      await _pumpAtSize(
          tester, const Size(390, 844), const NuCombatDuelScreen());
      expect(find.text('You'), findsOneWidget);
      expect(find.text('Opponent'), findsNothing);
      expect(find.byType(NuVsMark), findsNothing);
    });

    testWidgets('shows only the opponent panel when it is their turn',
        (tester) async {
      await _pumpAtSize(tester, const Size(390, 844),
          const NuCombatDuelScreen(yourTurn: false));
      expect(find.text('Opponent'), findsOneWidget);
      expect(find.text('You'), findsNothing);
    });

    testWidgets('swaps instantly when yourTurn flips', (tester) async {
      await _pumpAtSize(
          tester, const Size(390, 844), const NuCombatDuelScreen());
      expect(find.text('You'), findsOneWidget);

      await tester.pumpWidget(_wrap(const NuCombatDuelScreen(
        yourTurn: false,
      )));
      await tester.pump();
      expect(find.text('Opponent'), findsOneWidget);
      expect(find.text('You'), findsNothing);
    });

    testWidgets('no overflow at phone-land with the taller solo panel',
        (tester) async {
      // The single-panel height floor (max(duelPanelHeight, 156)) takes the
      // biggest bite out of `_phoneLand`'s keypad headroom (104 -> 156) —
      // regression check that the landscape keypad's own FittedBox still
      // absorbs it without overflowing.
      await _pumpAtSize(
          tester, const Size(844, 390), const NuCombatDuelScreen());
      expect(tester.takeException(), isNull);
      await _pumpAtSize(tester, const Size(844, 390),
          const NuCombatDuelScreen(yourTurn: false));
      expect(tester.takeException(), isNull);
    });
  });
}
