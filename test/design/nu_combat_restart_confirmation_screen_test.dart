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
  testWidgets('back button triggers onBack', (tester) async {
    var tapped = false;
    await _pumpAtSize(
      tester,
      const Size(390, 844),
      NuCombatRestartConfirmationScreen(onBack: () => tapped = true),
    );
    await tester.tap(find.byType(NuBackButton));
    await tester.pump();
    expect(tapped, true);
  });

  testWidgets('ready button reports onToggleReady', (tester) async {
    var tapped = false;
    await _pumpAtSize(
      tester,
      const Size(390, 844),
      NuCombatRestartConfirmationScreen(
        youReady: false,
        onToggleReady: () => tapped = true,
      ),
    );
    await tester.tap(find.byType(NuPrimaryButton));
    await tester.pump();
    expect(tapped, true);
  });

  testWidgets('shows Not Ready once youReady is true', (tester) async {
    await _pumpAtSize(
      tester,
      const Size(390, 844),
      const NuCombatRestartConfirmationScreen(youReady: true),
    );
    expect(find.byType(NuSecondaryButton), findsOneWidget);
    expect(find.byType(NuPrimaryButton), findsNothing);
  });

  testWidgets('no overflow at 1280x800 (tablet landscape)', (tester) async {
    await _pumpAtSize(
      tester,
      const Size(1280, 800),
      const NuCombatRestartConfirmationScreen(
          youReady: false, opponentReady: true),
    );
    expect(tester.takeException(), isNull);
  });
}
