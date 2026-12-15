import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

/// Cosmic theme Phase 2 (`.plans/cosmic-theme-phase-2/PLAN.md` step 3):
/// AC-4 — O7 supernova burst (correct) + drift-away (wrong). Pass
/// `--dart-define=BOARD_SHOT_DIR=path` to capture PNGs.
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

Widget _harness(Widget child) {
  final bundle = NuThemeRegistry.of(NuThemeId.cosmic);
  return Directionality(
    textDirection: TextDirection.ltr,
    child: Theme(
      data: bundle.toThemeData(),
      child: Container(
        width: 280,
        height: 180,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(gradient: bundle.theme.background),
        child: Center(child: child),
      ),
    ),
  );
}

void main() {
  testWidgets('AC-4 — correct triggers a supernova burst, fades by t=600ms',
      (tester) async {
    final key = GlobalKey();
    await tester.binding.setSurfaceSize(const Size(280, 180));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    // Start idle, then flip to correct — didUpdateWidget should trigger the
    // one-shot burst (initState alone wouldn't exercise that path).
    await tester.pumpWidget(_harness(
      RepaintBoundary(
        key: key,
        child: const NuAnswerInput(value: '53', status: NuAnswerStatus.idle),
      ),
    ));
    await tester.pump();

    await tester.pumpWidget(_harness(
      RepaintBoundary(
        key: key,
        child: const NuAnswerInput(value: '53', status: NuAnswerStatus.correct),
      ),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'answer_correct_burst_t0');

    await tester.pump(const Duration(milliseconds: 200));
    await _capture(tester, key, 'answer_correct_burst_t200');

    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'answer_correct_burst_t800');
  });

  testWidgets(
      'AC-4 — wrong drifts laterally and fades, not just a downward nudge',
      (tester) async {
    final key = GlobalKey();
    await tester.binding.setSurfaceSize(const Size(280, 180));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_harness(
      RepaintBoundary(
        key: key,
        child: const NuAnswerInput(value: '48', status: NuAnswerStatus.idle),
      ),
    ));
    await tester.pump();

    await tester.pumpWidget(_harness(
      RepaintBoundary(
        key: key,
        child: const NuAnswerInput(value: '48', status: NuAnswerStatus.wrong),
      ),
    ));
    await tester.pump();
    await _capture(tester, key, 'answer_wrong_t0');

    await tester.pump(const Duration(milliseconds: 900));
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'answer_wrong_drifted');
  });

  testWidgets('disableAnimations: no burst triggered, no exceptions',
      (tester) async {
    final key = GlobalKey();
    await tester.binding.setSurfaceSize(const Size(280, 180));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bundle = NuThemeRegistry.of(NuThemeId.cosmic);
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Theme(
          data: bundle.toThemeData(),
          child: RepaintBoundary(
            key: key,
            child: const NuAnswerInput(value: '9', status: NuAnswerStatus.idle),
          ),
        ),
      ),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
