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
  testWidgets('throws for a theme without a C27 look yet', (tester) async {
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
          child: NuToast(message: 'Advertising room!'),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 250)),
      (name: 'tablet', size: Size(1280, 250)),
    ]) {
      testWidgets('${size.name} — icon / plain / VI', (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const _Harness(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NuToast(
                icon: Icons.bluetooth,
                message: 'Advertising room! Waiting for opponent...',
              ),
              SizedBox(height: 12),
              NuToast(message: 'Chế độ đối kháng đã kết nối'),
            ],
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_toast_teal_${size.name}.png'),
        );
      });
    }
  });
}
