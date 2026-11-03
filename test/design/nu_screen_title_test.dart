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
  testWidgets('throws for a theme without a C03 look yet', (tester) async {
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
          child: NuScreenTitle('Select Play Mode'),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('renders plain text without an accent word', (tester) async {
    await tester.pumpWidget(const _Harness(child: NuScreenTitle('Top Score')));
    expect(find.text('Top Score'), findsOneWidget);
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 844)),
      (name: 'tablet', size: Size(1280, 800)),
    ]) {
      testWidgets('${size.name} — plain / accent word / VI', (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const _Harness(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NuScreenTitle('Top Score'),
              SizedBox(height: 16),
              NuScreenTitle('Choose your', accentText: 'arena'),
              SizedBox(height: 16),
              NuScreenTitle('Chế độ đối kháng'),
            ],
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_screen_title_teal_${size.name}.png'),
        );
      });
    }
  });
}
