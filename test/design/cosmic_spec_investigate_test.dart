import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

import '../support/nu_test_l10n.dart';

/// Cosmic spec-compliance (`.plans/cosmic-spec-compliance/PLAN.md` step 9):
/// C11 (nu_tabs, resolved as the real owner of the board's "C11" cell,
/// not nu_toggle) and C19 (nu_stars' sparkle/orb shapes). nu_leader_row and
/// nu_radar's fixes are covered by cosmic_spec_leaderrow_check_test.dart /
/// cosmic_spec_radar_check_test.dart. Pass `--dart-define=BOARD_SHOT_DIR=path`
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
  testWidgets(
      'C11 — tabs render real Cosmic glass track + aurora selected fill',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 100);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 100,
      child: Center(
        child: NuTabs(
          items: const ['Day', 'Week', 'All'],
          selected: 1,
          onChanged: (_) {},
        ),
      ),
    ));
    await tester.pump();

    expect(find.byType(BackdropFilter), findsWidgets);
    await _capture(tester, key, 'C11_tabs');
  });

  testWidgets('C19 — stars render sparkle shape, hearts render glowing orbs',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 260, 140);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 260,
      height: 140,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          NuStars(count: 2, total: 3),
          SizedBox(height: 12),
          NuStars(count: 2, total: 3, shape: NuStarsShape.heart),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.auto_awesome), findsNWidgets(3));
    await _capture(tester, key, 'C19_stars_hearts');
  });
}
