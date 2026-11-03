import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('en')}) {
  final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
  return MaterialApp(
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

// Not pumpAndSettle: Instant Start pulses forever, so settling never
// completes. A couple of fixed pumps are enough to lay out + animate in,
// and (empirically) enough for AppLocalizations' delegate to resolve.
Future<void> _pumpAtSize(WidgetTester tester, Size size, Widget child) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_wrap(child));
  await tester.pump();
  await tester.pump();
}

class _Taps {
  int instantStart = 0;
  int start = 0;
  int topScore = 0;
  int settings = 0;
  int about = 0;
  int exit = 0;
  int restartTour = 0;
  int language = 0;
}

NuHomeScreen _homeWithTaps(_Taps taps) => NuHomeScreen(
      bestScore: '980',
      level: '3-1',
      version: '2.8.13',
      onInstantStart: () => taps.instantStart++,
      onStart: () => taps.start++,
      onTopScore: () => taps.topScore++,
      onSettings: () => taps.settings++,
      onAbout: () => taps.about++,
      onExit: () => taps.exit++,
      onRestartTour: () => taps.restartTour++,
      onLanguage: () => taps.language++,
    );

void main() {
  testWidgets('throws for a theme without a Home look yet', (tester) async {
    final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
    final data = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.transparent,
      extensions: [bundle.theme.copyWith(id: NuThemeId.clayToy), bundle.motion],
    );
    // NuBackground is the first thing that throws for an unimplemented
    // theme (NuHomeScreen's own tree reaches it before any Nu* catalog
    // widget that also throws), so this exercises the same "not
    // implemented yet" contract the rest of the catalog follows.
    //
    // `theme:` is passed to `MaterialApp` directly (not an ancestor `Theme`
    // wrapping it) — otherwise `AppLocalizations.of(context)` in
    // `NuHomeScreen.build()` never resolves and its own null-check throws
    // first, before this theme check gets a turn.
    await tester.pumpWidget(
      MaterialApp(
        theme: data,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const NuHomeScreen(),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  group('portrait (phone)', () {
    testWidgets('all 7 actions are present and tappable', (tester) async {
      final taps = _Taps();
      await _pumpAtSize(tester, const Size(390, 844), _homeWithTaps(taps));

      await tester.tap(find.text('INSTANT START'));
      await tester.tap(find.text('START'));
      await tester.tap(find.text('TOP SCORE'));
      await tester.tap(find.text('SETTINGS'));
      await tester.tap(find.text('ABOUT'));
      await tester.tap(find.text('EXIT'));
      await tester.tap(find.byIcon(Icons.explore)); // restart tour
      await tester.pump();

      expect(taps.instantStart, 1);
      expect(taps.start, 1);
      expect(taps.topScore, 1);
      expect(taps.settings, 1);
      expect(taps.about, 1);
      expect(taps.exit, 1);
      expect(taps.restartTour, 1);
      // Portrait has no language picker.
      expect(find.byIcon(Icons.language), findsNothing);
    });

    testWidgets('omits chips when there is no data', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        const NuHomeScreen(),
      );
      expect(find.byType(NuChip), findsNothing);
    });
  });

  group('landWide (Android 10" landscape)', () {
    testWidgets('all 7 actions are present and tappable', (tester) async {
      final taps = _Taps();
      await _pumpAtSize(tester, const Size(1280, 800), _homeWithTaps(taps));

      await tester.tap(find.text('INSTANT START'));
      await tester.tap(find.text('START'));
      await tester.tap(find.text('TOP SCORE'));
      await tester.tap(find.text('SETTINGS'));
      await tester.tap(find.text('ABOUT'));
      await tester.tap(find.text('EXIT'));
      await tester.tap(find.byIcon(Icons.language)); // language picker
      await tester.pump();

      expect(taps.instantStart, 1);
      expect(taps.start, 1);
      expect(taps.topScore, 1);
      expect(taps.settings, 1);
      expect(taps.about, 1);
      expect(taps.exit, 1);
      expect(taps.language, 1);
      // landWide's footer is version-only — no compass button.
      expect(find.byIcon(Icons.explore), findsNothing);
    });
  });

  group('landCompact (phone landscape)', () {
    testWidgets('all 6 menu actions are present and tappable', (tester) async {
      final taps = _Taps();
      await _pumpAtSize(tester, const Size(844, 390), _homeWithTaps(taps));

      await tester.tap(find.text('INSTANT START'));
      await tester.tap(find.text('START'));
      await tester.tap(find.text('TOP SCORE'));
      await tester.tap(find.text('SETTINGS'));
      await tester.tap(find.text('ABOUT'));
      await tester.tap(find.text('EXIT'));
      await tester.pump();

      expect(taps.instantStart, 1);
      expect(taps.start, 1);
      expect(taps.topScore, 1);
      expect(taps.settings, 1);
      expect(taps.about, 1);
      expect(taps.exit, 1);
      // landCompact has neither the compass nor the language button.
      expect(find.byIcon(Icons.explore), findsNothing);
      expect(find.byIcon(Icons.language), findsNothing);
    });
  });

  testWidgets('Vietnamese locale renders the VI strings', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _wrap(const NuHomeScreen(version: '2.8.13'), locale: const Locale('vi')),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Chào mừng!'), findsOneWidget);
    expect(find.text('BẮT ĐẦU NHANH'), findsOneWidget);
    expect(find.text('Phiên bản: 2.8.13'), findsOneWidget);
  });

  group('golden', () {
    testWidgets('phone portrait', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final widget = _wrap(const NuHomeScreen(
        bestScore: '980',
        level: '3-1',
        version: '2.8.13',
      ));
      await tester.pumpWidget(widget);
      // NuLogo's Image.asset needs its bytes decoded before the golden
      // snapshot, or it paints blank — `flutter test` doesn't do this on a
      // plain `pump()` the way a real device's frame scheduler does.
      await tester.runAsync(() async {
        await precacheImage(
          const AssetImage('assets/images/nucatch-logo.png'),
          tester.element(find.byType(NuHomeScreen)),
        );
      });
      await tester.pump();

      await expectLater(
        find.byType(NuHomeScreen),
        matchesGoldenFile('goldens/nu_home_screen_teal_phone.png'),
      );
    });
  });
}
