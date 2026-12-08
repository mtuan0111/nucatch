import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

/// Cosmic spec-compliance (`.plans/cosmic-spec-compliance/PLAN.md` step 1):
/// NuEquationChoices (Pick Right mode) must not throw for Cosmic — it did,
/// a real production crash (Cosmic + Pick Right difficulty). Pass
/// `--dart-define=BOARD_SHOT_DIR=<path>` to capture a PNG for visual
/// review; no reference-art cell exists for this widget (checked both
/// board_compare.py and montage_compare.py), so there's no numeric score.
const _outDir = String.fromEnvironment('BOARD_SHOT_DIR', defaultValue: '');

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  if (_outDir.isEmpty) return;
  final boundary =
      key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 2.0));
  final bytes = await tester
      .runAsync(() => image!.toByteData(format: ui.ImageByteFormat.png));
  File('$_outDir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
}

class _Harness extends StatelessWidget {
  final Widget child;
  final GlobalKey boundaryKey;
  final double width;
  final double height;

  const _Harness({
    required this.child,
    required this.boundaryKey,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final bundle = NuThemeRegistry.of(NuThemeId.cosmic);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: RepaintBoundary(
        key: boundaryKey,
        child: Theme(
          data: bundle.toThemeData(),
          child: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Container(
              width: width,
              height: height,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(gradient: bundle.theme.background),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _sizeSurface(WidgetTester tester, double w, double h) async {
  await tester.binding.setSurfaceSize(Size(w, h));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

void main() {
  testWidgets('Cosmic + Pick Right renders without throwing', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 400, 420);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 400,
      height: 420,
      child: NuEquationChoices(
        equations: const ['5 + 3', '9 - 1', '2 × 4'],
        correctIndex: 2,
        onSelect: (_) {},
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(BackdropFilter), findsWidgets);
    await _capture(tester, key, 'equation_choices_idle');
  });

  testWidgets('Cosmic + Pick Right: correct-answer reveal renders',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 400, 420);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 400,
      height: 420,
      child: NuEquationChoices(
        equations: const ['5 + 3', '9 - 1', '2 × 4'],
        correctIndex: 2,
        selectedOption: 0,
        showCorrectAnswer: true,
        onSelect: (_) {},
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'equation_choices_reveal');
  });
}
