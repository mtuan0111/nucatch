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
  testWidgets('throws for a theme without a Game Over look yet',
      (tester) async {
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
        home: NuGameOverScreen(playedAt: _playedAt),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isA<UnimplementedError>());
  });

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
