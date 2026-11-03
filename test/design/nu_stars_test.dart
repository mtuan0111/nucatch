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
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(gradient: bundle.theme.background),
          child: child,
        ),
      ),
    );
  }
}

void main() {
  testWidgets('throws for a theme without a C-row look yet', (tester) async {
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
          child: NuStars(count: 2),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('renders total icons, filled vs empty via semantics label',
      (tester) async {
    await tester.pumpWidget(const _Harness(child: NuStars(count: 2, total: 3)));
    expect(find.byIcon(Icons.star), findsNWidgets(3));
    expect(find.bySemanticsLabel('2 of 3 stars'), findsOneWidget);
  });

  testWidgets('heart shape renders Icons.favorite and lives label',
      (tester) async {
    await tester.pumpWidget(const _Harness(
      child: NuStars(count: 1, total: 3, shape: NuStarsShape.heart),
    ));
    expect(find.byIcon(Icons.favorite), findsNWidgets(3));
    expect(find.bySemanticsLabel('1 of 3 lives'), findsOneWidget);
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 100)),
      (name: 'tablet', size: Size(1280, 100)),
    ]) {
      testWidgets('${size.name} — star / heart', (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const _Harness(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              NuStars(count: 2, total: 3),
              SizedBox(width: 24),
              NuStars(count: 1, total: 3, shape: NuStarsShape.heart),
            ],
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_stars_teal_${size.name}.png'),
        );
      });
    }
  });
}
