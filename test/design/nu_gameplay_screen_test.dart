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
    // `MediaQuery(data: const MediaQueryData(disableAnimations: true), ...)`
    // would *replace* the ambient (correctly window-sized) MediaQueryData
    // with a fresh default one — whose `size` is `Size.zero` — silently
    // collapsing every layout branch to `NuLayout.portrait` regardless of
    // `tester.view.physicalSize`. `copyWith` on the real ambient data keeps
    // `size` (and everything else) intact and only flips the one field.
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child,
      ),
    ),
  );
}

Future<void> _pumpAtSize(WidgetTester tester, Size size, Widget child,
    {FakeViewPadding padding = FakeViewPadding.zero}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.view.padding = padding;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPadding);
  await tester.pumpWidget(_wrap(child));
  await tester.pump();
  await tester.pump();
}

class _Taps {
  int? digit;
  int shuffle = 0;
  int pause = 0;
  int resume = 0;
  int restart = 0;
  int mainMenu = 0;
}

NuGameplayScreen _screenWithTaps(_Taps taps) => NuGameplayScreen(
      level: '3-1',
      score: '60',
      hudProgress: 0.6,
      stars: 2,
      ringValue: '34',
      ringProgress: 0.75,
      onDigit: (d) => taps.digit = d,
      onShuffle: () => taps.shuffle++,
      onPause: () => taps.pause++,
      onResume: () => taps.resume++,
      onRestart: () => taps.restart++,
      onMainMenu: () => taps.mainMenu++,
    );

class _PickRightTaps {
  int? selected;
  int shuffle = 0;
  int pause = 0;
  int resume = 0;
  int restart = 0;
  int mainMenu = 0;
}

NuGameplayScreen _pickRightScreenWithTaps(_PickRightTaps taps) =>
    NuGameplayScreen(
      level: '3-1',
      score: '60',
      hudProgress: 0.6,
      ringProgress: 0.75,
      isPickRightMode: true,
      questionExpression: '12 + 7 = ?',
      equations: const ['19', '17', '21'],
      onSelectEquation: (i) => taps.selected = i,
      onShuffle: () => taps.shuffle++,
      onPause: () => taps.pause++,
      onResume: () => taps.resume++,
      onRestart: () => taps.restart++,
      onMainMenu: () => taps.mainMenu++,
    );

void main() {
  testWidgets('throws for a theme without a Gameplay look yet', (tester) async {
    final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
    final data = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.transparent,
      extensions: [bundle.theme.copyWith(id: NuThemeId.clayToy), bundle.motion],
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: data,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const NuGameplayScreen(
          level: '3-1',
          score: '60',
          ringValue: '34',
          ringProgress: 0.75,
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  group('portrait (phone)', () {
    testWidgets('digit taps reach onDigit', (tester) async {
      final taps = _Taps();
      await _pumpAtSize(tester, const Size(390, 844), _screenWithTaps(taps));

      await tester.tap(find.text('7'));
      await tester.pump();
      expect(taps.digit, 7);

      await tester.tap(find.byIcon(Icons.shuffle));
      await tester.pump();
      expect(taps.shuffle, 1);
    });

    testWidgets('exactly one keypad in portrait', (tester) async {
      await _pumpAtSize(tester, const Size(390, 844), _screenWithTaps(_Taps()));
      expect(find.byType(NuKeypad), findsOneWidget);
    });

    testWidgets('pause opens the dialog and Resume closes it', (tester) async {
      final taps = _Taps();
      await _pumpAtSize(tester, const Size(390, 844), _screenWithTaps(taps));

      expect(find.text('Paused'), findsNothing);
      await tester.tap(find.byIcon(Icons.pause));
      await tester.pump();
      expect(taps.pause, 1);
      expect(find.text('Paused'), findsOneWidget);
      expect(find.text('RESUME'), findsOneWidget);
      expect(find.text('MAIN MENU'), findsOneWidget);
      expect(find.text('RESTART'), findsOneWidget);

      await tester.tap(find.text('RESUME'));
      await tester.pump();
      expect(taps.resume, 1);
      expect(find.text('Paused'), findsNothing);
    });

    testWidgets('Restart and Main menu close the dialog too', (tester) async {
      final taps = _Taps();
      await _pumpAtSize(tester, const Size(390, 844), _screenWithTaps(taps));

      await tester.tap(find.byIcon(Icons.pause));
      await tester.pump();
      await tester.tap(find.text('RESTART'));
      await tester.pump();
      expect(taps.restart, 1);
      expect(find.text('Paused'), findsNothing);

      await tester.tap(find.byIcon(Icons.pause));
      await tester.pump();
      await tester.tap(find.text('MAIN MENU'));
      await tester.pump();
      expect(taps.mainMenu, 1);
      expect(find.text('Paused'), findsNothing);
    });

    testWidgets('sound/vibrate toggles in the dialog report their value',
        (tester) async {
      bool? sound, vibrate;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuGameplayScreen(
          level: '3-1',
          score: '60',
          ringValue: '34',
          ringProgress: 0.75,
          soundOn: true,
          vibrateOn: false,
          onToggleSound: (v) => sound = v,
          onToggleVibrate: (v) => vibrate = v,
        ),
      );

      await tester.tap(find.byIcon(Icons.pause));
      await tester.pump();
      // Tap the toggle's own label text — `NuToggle`'s tap target is the
      // whole labeled row, but its render box spans from that label to the
      // switch on a `spaceBetween` row, so `find.byType(NuToggle)`'s own
      // geometric center can land in the gap between them. The label text
      // is always within the same `GestureDetector`, so it's a reliable
      // target regardless of row width.
      await tester.tap(find.text('Sound'));
      await tester.pump();
      expect(sound, false);

      await tester.tap(find.text('Vibrate'));
      await tester.pump();
      expect(vibrate, true);
    });
  });

  group('landscape', () {
    testWidgets('shows split keypads (phone landscape)', (tester) async {
      await _pumpAtSize(tester, const Size(844, 390), _screenWithTaps(_Taps()));
      expect(find.byType(NuKeypad), findsNWidgets(2));
    });

    testWidgets('shows split keypads (tablet landscape)', (tester) async {
      await _pumpAtSize(
          tester, const Size(1280, 800), _screenWithTaps(_Taps()));
      expect(find.byType(NuKeypad), findsNWidgets(2));
    });

    testWidgets('no overflow at 844x390', (tester) async {
      await _pumpAtSize(tester, const Size(844, 390), _screenWithTaps(_Taps()));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'no overflow with a side safe-area inset (notched phone rotated)',
        (tester) async {
      // A bare physicalSize never simulates a real device's safe area —
      // on a Dynamic-Island phone rotated to landscape, the island becomes
      // a left/right inset instead of top/bottom, eating into the split
      // keypad clusters' own cross-axis (height) budget inside their Row.
      // Regression check for the `FittedBox(scaleDown)` wrap each cluster
      // needs for exactly this case.
      await _pumpAtSize(
        tester,
        const Size(852, 393),
        _screenWithTaps(_Taps()),
        padding: const FakeViewPadding(left: 59, right: 59, bottom: 21),
      );
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('Vietnamese locale renders the VI strings', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
        _wrap(_screenWithTaps(_Taps()), locale: const Locale('vi')));
    await tester.pump();
    await tester.pump();
    // The "Catch it!" cue was removed from the screen; the HUD's level
    // label is the VI string that's always rendered.
    expect(find.textContaining('Cấp độ'), findsOneWidget);
  });

  group('pick right', () {
    testWidgets('shows equation choices instead of a keypad', (tester) async {
      await _pumpAtSize(tester, const Size(390, 844),
          _pickRightScreenWithTaps(_PickRightTaps()));
      expect(find.byType(NuKeypad), findsNothing);
      expect(find.byType(NuEquationChoices), findsOneWidget);
      expect(find.text('19'), findsOneWidget);
      expect(find.text('17'), findsOneWidget);
      expect(find.text('21'), findsOneWidget);
    });

    testWidgets('tapping an option reaches onSelectEquation', (tester) async {
      final taps = _PickRightTaps();
      await _pumpAtSize(
          tester, const Size(390, 844), _pickRightScreenWithTaps(taps));
      await tester.tap(find.text('17'));
      await tester.pump();
      expect(taps.selected, 1);
    });

    testWidgets('shuffle key reaches onShuffle', (tester) async {
      final taps = _PickRightTaps();
      await _pumpAtSize(
          tester, const Size(390, 844), _pickRightScreenWithTaps(taps));
      await tester.tap(find.byIcon(Icons.shuffle));
      await tester.pump();
      expect(taps.shuffle, 1);
    });

    testWidgets('pause opens the same dialog as Regular mode', (tester) async {
      final taps = _PickRightTaps();
      await _pumpAtSize(
          tester, const Size(390, 844), _pickRightScreenWithTaps(taps));

      expect(find.text('Paused'), findsNothing);
      await tester.tap(find.byIcon(Icons.pause));
      await tester.pump();
      expect(taps.pause, 1);
      expect(find.text('Paused'), findsOneWidget);
      expect(find.text('RESUME'), findsOneWidget);
      expect(find.text('MAIN MENU'), findsOneWidget);
      expect(find.text('RESTART'), findsOneWidget);

      await tester.tap(find.text('RESUME'));
      await tester.pump();
      expect(taps.resume, 1);
      expect(find.text('Paused'), findsNothing);
    });

    testWidgets('Restart and Main menu from the dialog reach their callbacks',
        (tester) async {
      final taps = _PickRightTaps();
      await _pumpAtSize(
          tester, const Size(390, 844), _pickRightScreenWithTaps(taps));

      await tester.tap(find.byIcon(Icons.pause));
      await tester.pump();
      await tester.tap(find.text('RESTART'));
      await tester.pump();
      expect(taps.restart, 1);
      expect(find.text('Paused'), findsNothing);

      await tester.tap(find.byIcon(Icons.pause));
      await tester.pump();
      await tester.tap(find.text('MAIN MENU'));
      await tester.pump();
      expect(taps.mainMenu, 1);
      expect(find.text('Paused'), findsNothing);
    });

    testWidgets('long question expression does not overflow', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        const NuGameplayScreen(
          level: '3-1',
          score: '60',
          ringProgress: 0.75,
          isPickRightMode: true,
          questionExpression: '123 + 456 = ?',
          equations: ['579', '581', '577'],
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('one layout regardless of orientation (landscape)',
        (tester) async {
      await _pumpAtSize(tester, const Size(844, 390),
          _pickRightScreenWithTaps(_PickRightTaps()));
      expect(find.byType(NuEquationChoices), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('goldens — paused dialog', () {
    for (final size in [
      (name: 'phone', size: Size(390, 844)),
      (name: 'tablet', size: Size(1280, 800)),
    ]) {
      testWidgets(size.name, (tester) async {
        await _pumpAtSize(tester, size.size, _screenWithTaps(_Taps()));
        await tester.tap(find.byIcon(Icons.pause));
        await tester.pump();

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
              'goldens/nu_gameplay_screen_paused_${size.name}.png'),
        );
      });
    }
  });
}
