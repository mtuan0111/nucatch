import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

class _Harness extends StatelessWidget {
  final Widget child;
  const _Harness({required this.child});

  @override
  Widget build(BuildContext context) {
    final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
    return Theme(
      data: bundle.toThemeData(),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Container(
          width: 390,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(gradient: bundle.theme.background),
          child: child,
        ),
      ),
    );
  }
}

void main() {
  testWidgets('throws for a theme without a C20 look yet', (tester) async {
    final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
    final data = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.transparent,
      extensions: [bundle.theme.copyWith(id: NuThemeId.clayToy), bundle.motion],
    );
    await tester.pumpWidget(
      Theme(
        data: data,
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: NuLeaderRow(
            rank: 1,
            player: 'NumNinja',
            mode: 'Extreme Mode',
            date: '31/10/2026',
            score: '980',
          ),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('exposes rank/player/mode/date/score as one semantics node',
      (tester) async {
    await tester.pumpWidget(const _Harness(
      child: NuLeaderRow(
        rank: 1,
        player: 'NumNinja',
        mode: 'Extreme Mode',
        date: '31/10/2026',
        score: '980',
      ),
    ));
    expect(
      find.bySemanticsLabel('1. NumNinja, Extreme Mode, 31/10/2026, 980'),
      findsOneWidget,
    );
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 600)),
      (name: 'tablet', size: Size(1280, 600)),
    ]) {
      testWidgets('${size.name} — podium (1-3), plain (4+), isYou',
          (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const _Harness(
          child: Column(
            children: [
              NuLeaderRow(
                rank: 1,
                player: 'NumNinja',
                mode: 'Extreme Mode',
                date: '31/10/2026',
                score: '980',
              ),
              SizedBox(height: 8),
              NuLeaderRow(
                rank: 2,
                player: 'QuickAdd',
                mode: 'Hard Mode',
                date: '30/10/2026',
                score: '915',
              ),
              SizedBox(height: 8),
              NuLeaderRow(
                rank: 3,
                player: 'MathMaven',
                mode: 'Medium Mode',
                date: '30/10/2026',
                score: '870',
              ),
              SizedBox(height: 14),
              NuLeaderRow(
                rank: 4,
                player: 'SumSprinter',
                mode: 'Medium Mode',
                date: '',
                score: '806',
                isYou: true,
              ),
              SizedBox(height: 8),
              NuLeaderRow(
                rank: 5,
                player: 'DigitDynamo',
                mode: 'Medium Mode',
                date: '',
                score: '742',
                badgeWidth: 54,
              ),
            ],
          ),
        ));
        await tester.pump();

        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_leader_row_teal_${size.name}.png'),
        );
      });
    }
  });
}
