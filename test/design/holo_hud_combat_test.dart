import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/design/theme/themes/holo_hud.dart';

import '../support/nu_test_l10n.dart';

/// Holo HUD combat/lobby/ranking evidence: C20 (rank badge + leader row),
/// C21-22 (player panels + VS mark), C23-24 (room code tile + scan
/// indicator), C25 (reward). See `holo_hud_buttons_test.dart` for why the
/// harness bypasses `NuThemeRegistry`.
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
              padding: const EdgeInsets.all(16),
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
  testWidgets('C20 — rank badges render tall hex, #1 white-gold',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 260, 120);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 260,
      height: 120,
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          NuRankBadge(kind: NuRankBadgeKind.one, width: 48),
          NuRankBadge(kind: NuRankBadgeKind.two, width: 48),
          NuRankBadge(kind: NuRankBadgeKind.three, width: 48),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C20_rank_badges');
  });

  testWidgets('C20 — leader row renders flat strip, rank 4 as bare text',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 340, 70);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 340,
      height: 70,
      child: const NuLeaderRow(
        rank: 4,
        player: 'SumSprinter',
        mode: 'Regular',
        date: '',
        score: '806',
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('SumSprinter'), findsOneWidget);
    await _capture(tester, key, 'C20_leader_row');
  });

  testWidgets('C21-22 — player panels + VS mark render cyan/amber frames',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 400, 180);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 400,
      height: 180,
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: NuPlayerPanel(
              side: NuPlayerSide.you,
              label: 'You',
              score: '6',
              stars: 2,
              active: true,
            ),
          ),
          SizedBox(width: 8),
          NuVsMark(size: 52),
          SizedBox(width: 8),
          Expanded(
            child: NuPlayerPanel(
              side: NuPlayerSide.opponent,
              label: 'Opponent',
              score: '4',
              stars: 1,
            ),
          ),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('VS'), findsOneWidget);
    expect(find.text('ACTIVE'), findsOneWidget);
    await _capture(tester, key, 'C21_22_duel');
  });

  testWidgets('C23-24 — room code tiles + scan indicator render',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 360);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 360,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              NuRoomCodeTile(digit: '4'),
              SizedBox(width: 8),
              NuRoomCodeTile(digit: '7'),
              SizedBox(width: 8),
              NuRoomCodeTile(digit: '2'),
              SizedBox(width: 8),
              NuRoomCodeTile(digit: '9'),
            ],
          ),
          NuScanIndicator(),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C23_24_lobby');
  });

  testWidgets('C25 — reward renders cyan trophy + projector beam',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 260, 220);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 260,
      height: 220,
      child: const Center(child: NuReward(width: 180)),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.emoji_events), findsOneWidget);
    await _capture(tester, key, 'C25_reward');
  });

  testWidgets('C25 — levelUp reward renders trophy + points + combo pill',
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
          width: 180,
          points: '+20',
          combo: 3,
        ),
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('COMBO'), findsOneWidget);
    await _capture(tester, key, 'C25_reward_levelup');
  });
}
