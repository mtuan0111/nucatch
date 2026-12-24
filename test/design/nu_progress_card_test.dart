import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

Widget _wrap(Widget child) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  testWidgets('shows the line and sentence, and chips report taps',
      (tester) async {
    int? tapped;
    await tester.pumpWidget(_wrap(NuProgressCard(
      title: 'Your progress',
      labels: const ['Easy', 'Medium'],
      selected: 0,
      onSelected: (i) => tapped = i,
      scores: const [1, 2, 3, 4, 5],
      average: const [null, null, null, null, 3],
      summary: 'Average of your last 5: 3',
    )));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(NuTrendLine), findsOneWidget);
    expect(find.text('Average of your last 5: 3'), findsOneWidget);
    await tester.tap(find.text('Medium'));
    expect(tapped, 1);
  });

  testWidgets('empty text replaces the line', (tester) async {
    await tester.pumpWidget(_wrap(const NuProgressCard(
      title: 'Your progress',
      labels: ['Easy'],
      selected: 0,
      emptyText: 'Play 5 games',
    )));
    expect(find.byType(NuTrendLine), findsNothing);
    expect(find.text('Play 5 games'), findsOneWidget);
  });
}
