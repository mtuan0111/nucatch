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
  testWidgets('throws for a theme without a C18 look yet', (tester) async {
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
          child: NuAnswerInput(value: '53'),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('renders the typed value', (tester) async {
    await tester.pumpWidget(const _Harness(child: NuAnswerInput(value: '48')));
    expect(find.text('48'), findsOneWidget);
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 500)),
      (name: 'tablet', size: Size(1280, 500)),
    ]) {
      testWidgets('${size.name} — idle / correct / wrong', (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const _Harness(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NuAnswerInput(value: '5'),
              SizedBox(height: 16),
              NuAnswerInput(value: '53', status: NuAnswerStatus.correct),
              SizedBox(height: 16),
              NuAnswerInput(value: '48', status: NuAnswerStatus.wrong),
            ],
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_answer_input_teal_${size.name}.png'),
        );
      });
    }
  });
}
