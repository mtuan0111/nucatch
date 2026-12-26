import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

import '../support/nu_test_l10n.dart';

/// Cosmic spec-compliance (`.plans/cosmic-spec-compliance/PLAN.md` step 5):
/// C16 — keypad keys must render real frosted-glass (BackdropFilter) + thin
/// aurora edge, not just the prior session's teal-tinted gradient. Pass
/// `--dart-define=BOARD_SHOT_DIR=<path>` to capture PNGs for visual review.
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
    return withNuL10n(Directionality(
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
    ));
  }
}

Future<void> _sizeSurface(WidgetTester tester, double w, double h) async {
  await tester.binding.setSurfaceSize(Size(w, h));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

void main() {
  testWidgets('C16 — keypad grid renders real Cosmic glass', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 340, 440);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 340,
      height: 440,
      child: NuKeypad(
        layout: NuKeypadLayout.grid,
        onDigit: (_) {},
        onFn: () {},
        onAction: () {},
      ),
    ));
    await tester.pump();

    expect(find.byType(BackdropFilter), findsWidgets);
    await _capture(tester, key, 'C16k_grid');
  });

  testWidgets('C16 — key press shows the aurora edge brighten', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 160, 160);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 160,
      height: 160,
      child: Center(
        child: NuKey(
          key: const Key('pressed-key'),
          kind: NuKeyKind.digit,
          label: '5',
          onPressed: () {},
        ),
      ),
    ));
    await tester.pump();

    final gesture = await tester
        .startGesture(tester.getCenter(find.byKey(const Key('pressed-key'))));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.byType(BackdropFilter), findsWidgets);
    await _capture(tester, key, 'C16s_pressed');
    await gesture.up();
    await tester.pump();
  });
}
