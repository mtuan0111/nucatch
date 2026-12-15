import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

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

void main() {
  testWidgets('C20 — leader row ranks 1/2/3 under Cosmic', (tester) async {
    final key = GlobalKey();
    await tester.binding.setSurfaceSize(const Size(360, 420));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bundle = NuThemeRegistry.of(NuThemeId.cosmic);
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: RepaintBoundary(
        key: key,
        child: Theme(
          data: bundle.toThemeData(),
          child: Container(
            width: 360,
            height: 420,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(gradient: bundle.theme.background),
            child: const Column(
              children: [
                NuLeaderRow(
                    rank: 1,
                    player: 'Nova',
                    mode: 'Regular',
                    date: '2d',
                    score: '980'),
                SizedBox(height: 10),
                NuLeaderRow(
                    rank: 2,
                    player: 'Orion',
                    mode: 'Regular',
                    date: '3d',
                    score: '860'),
                SizedBox(height: 10),
                NuLeaderRow(
                    rank: 3,
                    player: 'Lyra',
                    mode: 'Regular',
                    date: '4d',
                    score: '790'),
              ],
            ),
          ),
        ),
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C20_leader_row');
  });
}
