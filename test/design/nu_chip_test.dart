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
  testWidgets('throws for a theme without a C10 look yet', (tester) async {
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
          child: NuChip(label: 'Best 980'),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 844)),
      (name: 'tablet', size: Size(1280, 800)),
    ]) {
      testWidgets('${size.name} — all tones / icon / VI', (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const _Harness(
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              NuChip(label: 'Streak', value: '5'),
              NuChip(
                label: 'Best',
                value: '980',
                icon: Icons.star,
                iconColor: Colors.amber,
                tone: NuChipTone.tertiary,
              ),
              NuChip(
                label: 'Level',
                value: '3-1',
                icon: Icons.access_time,
                tone: NuChipTone.primary,
              ),
              NuChip(label: 'Last played', tone: NuChipTone.info),
              NuChip(value: '5s', tone: NuChipTone.timer),
              NuChip(
                label: 'Your turn',
                icon: Icons.bolt,
                tone: NuChipTone.gold,
              ),
              NuChip(label: 'Streak', value: '3', tone: NuChipTone.success),
              NuChip(label: 'Cấp độ', value: '3-1', tone: NuChipTone.primary),
            ],
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_chip_teal_${size.name}.png'),
        );
      });
    }
  });
}
