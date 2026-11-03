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
  testWidgets('throws for a theme without a C06 look yet', (tester) async {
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
          child: NuSecondaryButton(label: 'Start'),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('tap fires onPressed', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_Harness(
      child: NuSecondaryButton(label: 'Start', onPressed: () => taps++),
    ));
    await tester.tap(find.byType(NuSecondaryButton));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('disabled button ignores taps', (tester) async {
    await tester.pumpWidget(
      const _Harness(child: NuSecondaryButton(label: 'Start')),
    );
    await tester.tap(find.byType(NuSecondaryButton));
    await tester.pump();
    final semantics = tester.getSemantics(find.byType(NuSecondaryButton));
    expect(semantics.hasFlag(SemanticsFlag.isEnabled), isFalse);
  });

  testWidgets('caps: false keeps the label as typed', (tester) async {
    await tester.pumpWidget(_Harness(
      child: NuSecondaryButton(
        label: 'Start now',
        caps: false,
        onPressed: () {},
      ),
    ));
    expect(find.text('Start now'), findsOneWidget);
    expect(find.text('START NOW'), findsNothing);
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 844)),
      (name: 'tablet', size: Size(1280, 800)),
    ]) {
      testWidgets('${size.name} — default / icon size / disabled / VI',
          (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_Harness(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NuSecondaryButton(
                  label: 'Start', icon: Icons.play_arrow, onPressed: () {}),
              const SizedBox(height: 10),
              NuSecondaryButton(
                label: 'Top Score',
                icon: Icons.emoji_events,
                iconSize: 24,
                onPressed: () {},
              ),
              const SizedBox(height: 10),
              const NuSecondaryButton(label: 'Settings', icon: Icons.settings),
              const SizedBox(height: 10),
              NuSecondaryButton(
                  label: 'Bắt đầu', icon: Icons.play_arrow, onPressed: () {}),
            ],
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile(
              'goldens/nu_secondary_button_teal_${size.name}.png'),
        );
      });
    }
  });
}
