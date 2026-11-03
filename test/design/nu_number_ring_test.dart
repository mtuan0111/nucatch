import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

class _Harness extends StatelessWidget {
  final Widget child;
  const _Harness({required this.child});

  @override
  Widget build(BuildContext context) {
    final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: bundle.toThemeData(),
      // See `test/design/nu_home_screen_test.dart` for why `copyWith` (not a
      // fresh `MediaQueryData(disableAnimations: true)`) is required here —
      // the latter resets `size` to zero and silently breaks layout.
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(gradient: bundle.theme.background),
            child: child,
          ),
        ),
      ),
    );
  }
}

void main() {
  testWidgets('throws for a theme without a C17 look yet', (tester) async {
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
          child: NuNumberRing(value: '34', progress: 0.5, size: 200),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('renders the value', (tester) async {
    await tester.pumpWidget(const _Harness(
      child: NuNumberRing(value: '34', progress: 0.75, size: 200),
    ));
    await tester.pump();
    expect(find.text('34'), findsOneWidget);
    expect(find.bySemanticsLabel('Number 34'), findsOneWidget);
  });

  testWidgets('progress change tweens without throwing', (tester) async {
    await tester.pumpWidget(const _Harness(
      child: NuNumberRing(value: '5', progress: 1.0, size: 200),
    ));
    await tester.pump();

    await tester.pumpWidget(const _Harness(
      child: NuNumberRing(value: '5', progress: 0.2, size: 200),
    ));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 150));
    expect(tester.takeException(), isNull);
  });

  testWidgets('correct/wrong feedback plays without throwing', (tester) async {
    await tester.pumpWidget(const _Harness(
      child: NuNumberRing(value: '5', progress: 0.5, size: 200),
    ));
    await tester.pump();

    await tester.pumpWidget(const _Harness(
      child: NuNumberRing(
        value: '5',
        progress: 0.5,
        size: 200,
        feedback: NuRingFeedback.correct,
      ),
    ));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const _Harness(
      child: NuNumberRing(value: '5', progress: 0.5, size: 200),
    ));
    await tester.pumpWidget(const _Harness(
      child: NuNumberRing(
        value: '5',
        progress: 0.5,
        size: 200,
        feedback: NuRingFeedback.wrong,
      ),
    ));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 260)),
      (name: 'tablet', size: Size(1280, 260)),
    ]) {
      testWidgets('${size.name} — static ring', (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const _Harness(
          child: Center(
            child: NuNumberRing(value: '34', progress: 0.75, size: 230),
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_number_ring_teal_${size.name}.png'),
        );
      });
    }
  });
}
