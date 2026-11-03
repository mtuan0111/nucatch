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
  testWidgets('throws for a theme without a C11 look yet', (tester) async {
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
          child: NuSegmentedTabs(labels: ['A', 'B'], selectedIndex: 0),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('tapping a segment reports its index', (tester) async {
    int? selected;
    await tester.pumpWidget(_Harness(
      child: NuSegmentedTabs(
        labels: const ['In a day', 'In a week', 'All time'],
        selectedIndex: 1,
        onChanged: (i) => selected = i,
      ),
    ));
    await tester.tap(find.text('All time'));
    await tester.pump();
    expect(selected, 2);
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 200)),
      (name: 'tablet', size: Size(1280, 200)),
    ]) {
      testWidgets('${size.name} — selected middle', (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_Harness(
          child: NuSegmentedTabs(
            labels: const ['In a day', 'In a week', 'All time'],
            selectedIndex: 1,
            onChanged: (_) {},
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_segmented_tabs_teal_${size.name}.png'),
        );
      });
    }
  });
}
