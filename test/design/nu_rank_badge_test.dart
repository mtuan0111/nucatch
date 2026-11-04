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
          child: NuRankRow(
              rank: 1, name: 'NumNinja', mode: 'Extreme Mode', score: '980'),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('medal kind renders without a numeral', (tester) async {
    await tester.pumpWidget(
        const _Harness(child: NuRankBadge(kind: NuRankBadgeKind.medal)));
    expect(find.text('1'), findsNothing);
    expect(find.text('2'), findsNothing);
    expect(find.text('3'), findsNothing);
    expect(find.bySemanticsLabel('Medal'), findsOneWidget);
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 500)),
      (name: 'tablet', size: Size(1280, 500)),
    ]) {
      testWidgets('${size.name} — ranks 1/2/4/you, VI name', (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const _Harness(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NuRankRow(
                  rank: 1,
                  name: 'NumNinja',
                  mode: 'Extreme Mode',
                  score: '980'),
              SizedBox(height: 10),
              NuRankRow(
                  rank: 2, name: 'QuickAdd', mode: 'Hard Mode', score: '915'),
              SizedBox(height: 10),
              NuRankRow(
                  rank: 4,
                  name: 'SumSprinter',
                  mode: 'Medium Mode',
                  score: '806'),
              SizedBox(height: 10),
              NuRankRow(
                rank: 5,
                name: 'Điểm Số',
                mode: 'Medium Mode',
                score: '743',
                isYou: true,
              ),
            ],
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_rank_badge_teal_${size.name}.png'),
        );
      });
    }
  });
}
