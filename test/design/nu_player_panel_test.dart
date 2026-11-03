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
  testWidgets('throws for a theme without a C21 look yet', (tester) async {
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
          child: NuPlayerPanel(side: NuPlayerSide.you, name: 'You'),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 500)),
      (name: 'tablet', size: Size(1280, 500)),
    ]) {
      testWidgets('${size.name} — you / opponent / active / mini',
          (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const _Harness(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: NuPlayerPanel(
                      side: NuPlayerSide.you,
                      name: 'You',
                      level: '3-1',
                      score: '60',
                      starsOf3: 2,
                      active: true,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: NuPlayerPanel(
                      side: NuPlayerSide.opponent,
                      name: 'Opponent',
                      level: '2-4',
                      score: '48',
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: NuPlayerPanel(
                        side: NuPlayerSide.you, name: 'You', mini: true),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: NuPlayerPanel(
                        side: NuPlayerSide.opponent,
                        name: 'Chế độ đối kháng',
                        mini: true),
                  ),
                ],
              ),
            ],
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_player_panel_teal_${size.name}.png'),
        );
      });
    }
  });
}
