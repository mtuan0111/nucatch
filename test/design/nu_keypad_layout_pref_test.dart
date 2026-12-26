import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/design/widgets/nu_keypad.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/nu_test_l10n.dart';

Widget _wrap(Widget child) => withNuL10n(Theme(
      data: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(400, 800)),
          child: Center(child: child),
        ),
      ),
    ));

/// Digit labels by vertical position (top to bottom), left to right.
List<String> _order(WidgetTester tester) {
  final digits = [
    for (final d in '0123456789'.split(''))
      for (final e in find.text(d).evaluate())
        (d, tester.getTopLeft(find.byWidget(e.widget)))
  ]..sort((a, b) {
      final dy = a.$2.dy.compareTo(b.$2.dy);
      return dy != 0 ? dy : a.$2.dx.compareTo(b.$2.dx);
    });
  return digits.map((e) => e.$1).toList();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    NuKeypadPrefs.digitOrder.value = NuKeypadDigitOrder.phone;
    NuKeypadPrefs.mirrored.value = false;
  });

  testWidgets('default is the phone order 1-2-3 on top', (tester) async {
    await tester.pumpWidget(_wrap(const NuKeypad()));
    expect(_order(tester).join(), '1234567890');
  });

  testWidgets('calculator order puts 7-8-9 on top, keys still send themselves',
      (tester) async {
    NuKeypadPrefs.digitOrder.value = NuKeypadDigitOrder.calculator;
    int? tapped;
    await tester.pumpWidget(_wrap(NuKeypad(onDigit: (d) => tapped = d)));
    expect(_order(tester).join(), '7894561230');
    await tester.tap(find.text('7'));
    expect(tapped, 7);
  });

  testWidgets('mirrored swaps shuffle and pause but keeps callbacks',
      (tester) async {
    var fn = 0, action = 0;
    await tester.pumpWidget(_wrap(NuKeypad(
      mirrored: true,
      onFn: () => fn++,
      onAction: () => action++,
    )));
    await tester.tap(find.byIcon(Icons.shuffle));
    await tester.tap(find.byIcon(Icons.pause));
    expect((fn, action), (1, 1));
    // Shuffle is now bottom-right of pause.
    expect(
      tester.getCenter(find.byIcon(Icons.shuffle)).dx,
      greaterThan(tester.getCenter(find.byIcon(Icons.pause)).dx),
    );
  });

  testWidgets('split clusters follow the order and the swap', (tester) async {
    await tester.pumpWidget(_wrap(const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        NuKeypad(
            layout: NuKeypadLayout.left,
            digitOrder: NuKeypadDigitOrder.calculator,
            mirrored: true),
        NuKeypad(
            layout: NuKeypadLayout.right,
            digitOrder: NuKeypadDigitOrder.calculator,
            mirrored: true),
      ],
    )));
    // Mirrored: pause on the left cluster, shuffle on the right.
    expect(
      tester.getCenter(find.byIcon(Icons.pause)).dx,
      lessThan(tester.getCenter(find.byIcon(Icons.shuffle)).dx),
    );
    expect(find.text('9'), findsOneWidget);
  });

  test('prefs persist and reload', () async {
    await NuKeypadPrefs.setDigitOrder(NuKeypadDigitOrder.calculator);
    await NuKeypadPrefs.setMirrored(true);
    NuKeypadPrefs.digitOrder.value = NuKeypadDigitOrder.phone;
    NuKeypadPrefs.mirrored.value = false;
    NuKeypadPrefs.load(await SharedPreferences.getInstance());
    expect(NuKeypadPrefs.digitOrder.value, NuKeypadDigitOrder.calculator);
    expect(NuKeypadPrefs.mirrored.value, isTrue);
  });
}
