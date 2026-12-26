import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

import '../support/nu_test_l10n.dart';

/// Christmas & New Year theme — widget-capture smoke tests
/// (`.plans/seasonal-holiday-themes/PLAN.md` AC-3). Not a pixel-diff against
/// `design/refs/xmas_*.png` (those are approximate screenshot crops, see
/// `design/refs/README.txt`) — proves every catalog widget actually renders
/// under this theme without throwing, and optionally captures a PNG for
/// manual visual review. Pass `--dart-define=BOARD_SHOT_DIR=<path>` to
/// capture.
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
  final bool withBackground;

  const _Harness({
    required this.child,
    required this.boundaryKey,
    required this.width,
    required this.height,
    this.withBackground = true,
  });

  @override
  Widget build(BuildContext context) {
    final bundle = NuThemeRegistry.of(NuThemeId.christmasNewYear);
    final content = withBackground
        ? NuBackground(child: Center(child: child))
        : Center(child: child);
    return withNuL10n(Directionality(
      textDirection: TextDirection.ltr,
      child: RepaintBoundary(
        key: boundaryKey,
        child: Theme(
          data: bundle.toThemeData(),
          child: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: SizedBox(
              width: width,
              height: height,
              child: content,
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
  test('theme is registered with the expected id', () {
    expect(NuThemeRegistry.isImplemented(NuThemeId.christmasNewYear), isTrue);
    final bundle = NuThemeRegistry.of(NuThemeId.christmasNewYear);
    expect(bundle.theme.id, NuThemeId.christmasNewYear);
    expect(bundle.theme.name, 'Christmas & New Year');
  });

  testWidgets('background renders (string-light garland + corner sprigs)',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 360, 640);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 360,
      height: 640,
      child: const Text('nuCatch'),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'xmas_background');
  });

  testWidgets('primary + secondary buttons render', (tester) async {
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
              label: 'INSTANT START', icon: Icons.play_arrow, onPressed: () {}),
          const SizedBox(height: 16),
          NuSecondaryButton(
              label: 'Settings', icon: Icons.settings, onPressed: () {}),
        ],
      ),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'xmas_buttons');
  });

  testWidgets('primary + secondary buttons render disabled (holly scallop)',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 340, 220);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 340,
      height: 220,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          NuPrimaryButton(label: 'INSTANT START', icon: Icons.play_arrow),
          SizedBox(height: 16),
          NuSecondaryButton(label: 'Settings', icon: Icons.settings),
        ],
      ),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('keypad renders', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 340, 420);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 340,
      height: 420,
      child: NuKeypad(onDigit: (_) {}, onFn: () {}, onAction: () {}),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'xmas_keypad');
  });

  testWidgets('number ring (countdown) renders', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 220, 220);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 220,
      height: 220,
      withBackground: false,
      child: const NuNumberRing(value: '34', progress: 0.6, size: 180),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'xmas_number_ring');
  });

  testWidgets('choice card renders', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 340, 160);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 340,
      height: 160,
      child: NuChoiceCard(
        variant: NuChoiceCardVariant.solo,
        title: 'Solo Mode',
        description: 'Play alone and challenge yourself',
        icon: Icons.person,
        onPressed: () {},
      ),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'xmas_choice_card');
  });

  testWidgets('HUD renders', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 340, 120);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 340,
      height: 120,
      withBackground: false,
      child: const NuHud(level: '3', score: '60'),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'xmas_hud');
  });

  testWidgets('dialog renders', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 360, 300);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 360,
      height: 300,
      child: NuDialog(
        title: 'Paused',
        message: 'Continue the game?',
        primaryLabel: 'Resume',
        onPrimary: () {},
        secondaryLabel: 'Quit',
        onSecondary: () {},
      ),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'xmas_dialog');
  });

  testWidgets('equation choices (Pick Right) render', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 340, 220);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 340,
      height: 220,
      child: NuEquationChoices(
        equations: const ['6 + 7', '5 + 8', '4 + 9'],
        onSelect: (_) {},
      ),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'xmas_equation_choices');
  });

  testWidgets('progress bar renders', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 300, 60);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 300,
      height: 60,
      withBackground: false,
      child: const NuProgressBar(progress: 0.6),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'xmas_progress_bar');
  });

  testWidgets('logo renders the real asset, not a substitute (R16)',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 240, 160);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 240,
      height: 160,
      withBackground: false,
      child: const NuLogo(),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(Image), findsWidgets);
    await _capture(tester, key, 'xmas_logo');
  });
}
