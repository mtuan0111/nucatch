import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/design/theme/themes/holo_hud.dart';

import '../support/nu_test_l10n.dart';

/// Holo HUD gameplay-surface evidence: C08 (choice/difficulty cards), C16
/// (keypad keys), C17 (number ring / segmented gauge), C18 (answer input),
/// C19 (HUD readouts). See `holo_hud_buttons_test.dart` for why the harness
/// bypasses `NuThemeRegistry`.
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
  testWidgets('C08 — mode cards render hex icon badge + accent border',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 340, 240);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 340,
      height: 240,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NuChoiceCard(
            variant: NuChoiceCardVariant.solo,
            icon: Icons.person,
            title: 'Solo Mode',
            description: 'Play alone',
            index: 1,
            onPressed: () {},
          ),
          const SizedBox(height: 12),
          NuChoiceCard(
            variant: NuChoiceCardVariant.combat,
            icon: Icons.bolt,
            title: 'Combat Mode',
            description: 'Play with another player',
            index: 2,
            onPressed: () {},
          ),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('MODE 01'), findsOneWidget);
    await _capture(tester, key, 'C08_mode_cards');
  });

  testWidgets('C08 — difficulty tiles render accent text + 3 dots',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 340, 140);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 340,
      height: 140,
      child: Row(
        children: [
          Expanded(
            child: NuChoiceCard(
              variant: NuChoiceCardVariant.easy,
              title: 'Easy',
              onPressed: () {},
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: NuChoiceCard(
              variant: NuChoiceCardVariant.hard,
              title: 'Hard',
              onPressed: () {},
            ),
          ),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C08_difficulty_tiles');
  });

  testWidgets('C16 — keypad keys render chamfer, digit/submit/fn states',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 300, 420);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 300,
      height: 420,
      child: Center(
        child: NuKeypad(
          onDigit: (_) {},
          onFn: () {},
          onAction: () {},
        ),
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('1'), findsOneWidget);
    expect(find.byIcon(Icons.shuffle), findsOneWidget);
    await _capture(tester, key, 'C16_keypad');
  });

  testWidgets('C17 — number ring renders segmented gauge + Orbitron digits',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 260, 260);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 260,
      height: 260,
      child: const Center(
        child: NuNumberRing(value: '34', progress: 0.7, size: 220),
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C17_number_ring');
  });

  testWidgets('C18 — answer input idle/correct/wrong states render',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 520, 160);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 520,
      height: 160,
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          NuAnswerInput(value: '5'),
          NuAnswerInput(value: '53', status: NuAnswerStatus.correct),
          NuAnswerInput(value: '48', status: NuAnswerStatus.wrong),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.cancel), findsOneWidget);
    await _capture(tester, key, 'C18_answer_input');
  });

  testWidgets('C19 — HUD renders level/score pills + seg meter + pips',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 340, 140);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 340,
      height: 140,
      child: const NuHud(
        level: '3-1',
        score: '60',
        progress: 0.7,
        stars: 2,
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('60'), findsOneWidget);
    await _capture(tester, key, 'C19_hud');
  });

  testWidgets('equation choices (Pick Right) render chamfer panels',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 260);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 260,
      child: NuEquationChoices(
        equations: const ['12', '15', '18'],
        correctIndex: 1,
        onSelect: (_) {},
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'equation_choices');
  });
}
