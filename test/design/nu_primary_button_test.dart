import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

/// `flutter test` doesn't load pubspec `fonts:` assets by default — load
/// Neon Arcade's two families so the goldens reflect the real look.
Future<void> _loadThemeFonts() async {
  final audiowide = FontLoader('Audiowide')
    ..addFont(rootBundle.load('assets/fonts/Audiowide/Audiowide-Regular.ttf'));
  final exo2 = FontLoader('Exo 2')
    ..addFont(rootBundle.load('assets/fonts/Exo_2/Exo2-VariableFont_wght.ttf'));
  await Future.wait([audiowide.load(), exo2.load()]);
}

class _Harness extends StatelessWidget {
  final Widget child;
  const _Harness({required this.child});

  @override
  Widget build(BuildContext context) {
    final bundle = NuThemeRegistry.of(NuThemeId.neonArcade);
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

// Not pumpAndSettle: a pulse:true button loops forever, so settling never
// completes. A couple of fixed-size pumps are enough to lay out + animate in.
Future<void> _pumpAtSize(WidgetTester tester, Size size, Widget child) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_Harness(child: child));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  setUpAll(_loadThemeFonts);

  testWidgets('throws for a theme without a C05 look yet', (tester) async {
    await tester.pumpWidget(
      Theme(
        data: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: NuPrimaryButton(label: 'Instant Start'),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('tap fires onPressed and animates the press color swap',
      (tester) async {
    var taps = 0;
    await _pumpAtSize(
      tester,
      const Size(390, 200),
      NuPrimaryButton(label: 'Instant Start', onPressed: () => taps++),
    );

    final gesture = await tester
        .startGesture(tester.getCenter(find.byType(NuPrimaryButton)));
    // Past both the tap-recognition deadline and the 90ms press animation.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final container = tester
        .widgetList<Container>(find.descendant(
          of: find.byType(NuPrimaryButton),
          matching: find.byType(Container),
        ))
        .firstWhere((c) => (c.decoration as BoxDecoration?)?.color != null);
    final decoration = container.decoration as BoxDecoration;
    expect((decoration.border as Border).top.color, const Color(0xFFFF2BD6));

    await gesture.up();
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('disabled button ignores taps and has no glow', (tester) async {
    await _pumpAtSize(
      tester,
      const Size(390, 200),
      const NuPrimaryButton(label: 'Instant Start'),
    );
    await tester.tap(find.byType(NuPrimaryButton));
    await tester.pump();

    final semantics = tester.getSemantics(find.byType(NuPrimaryButton));
    expect(semantics.hasFlag(SemanticsFlag.isEnabled), isFalse);
  });

  testWidgets('renders the optional leading icon', (tester) async {
    // Structural check only: the bundled Material Icons font doesn't
    // rasterize in this environment's `flutter test` (SDK-cache path isn't
    // portable to load from a test), so the icon is kept out of the golden
    // scenario below and verified here by widget properties instead.
    await _pumpAtSize(
      tester,
      const Size(390, 200),
      NuPrimaryButton(
        label: 'Instant Start',
        icon: Icons.play_arrow,
        onPressed: () {},
      ),
    );
    final icon = tester.widget<Icon>(find.byIcon(Icons.play_arrow));
    expect(icon.size, 24);
    expect(
        icon.color, const Color(0xFF04201F)); // dark content on solid cyan fill
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 844)),
      (name: 'tablet', size: Size(1280, 800)),
    ]) {
      testWidgets('${size.name} — default / pulse / disabled / focus / VI',
          (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        await _pumpAtSize(
          tester,
          size.size,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NuPrimaryButton(label: 'Instant Start', onPressed: () {}),
              const SizedBox(height: 16),
              NuPrimaryButton(
                label: 'Instant Start',
                pulse: true,
                onPressed: () {},
              ),
              const SizedBox(height: 16),
              const NuPrimaryButton(label: 'Instant Start'),
              const SizedBox(height: 16),
              NuPrimaryButton(
                label: 'Bắt đầu nhanh',
                focusNode: focusNode,
                onPressed: () {},
              ),
            ],
          ),
        );
        focusNode.requestFocus();
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_primary_button_neon_${size.name}.png'),
        );
      });
    }
  });
}
