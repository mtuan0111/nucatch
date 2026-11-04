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

    testWidgets('empty state shows the empty-state message', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        const NuTopScoreScreen(entries: []),
      );
      expect(find.text('No scores yet'), findsOneWidget);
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
}
