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
  testWidgets('throws for a theme without a C29 look yet', (tester) async {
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
          child: NuDivider(),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 150)),
      (name: 'tablet', size: Size(1280, 150)),
    ]) {
      testWidgets(size.name, (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        // `Column(mainAxisSize: min)` gives its child loose constraints —
        // a bare `NuDivider()` as the harness's sole/direct child would
        // instead inherit the harness `Container`'s own tight constraints,
        // forcing the divider's explicit `height: 1` to be overridden by
        // the ambient tight height (the same reason every other golden in
        // this suite wraps its content in a `Column`/`Row`).
        await tester.pumpWidget(const _Harness(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [NuDivider()],
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_divider_teal_${size.name}.png'),
        );
      });
    }
  });
}
