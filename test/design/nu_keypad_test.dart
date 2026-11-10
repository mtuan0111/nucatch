import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

class _Harness extends StatelessWidget {
  final Widget child;
  const _Harness({required this.child});

  @override
  Widget build(BuildContext context) {
    final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
    return Theme(
      data: bundle.toThemeData(),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Container(
          width: 390,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(gradient: bundle.theme.background),
          child: child,
        ),
      ),
    );
  }
}

void main() {
  testWidgets('throws for a theme without a C16 look yet', (tester) async {
    final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
    final data = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.transparent,
      extensions: [bundle.theme.copyWith(id: NuThemeId.clayToy), bundle.motion],
    );
    await tester.pumpWidget(
      Theme(
        data: data,
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: NuKey(kind: NuKeyKind.digit, label: '5'),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('digit tap reports the tapped digit as an int', (tester) async {
    int? tapped;
    await tester.pumpWidget(_Harness(
      child: NuKeypad(onDigit: (d) => tapped = d),
    ));
    await tester.tap(find.text('7'));
    await tester.pump();
    expect(tapped, 7);
  });

  testWidgets('fn and action fire their own callbacks', (tester) async {
    var fnTaps = 0, actionTaps = 0;
    await tester.pumpWidget(_Harness(
      child: NuKeypad(onFn: () => fnTaps++, onAction: () => actionTaps++),
    ));
    await tester.tap(find.byIcon(Icons.shuffle)); // default fn
    await tester.tap(find.byIcon(Icons.pause)); // default action
    await tester.pump();
    expect(fnTaps, 1);
    expect(actionTaps, 1);
  });

  testWidgets('fn: menu and action: submit swap icons', (tester) async {
    await tester.pumpWidget(_Harness(
      child: NuKeypad(fn: NuKeypadFn.menu, action: NuKeypadAction.submit),
    ));
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.byIcon(Icons.shuffle), findsNothing);
    expect(find.byIcon(Icons.pause), findsNothing);
  });

  testWidgets(
      'left/right split keeps grid row order, duplicating the shared middle column',
      (tester) async {
    await tester.pumpWidget(_Harness(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          NuKeypad(layout: NuKeypadLayout.left),
          SizedBox(width: 24),
          NuKeypad(layout: NuKeypadLayout.right),
        ],
      ),
    ));
    // 1/4/7 (left only) and 3/6/9 (right only) appear once each.
    for (final d in ['1', '4', '7', '3', '6', '9']) {
      expect(find.text(d), findsOneWidget);
    }
    // 2/5/8/0 sit in the shared middle column, so both halves render one.
    for (final d in ['2', '5', '8', '0']) {
      expect(find.text(d), findsNWidgets(2));
    }
    expect(find.byIcon(Icons.shuffle), findsOneWidget); // left's fn
    expect(find.byIcon(Icons.pause), findsOneWidget); // right's action
  });

  testWidgets('dimmed keypad ignores taps', (tester) async {
    int? tapped;
    await tester.pumpWidget(_Harness(
      child: NuKeypad(dimmed: true, onDigit: (d) => tapped = d),
    ));
    final semantics = tester.getSemantics(find.text('7'));
    expect(semantics.hasFlag(SemanticsFlag.isEnabled), isFalse);
    expect(tapped, isNull);
  });

  testWidgets('a key without a callback draws no shadow', (tester) async {
    await tester.pumpWidget(
      const _Harness(child: NuKey(kind: NuKeyKind.digit, label: '5')),
    );
    final container = tester
        .widgetList<Container>(find.descendant(
          of: find.byType(NuKey),
          matching: find.byType(Container),
        ))
        .first;
    final decoration = container.decoration as BoxDecoration;
    expect(decoration.boxShadow, isEmpty);
  });

  group('goldens', () {
    for (final size in [
      // 430 wide (not 390): the left+right clusters sit side by side here,
      // and the phone keys are now 76 (refs) — 2×(2×76+12)+24 = 352 > 342.
      (name: 'phone', size: Size(430, 1240)),
      (name: 'tablet', size: Size(1280, 1120)),
    ]) {
      testWidgets('${size.name} — grid / clusters / dimmed', (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_Harness(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NuKeypad(onDigit: (_) {}, onFn: () {}, onAction: () {}),
              const SizedBox(height: 24),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  NuKeypad(
                    layout: NuKeypadLayout.left,
                    fn: NuKeypadFn.menu,
                    onDigit: (_) {},
                    onFn: () {},
                  ),
                  const SizedBox(width: 24),
                  NuKeypad(
                    layout: NuKeypadLayout.right,
                    action: NuKeypadAction.submit,
                    onDigit: (_) {},
                    onAction: () {},
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const NuKeypad(dimmed: true),
            ],
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_keypad_teal_${size.name}.png'),
        );
      });
    }
  });
}
