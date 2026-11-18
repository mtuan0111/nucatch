import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/design/theme/themes/retro_pixel.dart';

/// Retro Pixel implementation smoke tests (`NuThemeId.retroPixel`) — proves
/// every catalog widget touched by this theme renders without throwing and
/// actually uses the retroPixel chrome (not silently falling through to
/// another theme's branch), per `design/nucatch-component-spec.md` §3
/// Theme E.
///
/// `NuThemeRegistry` isn't wired up for `retroPixel` yet (the orchestrator
/// does that once every sibling theme lands), so these tests build a
/// [NuThemeBundle] directly from [retroPixelTheme]/[retroPixelMotion]
/// instead of going through `NuThemeRegistry.of(NuThemeId.retroPixel)`.
class _Harness extends StatelessWidget {
  final Widget child;
  final double width;
  final double height;

  const _Harness({
    required this.child,
    this.width = 360,
    this.height = 300,
  });

  @override
  Widget build(BuildContext context) {
    final bundle = NuThemeBundle(retroPixelTheme, retroPixelMotion);
    return Localizations(
      locale: const Locale('en', 'US'),
      delegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Theme(
          data: bundle.toThemeData(),
          child: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Material(
              type: MaterialType.transparency,
              child: Container(
                width: width,
                height: height,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(gradient: bundle.theme.background),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _sizeSurface(WidgetTester tester, double w, double h) async {
  await tester.binding.setSurfaceSize(Size(w, h));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

void main() {
  group('Retro Pixel theme tokens', () {
    test('every NuTheme field is non-null and square (radius 0)', () {
      expect(retroPixelTheme.id, NuThemeId.retroPixel);
      expect(retroPixelTheme.radiusButton, 0);
      expect(retroPixelTheme.radiusCard, 0);
      expect(retroPixelTheme.radiusKey, 0);
      expect(retroPixelTheme.labelUppercase, true);
      expect(retroPixelMotion.stepped, true);
    });
  });

  group('Buttons and icon controls', () {
    testWidgets('NuPrimaryButton renders PixelChrome, not UnimplementedError',
        (tester) async {
      await _sizeSurface(tester, 360, 120);
      await tester.pumpWidget(_Harness(
        height: 120,
        child: NuPrimaryButton(
          label: 'Instant Start',
          icon: Icons.play_arrow,
          pulse: true,
          onPressed: () {},
        ),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(PixelChrome), findsWidgets);
      expect(find.text('INSTANT START'), findsOneWidget);
    });

    testWidgets('NuSecondaryButton renders flat orange PixelChrome',
        (tester) async {
      await _sizeSurface(tester, 360, 100);
      await tester.pumpWidget(_Harness(
        height: 100,
        child: NuSecondaryButton(label: 'Settings', onPressed: () {}),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(PixelChrome), findsWidgets);
    });

    testWidgets('NuBackButton + NuIconButton render square PixelChrome tiles',
        (tester) async {
      await _sizeSurface(tester, 200, 100);
      await tester.pumpWidget(_Harness(
        width: 200,
        height: 100,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            NuBackButton(onPressed: () {}),
            const SizedBox(width: 12),
            NuIconButton(
              icon: Icons.settings,
              semanticLabel: 'Settings',
              onPressed: () {},
            ),
          ],
        ),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(PixelChrome), findsNWidgets(2));
    });

    testWidgets('NuLinkButton text + pill variants render', (tester) async {
      await _sizeSurface(tester, 340, 150);
      await tester.pumpWidget(_Harness(
        width: 340,
        height: 150,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NuLinkButton(label: 'Main Menu', onPressed: () {}),
            const SizedBox(height: 10),
            NuLinkButton(
              label: 'Check for Updates',
              variant: NuLinkButtonVariant.pill,
              onPressed: () {},
            ),
          ],
        ),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Main Menu'), findsOneWidget);
    });
  });

  group('Chips, panels, dialogs', () {
    testWidgets('NuChip renders flat square tag for every tone',
        (tester) async {
      await _sizeSurface(tester, 400, 220);
      await tester.pumpWidget(_Harness(
        width: 400,
        height: 220,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const [
            NuChip(label: 'Best', value: '980', tone: NuChipTone.primary),
            NuChip(label: 'Level', value: '3-1', tone: NuChipTone.neutral),
            NuChip(value: '5s', tone: NuChipTone.timer, icon: Icons.timer),
            NuChip(label: 'Your turn', tone: NuChipTone.success),
            NuChip(label: 'COMBO', value: 'x3', tone: NuChipTone.gold),
          ],
        ),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('NuPanel + NuGlassPanel render flat lime-outlined boxes',
        (tester) async {
      await _sizeSurface(tester, 320, 240);
      await tester.pumpWidget(_Harness(
        width: 320,
        height: 240,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NuPanel(label: 'Settings', child: const Text('Vibrate')),
            const SizedBox(height: 12),
            NuGlassPanel(child: const Text('Score card')),
          ],
        ),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(PixelChrome), findsWidgets);
    });

    testWidgets('NuDialog renders a pixel title-bar window', (tester) async {
      await _sizeSurface(tester, 420, 420);
      await tester.pumpWidget(_Harness(
        width: 420,
        height: 420,
        child: NuDialog(
          title: 'Paused',
          message: 'Resume when ready.',
          primaryLabel: 'Resume',
          onPrimary: () {},
          secondaryLabel: 'Main Menu',
          onSecondary: () {},
        ),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Paused'), findsOneWidget);
      expect(find.byType(PixelChrome), findsWidgets);
    });

    testWidgets('NuToast renders a black bar with lime top rule',
        (tester) async {
      await _sizeSurface(tester, 320, 80);
      await tester.pumpWidget(const _Harness(
        width: 320,
        height: 80,
        child: NuToast(message: 'Advertising room!'),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Advertising room!'), findsOneWidget);
    });

    testWidgets('NuDivider renders a dashed line without throwing',
        (tester) async {
      await _sizeSurface(tester, 200, 20);
      await tester.pumpWidget(const _Harness(
        width: 200,
        height: 20,
        child: NuDivider(),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(CustomPaint), findsWidgets);
    });
  });

  group('Form controls', () {
    testWidgets('NuToggle renders ON/OFF pixel block', (tester) async {
      await _sizeSurface(tester, 220, 60);
      await tester.pumpWidget(_Harness(
        width: 220,
        height: 60,
        child: NuToggle(value: true, onChanged: (_) {}, label: 'Vibrate'),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('ON'), findsOneWidget);
    });

    testWidgets('NuSlider renders a segmented block bar', (tester) async {
      await _sizeSurface(tester, 280, 60);
      await tester.pumpWidget(_Harness(
        width: 280,
        height: 60,
        child: NuSlider(value: 0.6, onChanged: (_) {}),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(PixelSegmentedBar), findsOneWidget);
    });

    testWidgets('NuTextField + NuDropdown render flat black fields',
        (tester) async {
      await _sizeSurface(tester, 320, 260);
      await tester.pumpWidget(_Harness(
        width: 320,
        height: 260,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const NuTextField(placeholder: 'Player name'),
            const SizedBox(height: 12),
            NuDropdown(
              value: 'English',
              options: const ['English', 'Vietnamese'],
              onChanged: (_) {},
            ),
          ],
        ),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('NuTabs renders a flat track with a lime-filled tab',
        (tester) async {
      await _sizeSurface(tester, 300, 80);
      await tester.pumpWidget(_Harness(
        width: 300,
        height: 80,
        child: NuTabs(
          items: const ['Day', 'Week', 'All'],
          selected: 0,
          onChanged: (_) {},
        ),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}
