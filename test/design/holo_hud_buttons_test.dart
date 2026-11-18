import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/design/theme/themes/holo_hud.dart';

/// Holo HUD visual-parity evidence (theme-parity/holo-hud worktree): C02
/// (back button), C05 (primary button + brackets), C06 (secondary button),
/// C07 (link button), C10 (chips). `NuThemeRegistry` isn't wired for
/// `NuThemeId.holoHud` yet (orchestrator wires it later), so this harness
/// builds the `NuThemeBundle` directly from `holoHudTheme`/`holoHudMotion`
/// instead of going through the registry — same bypass every other
/// unregistered-theme investigate test in this directory would need.
/// Pass `--dart-define=SHOT_DIR=path` to capture PNGs.
const _outDir = String.fromEnvironment('SHOT_DIR', defaultValue: '');

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  if (_outDir.isEmpty) return;
  final boundary =
      key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 2.0));
  final bytes = await tester
      .runAsync(() => image!.toByteData(format: ui.ImageByteFormat.png));
  Directory(_outDir).createSync(recursive: true);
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
    final bundle = NuThemeBundle(holoHudTheme, holoHudMotion);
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
  testWidgets('C02 — back button renders chamfered square, cyan border',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 120, 120);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 120,
      height: 120,
      child: Center(child: NuBackButton(onPressed: () {})),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.chevron_left), findsOneWidget);
    await _capture(tester, key, 'C02_back_button');
  });

  testWidgets('C05 — primary button renders chamfer + brackets + glow',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 140);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 140,
      child: Center(
        child: NuPrimaryButton(
          label: 'Instant Start',
          icon: Icons.play_arrow,
          onPressed: () {},
          pulse: true,
        ),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.text('INSTANT START'), findsOneWidget);
    await _capture(tester, key, 'C05_primary_button');
  });

  testWidgets('C06 — secondary button renders flat chamfer, no brackets',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 100);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 100,
      child: Center(
        child: NuSecondaryButton(
          label: 'Top Score',
          icon: Icons.emoji_events,
          onPressed: () {},
        ),
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C06_secondary_button');
  });

  testWidgets('C07 — link button renders trailing chevron, cyan',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 260, 60);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 260,
      height: 60,
      child: Center(
        child: NuLinkButton(label: 'Difficulty Setting', onPressed: () {}),
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('›'), findsOneWidget);
    await _capture(tester, key, 'C07_link_button');
  });

  testWidgets('C10 — chip tones render neutral/primary/gold/danger-mapped',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 220, 200);
    // NuChip self-expands to fill its parent's bounded width (rule R15 —
    // same as every other theme's build); a `Column` (unbounded width per
    // child, like the Row every real caller uses) hugs each chip's content
    // instead, unlike `Wrap` (bounded per-child width) which would stretch
    // each chip full-width and overflow this box.
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 220,
      height: 200,
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NuChip(label: 'Best', value: '980', tone: NuChipTone.primary),
          SizedBox(height: 10),
          NuChip(label: 'Last Played', tone: NuChipTone.neutral),
          SizedBox(height: 10),
          NuChip(label: '5s', tone: NuChipTone.gold),
          SizedBox(height: 10),
          NuChip(label: 'Your Turn', tone: NuChipTone.success),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C10_chips');
  });
}
