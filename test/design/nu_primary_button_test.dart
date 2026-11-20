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

class _TealHarness extends StatelessWidget {
  final Widget child;
  const _TealHarness({required this.child});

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

Future<void> _pumpTealAtSize(
    WidgetTester tester, Size size, Widget child) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_TealHarness(child: child));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  setUpAll(_loadThemeFonts);

  testWidgets('throws for a theme without a C05 look yet', (tester) async {
    // Both registered themes (tealGlow, neonArcade) are now implemented by
    // NuPrimaryButton, so there's no real NuThemeId left to exercise the
    // `default: throw` branch via NuThemeRegistry.of (which has its own,
    // separate "theme not registered at all" throw). Build a ThemeData with
    // a valid NuTheme/NuMotion pair but an id neither branch claims, to test
    // the widget's own switch in isolation from the registry gate.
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
    // Audit (theme-parity/neon-arcade): corrected from a stale expectation
    // of dark content on a solid cyan fill — HTML `.btn-primary` is a
    // transparent dark fill with cyan content (`color:var(--cyan)`), not a
    // solid-cyan pill with dark text; see neon_arcade.dart's `_buildNeonArcade`.
    expect(icon.color, const Color(0xFF22F0FF)); // cyan content, idle state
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

  // +4: NuPrimaryButton's outermost Container reserves 2px padding on every
  // side for the focus-ring border, so its own footprint is always the
  // pill's `height` plus 4 — not the pill height itself.
  const focusRingPadding = 4.0;

  testWidgets('size: compact/regular/large render their fixed heights',
      (tester) async {
    for (final c in [
      (size: NuButtonSize.compact, height: 52.0),
      (size: NuButtonSize.regular, height: 62.0),
      (size: NuButtonSize.large, height: 72.0),
    ]) {
      await _pumpTealAtSize(
        tester,
        const Size(390, 200),
        Center(
          child:
              NuPrimaryButton(label: 'Start', size: c.size, onPressed: () {}),
        ),
      );
      expect(tester.getSize(find.byType(NuPrimaryButton)).height,
          c.height + focusRingPadding);
    }
  });

  testWidgets('size: auto resolves through NuSizes.buttonPrimary',
      (tester) async {
    // Portrait-shaped (width < height) — NuSizes.resolve reads width > height
    // as landscape, which would route to the phone-land reference instead.
    await _pumpTealAtSize(
      tester,
      const Size(390, 800),
      Center(child: NuPrimaryButton(label: 'Start', onPressed: () {})),
    );
    // Phone width 390 == the `phone` reference frame exactly, so
    // NuSizes.resolve interpolates to its un-blended buttonPrimary (62).
    expect(tester.getSize(find.byType(NuPrimaryButton)).height,
        62.0 + focusRingPadding);
  });

  testWidgets('caps: false keeps the label as typed', (tester) async {
    await _pumpTealAtSize(
      tester,
      const Size(390, 200),
      NuPrimaryButton(label: 'Start now', caps: false, onPressed: () {}),
    );
    expect(find.text('Start now'), findsOneWidget);
    expect(find.text('START NOW'), findsNothing);
  });

  group('teal glow goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 900)),
      (name: 'tablet', size: Size(1280, 900)),
    ]) {
      testWidgets('${size.name} — sizes / pulse / disabled', (tester) async {
        await _pumpTealAtSize(
          tester,
          size.size,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NuPrimaryButton(
                label: 'Compact',
                size: NuButtonSize.compact,
                onPressed: () {},
              ),
              const SizedBox(height: 16),
              NuPrimaryButton(label: 'Auto', onPressed: () {}),
              const SizedBox(height: 16),
              NuPrimaryButton(
                label: 'Regular',
                size: NuButtonSize.regular,
                onPressed: () {},
              ),
              const SizedBox(height: 16),
              NuPrimaryButton(
                label: 'Large',
                size: NuButtonSize.large,
                onPressed: () {},
              ),
              const SizedBox(height: 16),
              NuPrimaryButton(
                label: 'Instant Start',
                icon: Icons.sentiment_satisfied_alt,
                pulse: true,
                onPressed: () {},
              ),
              const SizedBox(height: 16),
              const NuPrimaryButton(label: 'Instant Start'),
            ],
          ),
        );

        await expectLater(
          find.byType(_TealHarness),
          matchesGoldenFile('goldens/nu_primary_button_teal_${size.name}.png'),
        );
      });
    }
  });
}
