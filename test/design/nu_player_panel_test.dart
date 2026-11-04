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
          child: NuPlayerPanel(side: NuPlayerSide.you, label: 'You'),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('empty level hides the level row', (tester) async {
    await tester.pumpWidget(const _Harness(
      child: NuPlayerPanel(
        side: NuPlayerSide.opponent,
        label: 'Opponent',
        score: '4',
      ),
    ));
    expect(find.textContaining('Level'), findsNothing);
  });

  testWidgets('you + active shows the turn chip, not an avatar',
      (tester) async {
    await tester.pumpWidget(const _Harness(
      child: NuPlayerPanel(
        side: NuPlayerSide.you,
        label: 'You',
        active: true,
        turnLabel: 'Your turn',
      ),
    ));
    expect(find.text('Your turn'), findsOneWidget);
    expect(find.byIcon(Icons.person), findsNothing);
  });

  testWidgets('opponent + active still shows an avatar, not a turn chip',
      (tester) async {
    await tester.pumpWidget(const _Harness(
      child: NuPlayerPanel(
        side: NuPlayerSide.opponent,
        label: 'Opponent',
        active: true,
        turnLabel: 'Your turn',
      ),
    ));
    expect(find.text('Your turn'), findsNothing);
    expect(find.byIcon(Icons.person), findsOneWidget);
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 500)),
      (name: 'tablet', size: Size(1280, 500)),
    ]) {
      testWidgets('${size.name} — you / opponent / active / compact height',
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
                      label: 'You',
                      level: '3-1',
                      score: '60',
                      stars: 2,
                      active: true,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: NuPlayerPanel(
                      side: NuPlayerSide.opponent,
                      label: 'Opponent',
                      score: '48',
                      stars: 1,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: NuPlayerPanel(
                      side: NuPlayerSide.you,
                      label: 'You',
                      score: '8',
                      height: 104,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: NuPlayerPanel(
                      side: NuPlayerSide.opponent,
                      label: 'Chế độ đối kháng',
                      score: '2',
                      height: 104,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ));
        await tester.pump();

        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_player_panel_teal_${size.name}.png'),
        );
      });
    }
  });
}
