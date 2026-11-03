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
  testWidgets('throws for a theme without a C13 look yet', (tester) async {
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
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: NuSlider(value: 5, max: 10),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('tapping the track reports a value', (tester) async {
    double? reported;
    await tester.pumpWidget(_Harness(
      child: NuSlider(value: 0, max: 10, onChanged: (v) => reported = v),
    ));
    final topLeft = tester.getTopLeft(find.byType(NuSlider));
    final size = tester.getSize(find.byType(NuSlider));
    // Tap near the right end of the track (well clear of the trailing value
    // badge) to move the value up from 0.
    await tester.tapAt(
        Offset(topLeft.dx + size.width * 0.6, topLeft.dy + size.height / 2));
    await tester.pump();
    expect(reported, isNotNull);
    expect(reported, greaterThan(0));
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 200)),
      (name: 'tablet', size: Size(1280, 200)),
    ]) {
      testWidgets('${size.name} — mid value / disabled', (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_Harness(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NuSlider(value: 8, max: 10, onChanged: (_) {}),
              const SizedBox(height: 16),
              const NuSlider(value: 3, max: 10),
            ],
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_slider_teal_${size.name}.png'),
        );
      });
    }
  });
}
