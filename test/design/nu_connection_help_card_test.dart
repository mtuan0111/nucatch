import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

Widget _wrap(Widget child) {
  final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: bundle.toThemeData(),
    builder: (context, c) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: c!,
    ),
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('shows one sentence, one primary action and one quiet link',
      (tester) async {
    var primary = 0;
    var alternative = 0;
    await tester.pumpWidget(_wrap(NuConnectionHelpCard(
      message: 'We could not connect.',
      primaryLabel: 'Try again',
      onPrimary: () => primary++,
      alternativeLabel: 'Play Pass & Play instead',
      onAlternative: () => alternative++,
    )));
    await tester.pump();

    expect(find.byType(NuPanel), findsOneWidget);
    expect(find.text('We could not connect.'), findsOneWidget);
    expect(find.byType(NuPrimaryButton), findsOneWidget);
    expect(find.byType(NuLinkButton), findsOneWidget);
    // No secondary button, toast or dialog — just the one card.
    expect(find.byType(NuSecondaryButton), findsNothing);
    expect(find.byType(Dialog), findsNothing);

    await tester.tap(find.byType(NuPrimaryButton));
    await tester.pump();
    expect(primary, 1);
    expect(alternative, 0);

    await tester.tap(find.byType(NuLinkButton));
    await tester.pump();
    expect(alternative, 1);
    expect(primary, 1);
  });

  testWidgets('button and link share the card width (R15) and are capped',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrap(NuConnectionHelpCard(
      message: 'NuCatch needs Bluetooth permission to find nearby players.',
      primaryLabel: 'Open Settings',
      onPrimary: () {},
      alternativeLabel: 'Play Pass & Play instead',
      onAlternative: () {},
    )));
    await tester.pump();

    final panelWidth = tester.getSize(find.byType(NuPanel)).width;
    final buttonWidth = tester.getSize(find.byType(NuPrimaryButton)).width;
    expect(panelWidth, lessThanOrEqualTo(420));
    // Button fills the panel's content width (panel padding 16 each side).
    expect(buttonWidth, closeTo(panelWidth - 32, 2));
    // The stacked link shares the button's width (R15).
    expect(tester.getSize(find.byType(NuLinkButton)).width,
        closeTo(buttonWidth, 0.5));
  });
}
