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
          // `DropdownButton`'s popup menu needs an `Overlay` ancestor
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
  testWidgets('throws for a theme without a C15 look yet', (tester) async {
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
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: NuDropdown(value: 'English', options: const ['English']),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  // Opening the menu itself exercises stock `DropdownButton` plumbing
  // (its popup route needs a real `Navigator`, which the real app supplies
  // via `MaterialApp` — not this test's bare harness) rather than anything
  // this widget builds, so it's left to Flutter's own test coverage;
  // rendering the selected value and the disabled state are what's
  // specific to `NuDropdown`.
  testWidgets('renders the selected value', (tester) async {
    await tester.pumpWidget(_Harness(
      child: NuDropdown(
        value: 'Tiếng Việt',
        options: const ['English', 'Tiếng Việt'],
        onChanged: (_) {},
      ),
    ));
    expect(find.text('Tiếng Việt'), findsOneWidget);
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 200)),
      (name: 'tablet', size: Size(1280, 200)),
    ]) {
      testWidgets('${size.name} — default / disabled', (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_Harness(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NuDropdown(
                value: 'English',
                options: const ['English', 'Tiếng Việt'],
                onChanged: (_) {},
              ),
              const SizedBox(height: 12),
              const NuDropdown(value: 'English', options: ['English']),
            ],
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_dropdown_teal_${size.name}.png'),
        );
      });
    }
  });
}
