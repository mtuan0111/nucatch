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
  testWidgets('throws for a theme without a look yet', (tester) async {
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
          child: NuRadar(),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('stops its sweep ticker when animations are disabled',
      (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: _Harness(child: NuRadar()),
      ),
    );
    // pumpAndSettle would hang forever if the sweep kept animating.
    await tester.pumpAndSettle();
  });

  testWidgets('is excluded from the semantics tree (decorative)',
      (tester) async {
    await tester.pumpWidget(const _Harness(
      child: NuRadar(),
    ));
    final handle = tester.ensureSemantics();
    expect(find.bySemanticsLabel('Bluetooth'), findsNothing);
    handle.dispose();
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 420)),
      (name: 'tablet', size: Size(1280, 420)),
    ]) {
      testWidgets('${size.name} — primary / tertiary / center badge',
          (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: _Harness(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  NuRadar(size: 160),
                  SizedBox(width: 16),
                  NuRadar(
                    size: 160,
                    tone: NuRadarTone.tertiary,
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_radar_teal_${size.name}.png'),
        );
      });
    }
  });
}
