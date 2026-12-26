import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

import '../support/nu_test_l10n.dart';

/// Teal Glow registry-parity audit evidence — renders the catalog
/// components touched while auditing `lib/design/theme/themes/teal_glow.dart`
/// and the `case NuThemeId.tealGlow:` arms in `lib/design/widgets/*.dart`
/// against `design/refs/html/teal_registry.html` /
/// `design/refs/html/teal_screens_*.html` (this pass's authoritative visual
/// reference — see the corrections cited in each widget's own comments).
/// Pass `--dart-define=BOARD_SHOT_DIR=path` to capture PNGs, same convention
/// as `test/design/cosmic_spec_investigate_test.dart`.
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
    final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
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
  testWidgets('C02 — back button renders a rounded square, not a circle',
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
    await _capture(tester, key, 'C02_back_button');
  });

  testWidgets('C08 — combat/createRoom choice card renders white text',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 340, 140);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 340,
      height: 140,
      child: NuChoiceCard(
        variant: NuChoiceCardVariant.combat,
        icon: Icons.bolt,
        title: 'Combat Mode',
        description: 'Play via Bluetooth, take turns',
        onPressed: () {},
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C08_choice_card_combat');
  });

  testWidgets('C16 — keypad submit key renders the lime gradient',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 200, 200);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 200,
      height: 200,
      child: const Center(
        child: NuKey(kind: NuKeyKind.submit, label: '='),
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C16_key_submit');
  });

  testWidgets('C17 — number ring renders the countdown digit', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 220, 220);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 220,
      height: 220,
      child: const Center(
        child: NuNumberRing(value: '34', progress: 0.62, size: 180),
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C17_number_ring');
  });

  testWidgets('C18 — answer input renders idle/correct/wrong states',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 560, 160);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 560,
      height: 160,
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          NuAnswerInput(value: '47'),
          NuAnswerInput(value: '478', status: NuAnswerStatus.correct),
          NuAnswerInput(value: '47', status: NuAnswerStatus.wrong),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C18_answer_input');
  });

  testWidgets('C20 — rank badges render gold/blue/mint shields',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 260, 100);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 260,
      height: 100,
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          NuRankBadge(kind: NuRankBadgeKind.one, width: 60),
          NuRankBadge(kind: NuRankBadgeKind.two, width: 52),
          NuRankBadge(kind: NuRankBadgeKind.three, width: 52),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C20_rank_badges');
  });

  testWidgets('C21 — player panels render flat primary/tertiary washes',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 340, 170);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 340,
      height: 170,
      child: const Row(
        children: [
          Expanded(
            child: NuPlayerPanel(
              side: NuPlayerSide.you,
              label: 'You',
              score: '60',
              stars: 2,
              active: true,
              height: 150,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: NuPlayerPanel(
              side: NuPlayerSide.opponent,
              label: 'Opponent',
              score: '45',
              stars: 1,
              height: 150,
            ),
          ),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C21_player_panels');
  });

  testWidgets('C23 — room code tile renders the dark plum/pink fill',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 120, 120);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 120,
      height: 120,
      child: const Center(child: NuRoomCodeTile(digit: '7')),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C23_room_code_tile');
  });

  testWidgets('C27 — toast renders the bright mint bar with dark text',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 80);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 80,
      child: const Align(
        alignment: Alignment.bottomCenter,
        child: NuToast(message: 'Advertising room! Waiting for opponent…'),
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C27_toast');
  });
}
