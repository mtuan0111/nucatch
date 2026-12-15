import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';
import 'package:nucatch/design/nu_design.dart';

/// Cosmic spec-compliance (`.plans/cosmic-spec-compliance/PLAN.md` step 6):
/// C08/C09/C26 — glass panel, generic panel, dialog, and the remaining
/// nu_choice_card variant must render real frosted-glass (BackdropFilter)
/// Cosmic surfaces. Pass `--dart-define=BOARD_SHOT_DIR=<path>` to capture
/// PNGs for visual review.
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
  testWidgets('C09 — glass panel renders real Cosmic glass', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 200);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 200,
      child: const NuGlassPanel(
        child: Text('Panel content', style: TextStyle(color: Colors.white)),
      ),
    ));
    await tester.pump();

    expect(find.byType(BackdropFilter), findsWidgets);
    await _capture(tester, key, 'C09_glass_panel');
  });

  testWidgets('C09 — generic panel renders real Cosmic glass', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 200);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 200,
      child: NuPanel(
        icon: Icons.info,
        label: 'About',
        child:
            const Text('Panel content', style: TextStyle(color: Colors.white)),
      ),
    ));
    await tester.pump();

    expect(find.byType(LiquidGlassLens), findsWidgets);
    await _capture(tester, key, 'C09_panel');
  });

  testWidgets('C26 — dialog renders real Cosmic glass', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 420, 420);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 420,
      height: 420,
      child: NuDialog(
        title: 'Paused',
        primaryLabel: 'Resume',
        onPrimary: () {},
        secondaryLabel: 'Main Menu',
        onSecondary: () {},
      ),
    ));
    await tester.pump();

    expect(find.byType(BackdropFilter), findsWidgets);
    await _capture(tester, key, 'C26_dialog');
  });

  testWidgets('C08 — choice card joinRoom variant renders real Cosmic glass',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 160);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 160,
      child: NuChoiceCard(
        variant: NuChoiceCardVariant.joinRoom,
        icon: Icons.login,
        title: 'Join Room',
        onPressed: () {},
      ),
    ));
    await tester.pump();

    expect(find.byType(BackdropFilter), findsWidgets);
    await _capture(tester, key, 'C08_choice_card_joinroom');
  });
}
