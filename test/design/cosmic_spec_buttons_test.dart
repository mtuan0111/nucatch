import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

/// Cosmic spec-compliance (`.plans/cosmic-spec-compliance/PLAN.md` step 4):
/// C05/C06/C07 — primary/secondary/link buttons must render real
/// frosted-glass (BackdropFilter) + aurora-border Cosmic surfaces. Pass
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
  testWidgets('C05 — primary button renders real Cosmic glass', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 340, 220);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 340,
      height: 220,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          NuPrimaryButton(
            label: 'INSTANT START',
            icon: Icons.play_arrow,
            onPressed: () {},
          ),
          const SizedBox(height: 32),
          NuPrimaryButton(
            key: const Key('pressed-target'),
            label: 'INSTANT START',
            icon: Icons.play_arrow,
            onPressed: () {},
          ),
        ],
      ),
    ));
    await tester.pump();

    final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('pressed-target'))));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.byType(BackdropFilter), findsWidgets);
    await _capture(tester, key, 'C05_default_pressed');
    await gesture.up();
    await tester.pump();
  });

  testWidgets('C06 — secondary button renders real Cosmic glass',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 300, 140);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 300,
      height: 140,
      child: Center(
        child: NuSecondaryButton(
          label: 'Settings',
          icon: Icons.settings,
          onPressed: () {},
        ),
      ),
    ));
    await tester.pump();

    expect(find.byType(BackdropFilter), findsWidgets);
    await _capture(tester, key, 'C06_secondary');
  });

  testWidgets('C07 — link button text + pill variants render', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 360, 220);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 360,
      height: 220,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          NuLinkButton(label: 'Difficulty Setting', onPressed: () {}),
          const SizedBox(height: 16),
          NuLinkButton(
            label: 'Difficulty Setting',
            icon: Icons.track_changes,
            variant: NuLinkButtonVariant.pill,
            onPressed: () {},
          ),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(BackdropFilter), findsWidgets);
    await _capture(tester, key, 'C07_link');
  });
}
