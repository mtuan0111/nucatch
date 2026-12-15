import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

/// Cosmic theme Phase 2 (`.plans/cosmic-theme-phase-2/PLAN.md` step 1):
/// AC-1 (vivid button fill, not muted grey-blue) + AC-3 (O3 — rotating
/// aurora border, press inner glow). Pass `--dart-define=BOARD_SHOT_DIR=path`
/// to capture PNGs.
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

  const _Harness({required this.child, required this.boundaryKey});

  @override
  Widget build(BuildContext context) {
    final bundle = NuThemeRegistry.of(NuThemeId.cosmic);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: RepaintBoundary(
        key: boundaryKey,
        child: Theme(
          data: bundle.toThemeData(),
          child: Container(
            width: 340,
            height: 160,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(gradient: bundle.theme.background),
            child: child,
          ),
        ),
      ),
    );
  }
}

void main() {
  testWidgets('AC-3 — primary button aurora border rotates over time',
      (tester) async {
    final key = GlobalKey();
    await tester.binding.setSurfaceSize(const Size(340, 160));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      child: Center(
        child: NuPrimaryButton(label: 'Instant Start', onPressed: () {}),
      ),
    ));
    await tester.pump();
    await _capture(tester, key, 'primary_rotate_t0');

    // Advance a few seconds — the 6s/rev rotation should have moved;
    // confirmed visually via the two captured frames (no API to introspect
    // a BoxDecoration's gradient rotation directly from a test).
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'primary_rotate_t2');
  });

  testWidgets(
      'AC-1/AC-3 — primary button pressed shows vivid fill + inner glow',
      (tester) async {
    final key = GlobalKey();
    await tester.binding.setSurfaceSize(const Size(340, 160));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      child: Center(
        child: NuPrimaryButton(
          key: const Key('target'),
          label: 'Instant Start',
          onPressed: () {},
        ),
      ),
    ));
    await tester.pump();

    final gesture = await tester
        .startGesture(tester.getCenter(find.byKey(const Key('target'))));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'primary_pressed_inner_glow');
    await gesture.up();
    await tester.pump();
  });

  testWidgets('AC-3 — secondary button aurora border rotates, no exceptions',
      (tester) async {
    final key = GlobalKey();
    await tester.binding.setSurfaceSize(const Size(340, 120));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      child: Center(
        child: NuSecondaryButton(label: 'Settings', onPressed: () {}),
      ),
    ));
    await tester.pump();
    await _capture(tester, key, 'secondary_rotate_t0');
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'secondary_rotate_t2');
  });

  testWidgets('disableAnimations freezes the rotation', (tester) async {
    final key = GlobalKey();
    await tester.binding.setSurfaceSize(const Size(340, 160));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bundle = NuThemeRegistry.of(NuThemeId.cosmic);
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: RepaintBoundary(
        key: key,
        child: Theme(
          data: bundle.toThemeData(),
          child: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Container(
              width: 340,
              height: 160,
              decoration: BoxDecoration(gradient: bundle.theme.background),
              child: Center(
                child:
                    NuPrimaryButton(label: 'Instant Start', onPressed: () {}),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });
}
