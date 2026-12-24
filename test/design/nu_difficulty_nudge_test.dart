import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

Widget _wrap(Widget child) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child,
        ),
      ),
    );

void main() {
  sprintCardTests();
  Future<void> pump(WidgetTester tester, Size size, Widget w) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_wrap(w));
    await tester.pump();
  }

  testWidgets('portrait: the chip sits on the suggested card only',
      (tester) async {
    await pump(
      tester,
      const Size(390, 844),
      const NuDifficultyScreen(
        nudgeVariant: NuChoiceCardVariant.hard,
        nudgeLabel: 'Ready for this',
        lastPlayed: NuChoiceCardVariant.medium,
      ),
    );
    expect(find.text('READY FOR THIS'), findsOneWidget);
    // Last played stays on its own card.
    expect(find.text('LAST PLAYED'), findsOneWidget);
  });

  testWidgets('no nudge: no chip', (tester) async {
    await pump(tester, const Size(390, 844), const NuDifficultyScreen());
    expect(find.text('READY FOR THIS'), findsNothing);
  });

  testWidgets('landscape shows the nudge as one chip', (tester) async {
    await pump(
      tester,
      const Size(844, 390),
      const NuDifficultyScreen(
        nudgeVariant: NuChoiceCardVariant.easy,
        nudgeLabel: 'Warm up here',
      ),
    );
    final chips = tester.widgetList<NuChip>(find.byType(NuChip)).toList();
    expect(chips.where((c) => c.label == 'Warm up here'), hasLength(1));
    expect(tester.takeException(), isNull);
  });
}

void sprintCardTests() {
  testWidgets('Sprint card shows only when onSprint is given', (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var tapped = 0;
    await tester.pumpWidget(_wrap(NuDifficultyScreen(
      onSprint: () => tapped++,
      sprintBest: 'Best: 23',
    )));
    await tester.pump();
    expect(find.text('Best: 23'), findsOneWidget);
    await tester.tap(find.text('Best: 23'));
    expect(tapped, 1);

    await tester.pumpWidget(_wrap(const NuDifficultyScreen()));
    await tester.pump();
    expect(find.text('Best: 23'), findsNothing);
  });
}
