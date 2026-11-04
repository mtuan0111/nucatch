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
    testWidgets('Ready – Play Again triggers its callback', (tester) async {
      var taps = 0;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuYouWinScreen(onReadyPlayAgain: () => taps++),
      );
      await tester.tap(find.text('Ready – Play Again'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('Return to Menu triggers its callback', (tester) async {
      var taps = 0;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuYouWinScreen(onReturnToMenu: () => taps++),
      );
      await tester.tap(find.text('Return to Menu'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('defaults to the canvas "You Win!" title', (tester) async {
      await _pumpAtSize(tester, const Size(390, 844), const NuYouWinScreen());
      expect(find.text('You Win!'), findsOneWidget);
    });

    testWidgets('a custom title overrides the default', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        const NuYouWinScreen(title: 'Game Over'),
      );
      expect(find.text('Game Over'), findsOneWidget);
      expect(find.text('You Win!'), findsNothing);
    });

    testWidgets('custom reasonText replaces the default chip', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        const NuYouWinScreen(reasonText: 'You ran out of lives'),
      );
      expect(find.text('You ran out of lives'), findsOneWidget);
    });
  });

  group('landscape', () {
    testWidgets('renders 2 columns (result left, rematch right)',
        (tester) async {
      await _pumpAtSize(tester, const Size(844, 390), const NuYouWinScreen());
      final resultX = tester.getCenter(find.text('You Win!')).dx;
      final rematchX = tester.getCenter(find.text('Ready – Play Again')).dx;
      expect(resultX, lessThan(rematchX - 50));
    });

    testWidgets('no overflow at 844x390 with VI locale', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(844, 390),
        const NuYouWinScreen(),
        locale: const Locale('vi'),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Bạn thắng!'), findsOneWidget);
    });

    testWidgets('no overflow at 1280x800 (tablet landscape)', (tester) async {
      await _pumpAtSize(tester, const Size(1280, 800), const NuYouWinScreen());
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('Vietnamese locale renders the VI strings (portrait)',
      (tester) async {
    await _pumpAtSize(
      tester,
      const Size(390, 844),
      const NuYouWinScreen(),
      locale: const Locale('vi'),
    );
    expect(find.text('Bạn thắng!'), findsOneWidget);
    expect(find.text('Sẵn sàng - Chơi lại'), findsOneWidget);
    expect(find.text('Về menu'), findsOneWidget);
  });
}
