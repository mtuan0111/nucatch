import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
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
  testWidgets('throws for a theme without a C08 look yet', (tester) async {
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
          child: NuChoiceCard(
            variant: NuChoiceCardVariant.solo,
            icon: Icons.person,
            title: 'Solo Mode',
          ),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('tap fires onPressed', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_Harness(
      child: NuChoiceCard(
        variant: NuChoiceCardVariant.solo,
        icon: Icons.person,
        title: 'Solo Mode',
        onPressed: () => taps++,
      ),
    ));
    await tester.tap(find.byType(NuChoiceCard));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('disabled card ignores taps', (tester) async {
    await tester.pumpWidget(const _Harness(
      child: NuChoiceCard(
        variant: NuChoiceCardVariant.solo,
        icon: Icons.person,
        title: 'Solo Mode',
      ),
    ));
    final semantics = tester.getSemantics(find.byType(NuChoiceCard));
    expect(semantics.hasFlag(SemanticsFlag.isEnabled), isFalse);
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 1650)),
      (name: 'tablet', size: Size(1280, 1650)),
    ]) {
      testWidgets(
          '${size.name} — every variant, with description / badge / index / VI',
          (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_Harness(
          child: Column(
            children: [
              NuChoiceCard(
                variant: NuChoiceCardVariant.solo,
                icon: Icons.person,
                title: 'Solo Mode',
                description: 'Play alone and challenge your high score',
                onPressed: () {},
              ),
              const SizedBox(height: 12),
              NuChoiceCard(
                variant: NuChoiceCardVariant.combat,
                icon: Icons.bolt,
                title: 'Combat Mode',
                description: 'Play with another player',
                onPressed: () {},
              ),
              const SizedBox(height: 12),
              NuChoiceCard(
                variant: NuChoiceCardVariant.medium,
                icon: Icons.speed,
                title: 'Medium',
                index: 2,
                badge:
                    const NuChip(label: 'LAST PLAYED', tone: NuChipTone.gold),
                onPressed: () {},
              ),
              const SizedBox(height: 12),
              NuChoiceCard(
                variant: NuChoiceCardVariant.hard,
                icon: Icons.local_fire_department,
                title: 'Hard',
                index: 3,
                onPressed: () {},
              ),
              const SizedBox(height: 12),
              NuChoiceCard(
                variant: NuChoiceCardVariant.extreme,
                icon: Icons.whatshot,
                title: 'Extreme',
                index: 4,
                onPressed: () {},
              ),
              const SizedBox(height: 12),
              NuChoiceCard(
                variant: NuChoiceCardVariant.createRoom,
                icon: Icons.add_circle_outline,
                title: 'Create Room',
                description: 'Host a new game and let opponents join',
                onPressed: () {},
              ),
              const SizedBox(height: 12),
              NuChoiceCard(
                variant: NuChoiceCardVariant.joinRoom,
                icon: Icons.login,
                title: 'Join Room',
                description: 'Enter a room code to join an existing game',
                onPressed: () {},
              ),
              const SizedBox(height: 12),
              const NuChoiceCard(
                variant: NuChoiceCardVariant.pickRight,
                icon: Icons.touch_app,
                title: 'Chế độ đối kháng',
              ),
            ],
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_choice_card_teal_${size.name}.png'),
        );
      });
    }
  });
}
