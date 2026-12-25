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
}

void main() {
  group('portrait (phone)', () {
    testWidgets('tapping a tab reports the new period index', (tester) async {
      int? reported;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuTopScoreScreen(onPeriodChanged: (i) => reported = i),
      );
      await tester.tap(find.text('All time'));
      await tester.pump();
      expect(reported, 2);
    });

    testWidgets('toggling the switch reports the new value', (tester) async {
      bool? reported;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuTopScoreScreen(onShowOnlyMineChanged: (v) => reported = v),
      );
      await tester.tap(find.byType(NuToggle));
      await tester.pump();
      expect(reported, true);
    });

    testWidgets('row tap reports its index', (tester) async {
      int? reported;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuTopScoreScreen(onRowTap: (i) => reported = i),
      );
      await tester.tap(find.text('NumNinja'));
      await tester.pump();
      expect(reported, 0);
    });

    testWidgets('empty state shows the warm message, text only by default',
        (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        const NuTopScoreScreen(entries: []),
      );
      expect(
        find.text('No scores yet — your first round will show up here.'),
        findsOneWidget,
      );
      expect(find.byType(NuPrimaryButton), findsNothing);
    });

    testWidgets('empty state with onPlayRound shows one "Play a round" button',
        (tester) async {
      var taps = 0;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuTopScoreScreen(entries: const [], onPlayRound: () => taps++),
      );
      expect(
        find.text('No scores yet — your first round will show up here.'),
        findsOneWidget,
      );
      expect(find.byType(NuPrimaryButton), findsOneWidget);
      expect(find.text('PLAY A ROUND'), findsOneWidget);

      // R15: message and button share the panel's width.
      final panel = tester.getSize(find.byType(NuGlassPanel));
      final button = tester.getSize(find.byType(NuPrimaryButton));
      expect(button.width, lessThan(panel.width));
      expect(panel.width, lessThanOrEqualTo(420));

      await tester.tap(find.byType(NuPrimaryButton));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('error and loading states never show the button',
        (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuTopScoreScreen(
          entries: const [],
          errorMessage: 'Something went wrong',
          onPlayRound: () {},
        ),
      );
      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.byType(NuPrimaryButton), findsNothing);

      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuTopScoreScreen(
          entries: const [],
          isLoading: true,
          onPlayRound: () {},
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(NuPrimaryButton), findsNothing);
    });

    testWidgets('entries present: no button even with onPlayRound',
        (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuTopScoreScreen(onPlayRound: () {}),
      );
      expect(find.text('NumNinja'), findsOneWidget);
      expect(find.byType(NuPrimaryButton), findsNothing);
    });

    testWidgets('error state shows the error message instead of entries',
        (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        const NuTopScoreScreen(errorMessage: 'Something went wrong'),
      );
      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('NumNinja'), findsNothing);
    });

    testWidgets('loading state shows a progress indicator', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        const NuTopScoreScreen(isLoading: true),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  group('landscape', () {
    testWidgets('no overflow at 844x390 with VI locale', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(844, 390),
        const NuTopScoreScreen(),
        locale: const Locale('vi'),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Điểm cao nhất'), findsOneWidget);
    });

    testWidgets('no overflow at 1280x800 (tablet landscape)', (tester) async {
      await _pumpAtSize(
          tester, const Size(1280, 800), const NuTopScoreScreen());
      expect(tester.takeException(), isNull);
    });

    for (final locale in const ['de', 'vi', 'hi', 'ja']) {
      for (final size in const [Size(844, 390), Size(1280, 800)]) {
        testWidgets('empty state + button: no overflow at $size ($locale)',
            (tester) async {
          await _pumpAtSize(
            tester,
            size,
            NuTopScoreScreen(entries: const [], onPlayRound: () {}),
            locale: Locale(locale),
          );
          expect(tester.takeException(), isNull);
          expect(find.byType(NuPrimaryButton), findsOneWidget);
          // R15: capped to one sensible width, not stretched across the
          // wide landscape list area.
          expect(tester.getSize(find.byType(NuGlassPanel)).width,
              lessThanOrEqualTo(420));
        });
      }
    }
  });

  testWidgets('Vietnamese locale renders the VI strings (portrait)',
      (tester) async {
    await _pumpAtSize(
      tester,
      const Size(390, 844),
      const NuTopScoreScreen(),
      locale: const Locale('vi'),
    );
    expect(find.text('Điểm cao nhất'), findsOneWidget);
    expect(find.text('Trong ngày'), findsOneWidget);
    expect(find.text('Chỉ hiển thị bản ghi của tôi'), findsOneWidget);
  });

  testWidgets('empty state + button: no overflow in portrait (de/vi/hi)',
      (tester) async {
    for (final locale in const ['de', 'vi', 'hi']) {
      await _pumpAtSize(
        tester,
        const Size(360, 640),
        NuTopScoreScreen(entries: const [], onPlayRound: () {}),
        locale: Locale(locale),
      );
      expect(tester.takeException(), isNull, reason: locale);
    }
  });

  testWidgets('German empty state renders the DE strings', (tester) async {
    await _pumpAtSize(
      tester,
      const Size(390, 844),
      NuTopScoreScreen(entries: const [], onPlayRound: () {}),
      locale: const Locale('de'),
    );
    expect(
      find.text('Noch keine Punktzahlen – deine erste Runde erscheint hier.'),
      findsOneWidget,
    );
    expect(find.text('EINE RUNDE SPIELEN'), findsOneWidget);
  });
}
