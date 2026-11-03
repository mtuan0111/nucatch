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
          decoration: BoxDecoration(gradient: bundle.theme.background),
          child: child,
        ),
      ),
    );
  }
}

void main() {
  testWidgets('throws for a theme without a C26 look yet', (tester) async {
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
          child: NuDialog(title: 'Paused', primaryLabel: 'Resume'),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('tapping primary/secondary fires their callbacks',
      (tester) async {
    var resumed = 0, quit = 0;
    await tester.pumpWidget(_Harness(
      child: NuDialog(
        title: 'Paused',
        primaryLabel: 'Resume',
        onPrimary: () => resumed++,
        secondaryLabel: 'Quit',
        onSecondary: () => quit++,
      ),
    ));
    await tester.tap(find.text('RESUME'));
    await tester.tap(find.text('QUIT'));
    await tester.pump();
    expect(resumed, 1);
    expect(quit, 1);
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 600)),
      (name: 'tablet', size: Size(1280, 600)),
    ]) {
      testWidgets('${size.name} — primary only / both actions / VI',
          (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_Harness(
          child: NuDialog(
            title: 'Paused',
            message: 'Chế độ đối kháng đang tạm dừng',
            primaryLabel: 'Resume',
            onPrimary: () {},
            secondaryLabel: 'Quit',
            onSecondary: () {},
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_dialog_teal_${size.name}.png'),
        );
      });
    }
  });
}
