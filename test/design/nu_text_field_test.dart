import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
      child: Localizations(
        locale: const Locale('en'),
        delegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        child: Directionality(
          textDirection: TextDirection.ltr,
          // `TextField`'s selection handles need an `Overlay` ancestor
          // (normally supplied by `MaterialApp`/`Navigator` in the real
          // app).
          child: Overlay(
            initialEntries: [
              OverlayEntry(
                builder: (context) => Container(
                  width: 390,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(gradient: bundle.theme.background),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void main() {
  testWidgets('throws for a theme without a C14 look yet', (tester) async {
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
          child: NuTextField(placeholder: 'Anonymous'),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('typed text reports via onChanged', (tester) async {
    String? typed;
    await tester.pumpWidget(_Harness(
      child: NuTextField(placeholder: 'Anonymous', onChanged: (v) => typed = v),
    ));
    await tester.enterText(find.byType(NuTextField), 'Player1');
    expect(typed, 'Player1');
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 300)),
      (name: 'tablet', size: Size(1280, 300)),
    ]) {
      testWidgets('${size.name} — placeholder / typed / disabled / VI',
          (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final typedController = TextEditingController(text: 'Player1');
        addTearDown(typedController.dispose);
        final viController = TextEditingController(text: 'Chế độ đối kháng');
        addTearDown(viController.dispose);

        await tester.pumpWidget(_Harness(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const NuTextField(placeholder: 'Anonymous'),
              const SizedBox(height: 12),
              NuTextField(controller: typedController),
              const SizedBox(height: 12),
              const NuTextField(placeholder: 'Anonymous', enabled: false),
              const SizedBox(height: 12),
              NuTextField(controller: viController),
            ],
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_text_field_teal_${size.name}.png'),
        );
      });
    }
  });
}
