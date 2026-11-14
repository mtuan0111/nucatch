import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

/// Cosmic spec-compliance (`.plans/cosmic-spec-compliance/PLAN.md` step 8):
/// C03/C10/C27/C29 — screen title/header, chip, toast, divider must render
/// real Cosmic surfaces. Pass `--dart-define=BOARD_SHOT_DIR=<path>` to
/// capture PNGs.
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
  testWidgets('C03 — screen title renders sparkle accent', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 360, 100);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 360,
      height: 100,
      child: const NuScreenTitle('Choose your', accentText: 'arena'),
    ));
    await tester.pump();

    expect(find.byIcon(Icons.auto_awesome), findsWidgets);
    await _capture(tester, key, 'C03_screen_title');
  });

  testWidgets('C02/C03 — screen header composes real Cosmic back button',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 360, 100);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 360,
      height: 100,
      child: NuScreenHeader(title: 'Settings', onBack: () {}),
    ));
    await tester.pump();

    expect(find.byType(BackdropFilter), findsWidgets);
    await _capture(tester, key, 'C02-03_screen_header');
  });

  testWidgets('C10 — chip renders real Cosmic glass + star icon',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 220, 100);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 220,
      height: 100,
      child: const Center(
        child: NuChip(label: 'Best', value: '980', tone: NuChipTone.gold),
      ),
    ));
    await tester.pump();

    expect(find.byType(BackdropFilter), findsWidgets);
    expect(find.byIcon(Icons.auto_awesome), findsOneWidget);
    await _capture(tester, key, 'C10_chip');
  });

  testWidgets('C27 — toast renders real Cosmic glass', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 100);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 100,
      child: const NuToast(message: 'Advertising room! Waiting...'),
    ));
    await tester.pump();

    expect(find.byType(BackdropFilter), findsWidgets);
    await _capture(tester, key, 'C27_toast');
  });

  testWidgets('C29 — divider renders faint star dots', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 40);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 40,
      child: const NuDivider(),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C29_divider');
  });
}
