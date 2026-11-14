import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

/// Cosmic spec-compliance (`.plans/cosmic-spec-compliance/PLAN.md` step 3):
/// C02 — nu_icon_button / nu_back_button must render real frosted-glass
/// (BackdropFilter) + aurora-border Cosmic surfaces, not fall through to
/// Teal Glow's look. Pass `--dart-define=BOARD_SHOT_DIR=<path>` to capture
/// PNGs for visual review; without it these are rendering-correctness only.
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
  testWidgets('C02 — icon button renders real Cosmic glass', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 200, 160);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 200,
      height: 160,
      child: Center(
        child: NuIconButton(
          icon: Icons.volume_up,
          semanticLabel: 'Sound',
          onPressed: () {},
        ),
      ),
    ));
    await tester.pump();

    expect(find.byType(BackdropFilter), findsWidgets);
    await _capture(tester, key, 'C02_icon_button');
  });

  testWidgets('C02 — back button renders real Cosmic glass', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 200, 160);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 200,
      height: 160,
      child: Center(
        child: NuBackButton(onPressed: () {}),
      ),
    ));
    await tester.pump();

    expect(find.byType(BackdropFilter), findsWidgets);
    await _capture(tester, key, 'C02_back_button');
  });
}
