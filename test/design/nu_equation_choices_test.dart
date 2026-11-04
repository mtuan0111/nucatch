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
          height: 420,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(gradient: bundle.theme.background),
          child: child,
        ),
      ),
    );
  }
}

void main() {
  testWidgets('throws for a theme without a look yet', (tester) async {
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
          child: SizedBox(
            height: 300,
            child: NuEquationChoices(equations: ['1', '2', '3']),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('tapping an equation reports its index', (tester) async {
    int? tapped;
    await tester.pumpWidget(_Harness(
      child: NuEquationChoices(
        equations: const ['19', '17', '21'],
        onSelect: (i) => tapped = i,
      ),
    ));
    await tester.tap(find.text('17'));
    await tester.pump();
    expect(tapped, 1);
  });

  testWidgets('isEnabled false makes buttons non-interactive', (tester) async {
    int? tapped;
    await tester.pumpWidget(_Harness(
      child: NuEquationChoices(
        equations: const ['19', '17', '21'],
        isEnabled: false,
        onSelect: (i) => tapped = i,
      ),
    ));
    await tester.tap(find.text('17'));
    await tester.pump();
    expect(tapped, isNull);
  });

  testWidgets('showCorrectAnswer blocks further taps', (tester) async {
    int? tapped;
    await tester.pumpWidget(_Harness(
      child: NuEquationChoices(
        equations: const ['19', '17', '21'],
        correctIndex: 1,
        showCorrectAnswer: true,
        onSelect: (i) => tapped = i,
      ),
    ));
    await tester.tap(find.text('17'));
    await tester.pump();
    expect(tapped, isNull);
  });

  testWidgets('isCorrectAnimating / showCorrectAnswer render without throwing',
      (tester) async {
    await tester.pumpWidget(_Harness(
      child: NuEquationChoices(
        equations: const ['19', '17', '21'],
        selectedOption: 1,
        correctIndex: 1,
        isCorrectAnimating: true,
        onSelect: (_) {},
      ),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(_Harness(
      child: NuEquationChoices(
        equations: const ['19', '17', '21'],
        selectedOption: 0,
        correctIndex: 1,
        showCorrectAnswer: true,
        onSelect: (_) {},
      ),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 420)),
      (name: 'tablet', size: Size(1280, 420)),
    ]) {
      testWidgets('${size.name} — idle / revealed', (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_Harness(
          child: Row(
            children: [
              Expanded(
                child: NuEquationChoices(
                  equations: const ['579', '580', '569'],
                  selectedOption: null,
                  onSelect: (_) {},
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: NuEquationChoices(
                  equations: const ['579', '580', '569'],
                  selectedOption: 1,
                  correctIndex: 0,
                  showCorrectAnswer: true,
                  onSelect: (_) {},
                ),
              ),
            ],
          ),
        ));
        await tester.pump();

        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile(
              'goldens/nu_equation_choices_teal_${size.name}.png'),
        );
      });
    }
  });
}
