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
  testWidgets('tap reports the flipped value', (tester) async {
    bool? newValue;
    await tester.pumpWidget(_Harness(
      child: NuToggle(value: false, onChanged: (v) => newValue = v),
    ));
    await tester.tap(find.byType(NuToggle));
    await tester.pump();
    expect(newValue, isTrue);
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 150)),
      (name: 'tablet', size: Size(1280, 150)),
    ]) {
      testWidgets('${size.name} — on / off', (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const _Harness(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              NuToggle(value: true),
              SizedBox(width: 20),
              NuToggle(value: false),
            ],
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_toggle_teal_${size.name}.png'),
        );
      });
    }
  });
}
