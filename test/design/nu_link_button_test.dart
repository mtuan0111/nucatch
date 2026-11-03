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
  testWidgets('throws for a theme without a C07 look yet', (tester) async {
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
          child: NuLinkButton(label: 'Difficulty Setting'),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('tap fires onPressed', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_Harness(
      child: NuLinkButton(label: 'Main Menu', onPressed: () => taps++),
    ));
    await tester.tap(find.byType(NuLinkButton));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('disabled button ignores taps', (tester) async {
    await tester
        .pumpWidget(const _Harness(child: NuLinkButton(label: 'Main Menu')));
    final semantics = tester.getSemantics(find.byType(NuLinkButton));
    expect(semantics.hasFlag(SemanticsFlag.isEnabled), isFalse);
  });

  testWidgets('pill variant tap fires onPressed', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_Harness(
      child: NuLinkButton(
        label: 'Create Room',
        variant: NuLinkButtonVariant.pill,
        onPressed: () => taps++,
      ),
    ));
    await tester.tap(find.byType(NuLinkButton));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('pill variant disabled has no onPressed', (tester) async {
    await tester.pumpWidget(const _Harness(
      child: NuLinkButton(
        label: 'Create Room',
        variant: NuLinkButtonVariant.pill,
      ),
    ));
    final semantics = tester.getSemantics(find.byType(NuLinkButton));
    expect(semantics.hasFlag(SemanticsFlag.isEnabled), isFalse);
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 844)),
      (name: 'tablet', size: Size(1280, 800)),
    ]) {
      testWidgets('${size.name} — default / icon / disabled / VI',
          (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_Harness(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NuLinkButton(label: 'Difficulty Setting', onPressed: () {}),
              const SizedBox(height: 12),
              NuLinkButton(
                  label: 'Check for Updates',
                  icon: Icons.refresh,
                  onPressed: () {}),
              const SizedBox(height: 12),
              const NuLinkButton(label: 'Main Menu'),
              const SizedBox(height: 12),
              NuLinkButton(label: 'Chế độ đối kháng', onPressed: () {}),
              const SizedBox(height: 12),
              NuLinkButton(
                label: 'Create Room',
                icon: Icons.add_circle_outline,
                variant: NuLinkButtonVariant.pill,
                onPressed: () {},
              ),
              const SizedBox(height: 12),
              const NuLinkButton(
                label: 'Join Room',
                variant: NuLinkButtonVariant.pill,
              ),
            ],
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_link_button_teal_${size.name}.png'),
        );
      });
    }
  });
}
