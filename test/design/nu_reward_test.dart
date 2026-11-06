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
  testWidgets('throws for a theme without a C25 look yet', (tester) async {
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
          child: NuReward(),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('stops its ticker when animations are disabled', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: const _Harness(child: NuReward()),
      ),
    );
    // pumpAndSettle would hang forever if the reward kept animating.
    await tester.pumpAndSettle();
  });

  testWidgets('renders NuReward with useSvg: true and NuTrophySvg without errors', (tester) async {
    await tester.pumpWidget(
      const _Harness(child: NuReward(useSvg: true)),
    );
    expect(find.byType(NuTrophySvg), findsOneWidget);
    await tester.pump();
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 300)),
      (name: 'tablet', size: Size(1280, 300)),
    ]) {
      testWidgets(size.name, (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: _Harness(child: NuReward()),
          ),
        );
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_reward_teal_${size.name}.png'),
        );
      });
    }

    testWidgets('narrower width (You Win landscape sizing)', (tester) async {
      tester.view.physicalSize = const Size(390, 220);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: _Harness(child: NuReward(width: 170)),
        ),
      );
      await tester.pump();

      await expectLater(
        find.byType(_Harness),
        matchesGoldenFile('goldens/nu_reward_teal_narrow.png'),
      );
    });
  });
}
