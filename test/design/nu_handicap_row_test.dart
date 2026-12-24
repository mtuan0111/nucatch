import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

void main() {
  testWidgets('chips report the tapped option', (tester) async {
    int? picked;
    await tester.pumpWidget(MaterialApp(
      theme: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
      home: Scaffold(
        body: NuHandicapBlock(
          title: 'Handicap',
          rows: [
            NuHandicapRow(
              playerLabel: 'Player 1',
              optionLabels: const ['None', '+5 s', '+10 s'],
              selected: 0,
              onSelected: (i) => picked = i,
            ),
          ],
        ),
      ),
    ));
    expect(find.text('Player 1'), findsOneWidget);
    await tester.tap(find.text('+10 s'));
    expect(picked, 2);
  });
}
