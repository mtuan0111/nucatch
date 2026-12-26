import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

import '../support/nu_test_l10n.dart';

/// Board-cell parity verification (`.plans/cosmic-theme-implementation/PLAN.md`,
/// 2026-11-13 revision): captures Cosmic-theme component states that
/// `design/refs/alternates/cosmic_board_v2.jpg` shows side by side but no
/// single app screenshot can (a button's default+pressed state, a keypad
/// key's default/pressed/disabled state, answer-input idle/correct/wrong,
/// and the Combat-Mode "advertising room" toast). Pass
/// `--dart-define=BOARD_SHOT_DIR=<abs host path>` to write PNGs there;
/// without it, these are plain rendering-correctness checks only.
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

/// The flutter_test surface defaults to 800x600 regardless of a pumped
/// widget's own declared size (the root gets tight constraints matching the
/// surface, so `Container(width:, height:)` is silently overridden) — set it
/// per-test so each capture is tightly framed like the reference board's
/// per-cell crops, not diluted by hundreds of px of surrounding background.
Future<void> _sizeSurface(WidgetTester tester, double w, double h) async {
  await tester.binding.setSurfaceSize(Size(w, h));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

void main() {
  testWidgets('C05 — primary button default + pressed', (tester) async {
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
    await _capture(tester, key, 'C05_default_pressed');
    await gesture.up();
    await tester.pump();
  });

  testWidgets('C16s — keypad key default / pressed / disabled', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 220);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 220,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              NuKey(kind: NuKeyKind.digit, label: '1', onPressed: () {}),
              NuKey(
                key: const Key('pressed-key'),
                kind: NuKeyKind.digit,
                label: '1',
                onPressed: () {},
              ),
              const NuKey(kind: NuKeyKind.digit, label: '1', dimmed: true),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              NuKey(kind: NuKeyKind.shuffle, onPressed: () {}),
              NuKey(kind: NuKeyKind.pause, onPressed: () {}),
            ],
          ),
        ],
      ),
    ));
    await tester.pump();

    final gesture = await tester
        .startGesture(tester.getCenter(find.byKey(const Key('pressed-key'))));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump(const Duration(milliseconds: 60));
    await _capture(tester, key, 'C16s_default_pressed_disabled');
    await gesture.up();
    await tester.pump();
  });

  testWidgets('C18 — answer input idle / correct / wrong', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 520, 160);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 520,
      height: 160,
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          NuAnswerInput(value: '5', status: NuAnswerStatus.idle),
          NuAnswerInput(value: '53', status: NuAnswerStatus.correct),
          NuAnswerInput(value: '48', status: NuAnswerStatus.wrong),
        ],
      ),
    ));
    await tester.pump();
    await _capture(tester, key, 'C18_idle_correct_wrong');
  });

  testWidgets('C25l — level-up reward (3 stars + points + combo)',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 260, 220);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 260,
      height: 220,
      child: const Center(
        child: NuReward(
          kind: NuRewardKind.levelUp,
          width: 220,
          points: '+20',
          combo: 3,
        ),
      ),
    ));
    await tester.pump();
    await _capture(tester, key, 'C25l_level_up');
  });

  testWidgets('C07-10 — link button + chips', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 1000, 260);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 1000,
      height: 260,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          NuLinkButton(
            label: 'Difficulty Setting',
            icon: Icons.track_changes,
            variant: NuLinkButtonVariant.pill,
            onPressed: () {},
          ),
          const SizedBox(height: 16),
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              NuChip(label: 'Best', value: '980', tone: NuChipTone.gold),
              SizedBox(width: 10),
              NuChip(label: 'LAST PLAYED', value: '5s', tone: NuChipTone.info),
              SizedBox(width: 10),
              NuChip(label: 'Your turn', tone: NuChipTone.success),
            ],
          ),
        ],
      ),
    ));
    await tester.pump();
    await _capture(tester, key, 'C07-10_link_chips');
  });

  testWidgets('C23-24 — room code + radar scan', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 460, 230);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 460,
      height: 230,
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          NuRoomCode(code: '4729'),
          NuScanIndicator(),
        ],
      ),
    ));
    await tester.pump();
    await _capture(tester, key, 'C23-24_room_code_radar');
  });

  testWidgets('C27-29 — toast + divider', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 360, 140);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 360,
      height: 140,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          NuToast(message: 'Advertising room! Waiting for opponent...'),
          SizedBox(height: 16),
          NuDivider(),
        ],
      ),
    ));
    await tester.pump();
    await _capture(tester, key, 'C27-29_toast_divider');
  });

  testWidgets('C20 — rank badges 1/2/3/medal', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 420, 220);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 420,
      height: 220,
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          NuRankBadge(kind: NuRankBadgeKind.one, width: 80),
          NuRankBadge(kind: NuRankBadgeKind.two, width: 80),
          NuRankBadge(kind: NuRankBadgeKind.three, width: 80),
        ],
      ),
    ));
    await tester.pump();
    await _capture(tester, key, 'C20_rank_badges');
  });

  testWidgets('C24 — radar', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 260, 260);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 260,
      height: 260,
      child: const Center(child: NuScanIndicator()),
    ));
    await tester.pump();
    await _capture(tester, key, 'C24_radar');
  });

  testWidgets('C17 — number ring disc brightness', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 260, 260);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 260,
      height: 260,
      child: const Center(
        child: NuNumberRing(value: '34', size: 220, progress: 0.7),
      ),
    ));
    await tester.pump();
    await _capture(tester, key, 'C17_number_ring');
  });

  testWidgets('C25w — win reward comet + trophy glyph', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 260, 260);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 260,
      height: 260,
      child: const Center(
        child: NuReward(kind: NuRewardKind.win, width: 220),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump();
    await _capture(tester, key, 'C25w_win_comet');
  });
}
