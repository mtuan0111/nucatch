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
  testWidgets('renders its child', (tester) async {
    await tester.pumpWidget(
        const _Harness(child: NuGlassPanel(child: Text('content'))));
    expect(find.text('content'), findsOneWidget);
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 200)),
      (name: 'tablet', size: Size(1280, 200)),
    ]) {
      testWidgets(size.name, (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const _Harness(
          child: NuGlassPanel(
            child: NuText('Glass panel', variant: NuTextVariant.body),
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_glass_panel_teal_${size.name}.png'),
        );
      });
    }
  });
}
