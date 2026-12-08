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
    testWidgets('renders the header title, record and QR code', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        const NuTopScoreDetailScreen(
          headerTitle: 'Weekly - Rank 6',
          rank: 6,
          entry: NuTopScoreEntry(
              name: 'CarryOne', mode: 'Medium Mode', score: '689'),
          secureLink: 'https://example.com/share/1',
        ),
      );
      expect(find.text('Weekly - Rank 6'), findsOneWidget);
      expect(find.text('CarryOne'), findsOneWidget);
      expect(find.text('689'), findsOneWidget);
      expect(find.text('Scan the QR code to view details'), findsOneWidget);
    });

    testWidgets('back button triggers onBack', (tester) async {
      var tapped = false;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuTopScoreDetailScreen(onBack: () => tapped = true),
      );
      await tester.tap(find.byType(NuBackButton));
      await tester.pump();
      expect(tapped, true);
    });

    testWidgets('share button hidden when canShare is false', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        const NuTopScoreDetailScreen(canShare: false),
      );
      expect(find.byType(NuSecondaryButton), findsNothing);
    });

    testWidgets('share button reports onShare when canShare is true',
        (tester) async {
      var tapped = false;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuTopScoreDetailScreen(canShare: true, onShare: () => tapped = true),
      );
      expect(find.byType(NuSecondaryButton), findsOneWidget);
      await tester.tap(find.byType(NuSecondaryButton));
      await tester.pump();
      expect(tapped, true);
    });
  });

  group('landscape', () {
    testWidgets('no overflow at 844x390 with VI locale', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(844, 390),
        const NuTopScoreDetailScreen(canShare: true),
        locale: const Locale('vi'),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow at 1280x800 (tablet landscape)', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(1280, 800),
        const NuTopScoreDetailScreen(canShare: true),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
