import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/design/theme/themes/retro_pixel.dart'
    show PixelSegmentedBar;
import 'package:nucatch/localization/app_localizations.dart';

/// Best-Run Chase design layer (spec
/// `.agents/specs/best-run-chase-ui-spec.md` §2–§4, §9.1–6, §13 addendum):
/// `NuHud.bestChase` / `NuBestTrack`.

const _chasing = NuBestChase(
  progress: 0.87,
  label: 'Best 1,240',
  semanticsLabel: 'Best 1,240, 87 percent',
);

/// HUD width for the render-detail tests. Cosmic / Retro Pixel / Doodle's
/// body fonts aren't bundled, so the test engine falls back to its square
/// glyphs and their Level/Score stats measure ~190-260 dp each — at narrower
/// widths the middle element correctly yields to nothing (< 40 dp track).
const _detailWidth = 900.0;

const _ahead = NuBestChase(
  progress: 1,
  label: '+120',
  semanticsLabel: 'Ahead of your best by 120',
  isAhead: true,
);

Widget _wrap(NuThemeId id, Widget child, {double width = 358}) {
  final bundle = NuThemeRegistry.of(id);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: bundle.toThemeData(),
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: width, child: child),
      ),
    ),
  );
}

Future<void> _phone(WidgetTester tester, [Size size = const Size(390, 844)]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  return Future.value();
}

NuHud _hud({NuBestChase? chase, int? stars = 3, String score = '1079'}) =>
    NuHud(
      level: '3-1',
      score: score,
      progress: 0.6,
      stars: stars,
      bestChase: chase,
    );

void main() {
  group('NuHud.placementFor (spec §3 + §13 addendum)', () {
    test('a lives row is always inline, regardless of the life count', () {
      for (final w in [328.0, 358.0, 600.0]) {
        for (final lives in [3, 4, 5, 8, 12]) {
          expect(NuHud.placementFor(width: w, stars: lives),
              NuBestPlacement.inline,
              reason: 'w=$w lives=$lives');
        }
      }
    });

    test('no lives row: inline from 400, stacked below', () {
      expect(
          NuHud.placementFor(width: 440, stars: null), NuBestPlacement.inline);
      expect(
          NuHud.placementFor(width: 190, stars: null), NuBestPlacement.stacked);
    });
  });

  for (final id in NuThemeId.values) {
    group('$id', () {
      testWidgets('bestChase null: no track, no LayoutBuilder root',
          (tester) async {
        await _phone(tester);
        await tester.pumpWidget(_wrap(id, _hud()));
        expect(find.byType(NuBestTrack), findsNothing);
        final hudElement = tester.element(find.byType(NuHud));
        Widget? firstChild;
        hudElement.visitChildren((e) => firstChild ??= e.widget);
        expect(firstChild, isNot(isA<LayoutBuilder>()));
      });

      testWidgets(
          'Regular: inline at w=328 / 358 / 440 adds zero height for '
          'lives 3..8', (tester) async {
        await _phone(tester);
        for (final w in [328.0, 358.0, 440.0]) {
          for (final lives in [3, 4, 5, 8]) {
            await tester.pumpWidget(_wrap(id, _hud(stars: lives), width: w));
            final plain = tester.getSize(find.byType(NuHud));
            // Holo HUD draws its lives without `NuStars`.
            final hasStars = find.byType(NuStars).evaluate().isNotEmpty;
            final starsPlain =
                hasStars ? tester.getCenter(find.byType(NuStars)) : null;
            await tester.pumpWidget(
                _wrap(id, _hud(stars: lives, chase: _chasing), width: w));
            expect(tester.takeException(), isNull, reason: 'w=$w $lives');
            expect(tester.getSize(find.byType(NuHud)), plain,
                reason: 'w=$w lives=$lives');
            if (starsPlain != null) {
              expect(tester.getCenter(find.byType(NuStars)), starsPlain,
                  reason: 'stars row stays centred');
            }
          }
        }
      });

      testWidgets('no lives row, narrow: stacked adds its own short row',
          (tester) async {
        await _phone(tester);
        await tester.pumpWidget(_wrap(id, _hud(stars: null), width: 190));
        final plain = tester.getSize(find.byType(NuHud)).height;
        await tester.pumpWidget(
            _wrap(id, _hud(stars: null, chase: _chasing), width: 190));
        expect(tester.takeException(), isNull);
        final grown = tester.getSize(find.byType(NuHud)).height - plain;
        final ctx = tester.element(find.byType(NuBestTrack));
        expect(grown,
            closeTo(4 + NuBestTrack.heightFor(id, NuSizes.resolve(ctx)), 0.01));
        expect(grown, lessThanOrEqualTo(18.5));
      });

      testWidgets('progress 0.87 renders at 0.87 (or round(8.7) blocks)',
          (tester) async {
        await _phone(tester, const Size(_detailWidth, 900));
        await tester
            .pumpWidget(_wrap(id, _hud(chase: _chasing), width: _detailWidth));
        final track = find.byType(NuBestTrack);
        switch (id) {
          case NuThemeId.retroPixel:
            final bar = tester.widget<PixelSegmentedBar>(find.descendant(
                of: track, matching: find.byType(PixelSegmentedBar)));
            expect(bar.value, closeTo(0.87, 1e-9));
          case NuThemeId.holoHud:
            final theme = Theme.of(tester.element(track)).extension<NuTheme>()!;
            final lit = tester
                .widgetList<Container>(find.descendant(
                    of: track, matching: find.byType(Container)))
                .where((c) =>
                    (c.decoration as BoxDecoration?)?.color == theme.primary)
                .length;
            expect(lit, 9);
          default:
            final f = tester.widget<FractionallySizedBox>(find
                .descendant(
                    of: track, matching: find.byType(FractionallySizedBox))
                .first);
            expect(f.widthFactor, closeTo(0.87, 1e-9));
        }
      });

      testWidgets('ahead: "+120" in gold; one semantics node', (tester) async {
        await _phone(tester, const Size(_detailWidth, 900));
        final handle = tester.ensureSemantics();
        await tester
            .pumpWidget(_wrap(id, _hud(chase: _ahead), width: _detailWidth));
        final theme = Theme.of(tester.element(find.byType(NuBestTrack)))
            .extension<NuTheme>()!;
        final label = tester.widget<Text>(find.text('+120'));
        expect(label.style?.color, theme.gold);
        expect(
            find.bySemanticsLabel('Ahead of your best by 120'), findsOneWidget);
        expect(find.bySemanticsLabel('+120'), findsNothing,
            reason: 'visible text excluded');
        handle.dispose();
      });
    });
  }

  testWidgets('tie: full, primary, never "+0"', (tester) async {
    await _phone(tester);
    await tester.pumpWidget(_wrap(
        NuThemeId.tealGlow,
        _hud(
            chase: const NuBestChase(
                progress: 1, label: 'Best 1,240', semanticsLabel: 'x')),
        width: 440));
    final theme = Theme.of(tester.element(find.byType(NuBestTrack)))
        .extension<NuTheme>()!;
    expect(find.textContaining('+0'), findsNothing);
    final label = tester.widget<Text>(find.text('Best 1,240'));
    expect(label.style?.color, isNot(theme.gold));
  });

  testWidgets('progress clamps below 0 and above 1', (tester) async {
    await _phone(tester);
    for (final (p, want) in [(-0.5, 0.0), (1.7, 1.0)]) {
      await tester.pumpWidget(_wrap(
          NuThemeId.tealGlow,
          _hud(
              chase: NuBestChase(progress: p, label: 'L', semanticsLabel: 's')),
          width: 440));
      final f = tester.widget<FractionallySizedBox>(find
          .descendant(
              of: find.byType(NuBestTrack),
              matching: find.byType(FractionallySizedBox))
          .first);
      expect(f.widthFactor, want);
    }
  });

  test('R13: no Colors. / Duration( literals in the new design files', () {
    for (final path in [
      'lib/design/widgets/nu_best_track.dart',
      'lib/design/widgets/nu_new_best_beat.dart',
    ]) {
      final src = File(path).readAsStringSync();
      expect(src.contains('Colors.'), isFalse, reason: path);
      expect(src.contains('Duration('), isFalse, reason: path);
    }
  });

  group('NuGameplayScreen: ring slot unchanged, no overflow', () {
    const fourDigitBest = NuBestChase(
      progress: 0.5,
      label: 'Best 9,999',
      semanticsLabel: 'Best 9,999, 50 percent',
    );

    NuGameplayScreen regular(NuBestChase? chase, {int lives = 5}) =>
        NuGameplayScreen(
          level: '3-1',
          score: '4999',
          hudProgress: 0.6,
          stars: lives,
          ringProgress: 0.75,
          bestChase: chase,
          onDigit: (_) {},
          onShuffle: () {},
        );

    NuGameplayScreen pickRight(NuBestChase? chase) => NuGameplayScreen(
          level: '3-1',
          score: '4999',
          hudProgress: 0.6,
          ringProgress: 0.75,
          isPickRightMode: true,
          questionExpression: '12 + 7 = ?',
          equations: const ['19', '17', '21'],
          bestChase: chase,
          onSelectEquation: (_) {},
          onShuffle: () {},
        );

    for (final size in const [Size(360, 640), Size(390, 844), Size(640, 360)]) {
      testWidgets('Regular $size, lives 3/4/5/8: ring + HUD identical',
          (tester) async {
        await _phone(tester, size);
        for (final lives in [3, 4, 5, 8]) {
          await tester.pumpWidget(_wrap(
              NuThemeId.tealGlow, regular(null, lives: lives),
              width: size.width));
          final ring = tester.getRect(find.byType(NuNumberRing));
          final hud = tester.getSize(find.byType(NuHud));
          await tester.pumpWidget(_wrap(
              NuThemeId.tealGlow, regular(fourDigitBest, lives: lives),
              width: size.width));
          expect(tester.takeException(), isNull, reason: 'lives=$lives');
          expect(find.byType(NuBestTrack), findsOneWidget);
          expect(tester.getRect(find.byType(NuNumberRing)), ring,
              reason: 'lives=$lives');
          expect(tester.getSize(find.byType(NuHud)), hud,
              reason: 'lives=$lives');
        }
      });

      testWidgets('Pick Right $size (tealGlow): zero delta', (tester) async {
        await _phone(tester, size);
        await tester.pumpWidget(
            _wrap(NuThemeId.tealGlow, pickRight(null), width: size.width));
        final display = tester.getRect(find.byType(NuNumberDisplay));
        await tester.pumpWidget(_wrap(
            NuThemeId.tealGlow, pickRight(fourDigitBest),
            width: size.width));
        expect(tester.takeException(), isNull);
        expect(find.byType(NuBestTrack), findsOneWidget);
        expect(tester.getRect(find.byType(NuNumberDisplay)), display);
      });
    }

    for (final id in const [NuThemeId.boldSwiss, NuThemeId.clayToy]) {
      testWidgets('Pick Right 360x640 ($id): no overflow, HUD delta <= 18',
          (tester) async {
        await _phone(tester, const Size(360, 640));
        await tester.pumpWidget(_wrap(id, pickRight(null), width: 360));
        final hud = tester.getSize(find.byType(NuHud)).height;
        await tester
            .pumpWidget(_wrap(id, pickRight(fourDigitBest), width: 360));
        expect(tester.takeException(), isNull);
        expect(find.byType(NuBestTrack), findsOneWidget);
        final delta = tester.getSize(find.byType(NuHud)).height - hud;
        expect(delta, inInclusiveRange(0, 18.5));
      });
    }
  });
}
