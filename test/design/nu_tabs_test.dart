import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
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
          child: NuTabs(items: ['A', 'B'], selected: 0),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('tapping a segment reports its index', (tester) async {
    final taps = <int>[];
    await tester.pumpWidget(_Harness(
      child: NuTabs(
        items: const ['In a day', 'In a week', 'All time'],
        selected: 1,
        onChanged: taps.add,
      ),
    ));
    await tester.tap(find.text('All time'));
    await tester.pump();
    expect(taps, [2]);
  });

  testWidgets('null onChanged makes segments non-interactive', (tester) async {
    await tester.pumpWidget(const _Harness(
      child: NuTabs(items: ['A', 'B'], selected: 0),
    ));
    final semantics = tester.getSemantics(find.text('B'));
    expect(
        semantics.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 220)),
      (name: 'tablet', size: Size(1280, 220)),
    ]) {
      testWidgets('${size.name} — selected segment / VI', (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_Harness(
          child: Column(
            children: [
              NuTabs(
                items: const ['In a day', 'In a week', 'All time'],
                selected: 1,
                onChanged: (_) {},
              ),
              const SizedBox(height: 12),
              const NuTabs(
                items: ['Trong ngày', 'Trong tuần', 'Tất cả'],
                selected: 2,
              ),
            ],
          ),
        ));
        await tester.pump();

        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_tabs_teal_${size.name}.png'),
        );
      });
    }
  });
}
