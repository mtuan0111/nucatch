import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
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
    // See `test/design/nu_home_screen_test.dart` for why `copyWith` (not a
    // fresh `MediaQueryData(disableAnimations: true)`) is required here.
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child,
      ),
    ),
  );
}

Future<void> _pumpAtSize(WidgetTester tester, Size size, Widget child) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_wrap(child));
  await tester.pump();
  await tester.pump();
}

final _playedAt = DateTime(2026, 10, 31, 8, 12);

void main() {
  group('portrait (phone)', () {
    testWidgets('Play Again triggers its callback', (tester) async {
      var taps = 0;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuGameOverScreen(playedAt: _playedAt, onPlayAgain: () => taps++),
      );
      await tester.tap(find.text('Play Again'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('Difficulty Setting triggers its callback', (tester) async {
      var taps = 0;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuGameOverScreen(
            playedAt: _playedAt, onDifficultySetting: () => taps++),
      );
      await tester.tap(find.text('Difficulty Setting'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('Main Menu triggers its callback', (tester) async {
      var taps = 0;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuGameOverScreen(playedAt: _playedAt, onMainMenu: () => taps++),
      );
      await tester.tap(find.text('Main menu'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('new-best state switches the Best chip to gold',
        (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuGameOverScreen(playedAt: _playedAt, isNewBest: false),
      );
      expect(
          tester.widget<NuChip>(find.byType(NuChip)).tone, NuChipTone.tertiary);

      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuGameOverScreen(playedAt: _playedAt, isNewBest: true),
      );
      expect(tester.widget<NuChip>(find.byType(NuChip)).tone, NuChipTone.gold);
    });

    testWidgets('omits the Best chip when bestScore is null', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuGameOverScreen(playedAt: _playedAt, bestScore: null),
      );
      expect(find.byType(NuChip), findsNothing);
    });
  });

  group('landscape', () {
    testWidgets('renders 2 columns (result left, actions right)',
        (tester) async {
      await _pumpAtSize(
        tester,
        const Size(844, 390),
        NuGameOverScreen(playedAt: _playedAt),
      );
      final resultX = tester.getCenter(find.byType(NuGlassPanel).first).dx;
      final playAgainX = tester.getCenter(find.text('Play Again')).dx;
      expect(resultX, lessThan(playAgainX - 50));
    });

    testWidgets('no overflow at 844x390 with VI locale', (tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(_wrap(
        NuGameOverScreen(playedAt: _playedAt),
        locale: const Locale('vi'),
      ));
      await tester.pump();
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Kết thúc trò chơi'), findsOneWidget);
    });
  });

  group('Level Reached (idea 2026-12-26-10)', () {
    testWidgets('level: 7 turns the Score overline into "Score · Level 7"',
        (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuGameOverScreen(playedAt: _playedAt, level: 7),
      );
      // NuText's overline variant renders uppercase.
      expect(find.text('SCORE · LEVEL 7'), findsOneWidget);
      expect(find.text('SCORE'), findsNothing);
      // Same NuText, same overline style — nothing new in the panel.
      final overline = tester.widget<NuText>(find.ancestor(
          of: find.text('SCORE · LEVEL 7'), matching: find.byType(NuText)));
      expect(overline.variant, NuTextVariant.overline);
      // The big score and the Best chip are untouched.
      expect(find.text('145'), findsOneWidget);
      expect(find.byType(NuChip), findsOneWidget);
    });

    testWidgets('null level keeps the plain "Score" overline', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuGameOverScreen(playedAt: _playedAt),
      );
      expect(find.text('SCORE'), findsOneWidget);
      expect(find.textContaining('LEVEL'), findsNothing);
    });

    testWidgets('the score semantics label names the level', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuGameOverScreen(playedAt: _playedAt, level: 7),
      );
      expect(find.bySemanticsLabel(RegExp(r'Score 145, Level 7, Best 185')),
          findsOneWidget);
      handle.dispose();
    });

    testWidgets('landscape shows the level in the same overline',
        (tester) async {
      await _pumpAtSize(
        tester,
        const Size(844, 390),
        NuGameOverScreen(playedAt: _playedAt, level: 7),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('SCORE · LEVEL 7'), findsOneWidget);
    });

    // Long locales at a two-digit level on the narrowest phone panel
    // (`gameOverPanelWidth` 300) and in phone landscape: one line, no
    // overflow, and the whole text fits (no ellipsis needed). th/ja/zh are
    // left out: the test fonts have no Thai/CJK glyphs, so their width
    // here would not be the device's (ja/zh are short; th relies on the
    // overline's one-line ellipsis guard).
    for (final locale in ['en', 'de', 'es', 'fr', 'vi', 'hi', 'id']) {
      for (final size in const [Size(360, 640), Size(844, 390)]) {
        testWidgets(
            '$locale @ ${size.width.toInt()}x${size.height.toInt()}: '
            'Level 12 overline fits on one line', (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          await tester.pumpWidget(_wrap(
            NuGameOverScreen(playedAt: _playedAt, level: 12),
            locale: Locale(locale),
          ));
          await tester.pump();
          await tester.pump();
          expect(tester.takeException(), isNull);
          final t = await AppLocalizations.delegate.load(Locale(locale));
          final text = t.gameOverScoreWithLevel(12).toUpperCase();
          final paragraph =
              tester.renderObject<RenderParagraph>(find.text(text));
          expect(paragraph.didExceedMaxLines, isFalse,
              reason: '"$text" is ellipsized');
        });
      }
    }
  });

  testWidgets('Vietnamese locale renders the VI strings (portrait)',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_wrap(NuGameOverScreen(playedAt: _playedAt),
        locale: const Locale('vi')));
    await tester.pump();
    await tester.pump();
    expect(find.text('Kết thúc trò chơi'), findsOneWidget);
    expect(find.text('Đáp án đúng là'), findsOneWidget);
    expect(find.text('Chơi lại'), findsOneWidget);
    expect(find.text('Cài đặt độ khó'), findsOneWidget);
  });
}
