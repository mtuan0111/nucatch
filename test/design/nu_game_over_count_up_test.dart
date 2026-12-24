import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

Widget _wrap(Widget child, {required bool reduce}) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
          child: child,
        ),
      ),
    );

NuChipTone _bestTone(WidgetTester tester) =>
    tester.widget<NuChip>(find.byType(NuChip).first).tone;

Future<void> _size(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  final playedAt = DateTime(2026, 12, 24);

  testWidgets('counts up from 0 to the final score in place', (tester) async {
    await _size(tester);
    await tester.pumpWidget(_wrap(
      NuGameOverScreen(
        playedAt: playedAt,
        score: '300',
        scoreValue: 300,
        bestScore: '300',
        previousBest: 200,
        isNewBest: true,
        answer: '999',
      ),
      reduce: false,
    ));
    await tester.pump();
    expect(find.text('300'), findsNWidgets(1)); // only the Best chip value
    await tester.pump(const Duration(milliseconds: 350));
    final mid = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => int.tryParse(t.data ?? ''))
        .whereType<int>()
        .where((v) => v > 0 && v < 300);
    expect(mid, isNotEmpty);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('300'), findsNWidgets(2)); // score + Best chip
    expect(_bestTone(tester), NuChipTone.gold);
  });

  testWidgets('Best chip turns gold only after the count passes the old best',
      (tester) async {
    await _size(tester);
    await tester.pumpWidget(_wrap(
      NuGameOverScreen(
        playedAt: playedAt,
        score: '300',
        scoreValue: 300,
        bestScore: '300',
        previousBest: 290,
        isNewBest: true,
      ),
      reduce: false,
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(_bestTone(tester), isNot(NuChipTone.gold));
    await tester.pump(const Duration(seconds: 2));
    expect(_bestTone(tester), NuChipTone.gold);
  });

  testWidgets('reduced motion shows the final value at once', (tester) async {
    await _size(tester);
    await tester.pumpWidget(_wrap(
      NuGameOverScreen(
        playedAt: playedAt,
        score: '300',
        scoreValue: 300,
        bestScore: '300',
        previousBest: 200,
        isNewBest: true,
      ),
      reduce: true,
    ));
    await tester.pump();
    expect(find.text('300'), findsNWidgets(2));
    expect(_bestTone(tester), NuChipTone.gold);
  });

  testWidgets('without scoreValue the score is shown at once (tutorial)',
      (tester) async {
    await _size(tester);
    await tester.pumpWidget(_wrap(
      NuGameOverScreen(playedAt: playedAt, score: '300', bestScore: '100'),
      reduce: false,
    ));
    await tester.pump();
    expect(find.text('300'), findsOneWidget);
  });
}
