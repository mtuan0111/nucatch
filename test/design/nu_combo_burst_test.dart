import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

const double _ring = 180; // smallest production ringSize (phone portrait)

final ThemeData _theme = NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData();
final NuMotion _motion = _theme.extension<NuMotion>()!;
final NuTheme _nu = _theme.extension<NuTheme>()!;

Widget _app(Widget child, {bool reduceMotion = false}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: _theme,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: Center(child: child),
      ),
    ),
  );
}

Widget _burst({
  required int token,
  NuComboBurstTier tier = NuComboBurstTier.great,
  String word = 'Great',
  bool compact = false,
  double box = _ring,
  Key? boundaryKey,
}) {
  return RepaintBoundary(
    key: boundaryKey,
    child: SizedBox(
      width: box,
      height: box,
      child: NuComboBurst(
        playToken: token,
        tier: tier,
        word: word,
        compact: compact,
        ringSize: _ring,
      ),
    ),
  );
}

Finder get _burstPaint => find.descendant(
    of: find.byType(NuComboBurst), matching: find.byType(CustomPaint));

Finder get _burstText =>
    find.descendant(of: find.byType(NuComboBurst), matching: find.byType(Text));

Duration _at(double t, Duration d) =>
    Duration(microseconds: (d.inMicroseconds * t).round());

/// Product of every `Transform` scale inside the burst (the word's
/// `Transform.scale`; the translate contributes 1).
double _wordTransformScale(WidgetTester tester) {
  var s = 1.0;
  for (final e in find
      .descendant(
          of: find.byType(NuComboBurst), matching: find.byType(Transform))
      .evaluate()) {
    s *= (e.widget as Transform).transform.storage[0];
  }
  return s;
}

/// Sum of every `Transform` y-translation inside the burst (the drift).
double _wordDrift(WidgetTester tester) {
  var dy = 0.0;
  for (final e in find
      .descendant(
          of: find.byType(NuComboBurst), matching: find.byType(Transform))
      .evaluate()) {
    dy += (e.widget as Transform).transform.storage[13];
  }
  return dy;
}

void main() {
  group('lifecycle — nothing painted at t = 0, t = 1, or before a bump', () {
    testWidgets('mount (token 0) plays nothing', (tester) async {
      await tester.pumpWidget(_app(_burst(token: 0)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(_burstPaint, findsNothing);
      expect(_burstText, findsNothing);
    });

    testWidgets('t = 0 and t = 1 render nothing; mid-run renders',
        (tester) async {
      await tester.pumpWidget(_app(_burst(token: 0)));
      await tester.pumpWidget(_app(_burst(token: 1)));
      // First frame after the bump: controller at 0.
      expect(_burstPaint, findsNothing);
      expect(_burstText, findsNothing);

      await tester.pump(const Duration(milliseconds: 120));
      expect(_burstPaint, findsOneWidget);
      expect(find.text('GREAT'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(_burstPaint, findsNothing);
      expect(_burstText, findsNothing);
    });

    testWidgets('latches the tier/word at the bump', (tester) async {
      await tester.pumpWidget(_app(_burst(token: 0)));
      await tester.pumpWidget(_app(_burst(token: 1)));
      await tester.pump(const Duration(milliseconds: 60));
      // A rebuild with a different tier/word but the same token must not
      // alter the burst in flight.
      await tester.pumpWidget(_app(
          _burst(token: 1, tier: NuComboBurstTier.notBad, word: 'Not Bad')));
      await tester.pump(const Duration(milliseconds: 60));
      expect(find.text('GREAT'), findsOneWidget);
      expect(find.text('NOT BAD'), findsNothing);
      await tester.pumpAndSettle();
    });
  });

  group('semantics and layout', () {
    testWidgets('excluded from semantics and ignores pointers', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(_burst(token: 0)));
      await tester.pumpWidget(_app(_burst(token: 1)));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('GREAT'), findsOneWidget);
      expect(
          find.ancestor(
              of: find.text('GREAT'), matching: find.byType(ExcludeSemantics)),
          findsWidgets);
      expect(
          find.ancestor(
              of: find.text('GREAT'), matching: find.byType(IgnorePointer)),
          findsWidgets);
      expect(find.bySemanticsLabel(RegExp('great', caseSensitive: false)),
          findsNothing);
      await tester.pumpAndSettle();
      handle.dispose();
    });

    testWidgets('takes no layout space in a host Stack', (tester) async {
      final host = GlobalKey();
      const canvas = _ring * NuComboBurst.regularCanvasFraction;
      Widget build(int token) => _app(Stack(
            key: host,
            clipBehavior: Clip.none,
            children: [
              const SizedBox(width: 60, height: 40),
              Positioned.fill(
                child: OverflowBox(
                  minWidth: canvas,
                  maxWidth: canvas,
                  minHeight: canvas,
                  maxHeight: canvas,
                  child: NuComboBurst(
                    playToken: token,
                    tier: NuComboBurstTier.unreal,
                    word: 'Unreal',
                    ringSize: _ring,
                  ),
                ),
              ),
            ],
          ));
      await tester.pumpWidget(build(0));
      expect(tester.getSize(find.byKey(host)), const Size(60, 40));
      await tester.pumpWidget(build(1));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.getSize(find.byKey(host)), const Size(60, 40));
      await tester.pumpAndSettle();
    });

    test('Regular canvas is 2.7 × ringSize (R2)', () {
      expect(NuComboBurst.regularCanvasFraction, 2.7);
      // Every Regular tier fits inside half the canvas (core extents).
      for (final tier in NuComboBurstTier.values) {
        expect(NuComboBurst.presetFor(tier, compact: false).maxExtent(_ring),
            lessThanOrEqualTo(_ring * NuComboBurst.regularCanvasFraction / 2),
            reason: '$tier');
      }
    });
  });

  group('Figma keyframes (R1 / R4)', () {
    test('scale 0.87 / 1.04 / 1.06, never above 1.06', () {
      expect(NuComboBurst.wordScale(0), closeTo(0.55, 1e-9));
      expect(NuComboBurst.wordScale(0.10), closeTo(0.87, 1e-9));
      expect(NuComboBurst.wordScale(0.30), closeTo(1.04, 1e-9));
      expect(NuComboBurst.wordScale(0.70), closeTo(1.06, 1e-9));
      expect(NuComboBurst.wordScale(1), closeTo(1.06, 1e-9));
      for (var i = 0; i <= 1000; i++) {
        expect(NuComboBurst.wordScale(i / 1000), lessThanOrEqualTo(1.06 + 1e-9),
            reason: 'no 1.12 / 1.25 overshoot at t=${i / 1000}');
      }
    });

    test('fill alpha 0.60 / 1.00 / 0.40 (full), 0.45 / 1.00 / 0.35 (reduce)',
        () {
      for (final reduce in [true, false]) {
        expect(NuComboBurst.wordOpacity(0, reduceMotion: reduce), 0);
        expect(NuComboBurst.wordOpacity(1, reduceMotion: reduce), 0);
        expect(NuComboBurst.wordOpacity(0.30, reduceMotion: reduce),
            closeTo(1.0, 1e-9));
      }
      expect(NuComboBurst.wordOpacity(0.10, reduceMotion: false),
          closeTo(0.60, 1e-9));
      expect(NuComboBurst.wordOpacity(0.70, reduceMotion: false),
          closeTo(0.40, 1e-9));
      expect(NuComboBurst.wordOpacity(0.10, reduceMotion: true),
          closeTo(0.45, 1e-9));
      expect(NuComboBurst.wordOpacity(0.70, reduceMotion: true),
          closeTo(0.35, 1e-9));
    });

    test('glow: blur 0.55 / 0.55 / 0.88 × fs, alpha factor 1 / 1 / 0.60', () {
      expect(NuComboBurst.glowBlurFactor(0.10), closeTo(0.55, 1e-9));
      expect(NuComboBurst.glowBlurFactor(0.30), closeTo(0.55, 1e-9));
      expect(NuComboBurst.glowBlurFactor(0.70), closeTo(0.88, 1e-9));
      expect(NuComboBurst.glowAlphaFactor(0.10), closeTo(1.0, 1e-9));
      expect(NuComboBurst.glowAlphaFactor(0.30), closeTo(1.0, 1e-9));
      expect(NuComboBurst.glowAlphaFactor(0.70), closeTo(0.60, 1e-9));
      expect(NuComboBurst.glowAlphaFactor(0), 0);
      expect(NuComboBurst.glowAlphaFactor(1), 0);
      expect(NuComboBurst.glowAlphaMultiplier(NuComboBurstTier.unreal), 1.19);
      expect(NuComboBurst.glowAlphaMultiplier(NuComboBurstTier.perfect), 1.0);
    });

    test('drift 0 / 0 / −0.04 R, held to t = 1', () {
      expect(NuComboBurst.wordDrift(0.10), 0);
      expect(NuComboBurst.wordDrift(0.30), 0);
      expect(NuComboBurst.wordDrift(0.70), closeTo(-0.04, 1e-9));
      expect(NuComboBurst.wordDrift(1.0), closeTo(-0.04, 1e-9));
    });

    testWidgets('rendered W4 word hits the drawn instants (no Opacity wrap)',
        (tester) async {
      final d = _motion.reward; // W4 Regular
      final fs = NuComboBurst.wordFraction(NuComboBurstTier.perfect) * _ring;
      await tester.pumpWidget(_app(_burst(
          token: 0,
          tier: NuComboBurstTier.perfect,
          word: 'Perfect',
          box: _ring * 2.7)));
      await tester.pumpWidget(_app(_burst(
          token: 1,
          tier: NuComboBurstTier.perfect,
          word: 'Perfect',
          box: _ring * 2.7)));
      var elapsed = 0.0;
      final expected = {
        0.10: (scale: 0.87, fill: 0.60, blur: 0.55, glow: 1.0, drift: 0.0),
        0.30: (scale: 1.04, fill: 1.00, blur: 0.55, glow: 1.0, drift: 0.0),
        0.70: (scale: 1.06, fill: 0.40, blur: 0.88, glow: 0.60, drift: -0.04),
      };
      for (final MapEntry(key: t, value: e) in expected.entries) {
        await tester.pump(_at(t - elapsed, d));
        elapsed = t;
        expect(
            find.descendant(
                of: find.byType(NuComboBurst), matching: find.byType(Opacity)),
            findsNothing,
            reason: 'the fill alpha must not also fade the shadow');
        final texts = tester.widgetList<Text>(find.text('PERFECT')).toList();
        expect(texts, hasLength(2)); // gold stroke under the fill
        final stroke = texts.first.style!;
        final fill = texts.last.style!;
        expect(fill.color!.a, closeTo(_nu.primaryBright.a * e.fill, 0.01),
            reason: 't=$t fill');
        expect(stroke.foreground!.color.a, closeTo(_nu.gold.a * e.fill, 0.01),
            reason: 't=$t outline follows the fill alpha');
        final shadow = stroke.shadows!.single;
        expect(shadow.blurRadius, closeTo(e.blur * fs, 0.01), reason: 't=$t');
        expect(shadow.color.a, closeTo(_nu.glowGold.a * e.glow, 0.01),
            reason: 't=$t glow alpha');
        expect(_wordTransformScale(tester), closeTo(e.scale, 0.005),
            reason: 't=$t scale');
        expect(_wordDrift(tester), closeTo(e.drift * _ring, 0.1),
            reason: 't=$t drift');
      }
      await tester.pumpAndSettle();
    });

    testWidgets('W5 glow alpha is glowGold × 1.19 at the peak', (tester) async {
      await tester.pumpWidget(_app(
          _burst(token: 0, tier: NuComboBurstTier.unreal, word: 'Unreal')));
      await tester.pumpWidget(_app(
          _burst(token: 1, tier: NuComboBurstTier.unreal, word: 'Unreal')));
      await tester.pump(_at(0.30, _motion.reward));
      final stroke = tester.widgetList<Text>(find.text('UNREAL')).first.style!;
      expect(stroke.shadows!.single.color.a,
          closeTo(math.min(1.0, _nu.glowGold.a * 1.19), 0.01));
      await tester.pumpAndSettle();
    });
  });

  group('reduce motion — plain word fade', () {
    testWidgets('no painter, scale 1, alpha 0.45 / 1.00 / 0.35, no shadow',
        (tester) async {
      await tester.pumpWidget(_app(_burst(token: 0), reduceMotion: true));
      await tester.pumpWidget(_app(_burst(token: 1), reduceMotion: true));
      final d = _motion.reward; // W3 Regular
      var elapsed = 0.0;
      for (final (t, alpha) in [(0.10, 0.45), (0.30, 1.0), (0.70, 0.35)]) {
        await tester.pump(_at(t - elapsed, d));
        elapsed = t;
        expect(_burstPaint, findsNothing);
        final style = tester.widget<Text>(find.text('GREAT')).style!;
        expect(style.color!.a, closeTo(_nu.gold.a * alpha, 0.01),
            reason: 't=$t');
        expect(style.shadows ?? const <Shadow>[], isEmpty, reason: 't=$t');
        expect(_wordTransformScale(tester), closeTo(1.0, 1e-9));
        expect(_wordDrift(tester), 0);
        final textRect = tester.getRect(find.text('GREAT'));
        final textSize = tester.getSize(find.text('GREAT'));
        expect(textRect.width, moreOrLessEquals(textSize.width, epsilon: 0.01),
            reason: 'no scale under reduce motion');
      }
      await tester.pumpAndSettle();
      expect(_burstText, findsNothing);
    });
  });

  group('durations', () {
    test('reward for W3–W5 Regular, feedback for W1/W2 and all compact', () {
      for (final tier in NuComboBurstTier.values) {
        expect(NuComboBurst.durationFor(tier, compact: true, motion: _motion),
            _motion.feedback);
      }
      expect(
          NuComboBurst.durationFor(NuComboBurstTier.notBad,
              compact: false, motion: _motion),
          _motion.feedback);
      expect(
          NuComboBurst.durationFor(NuComboBurstTier.good,
              compact: false, motion: _motion),
          _motion.feedback);
      for (final tier in [
        NuComboBurstTier.great,
        NuComboBurstTier.perfect,
        NuComboBurstTier.unreal,
      ]) {
        expect(NuComboBurst.durationFor(tier, compact: false, motion: _motion),
            _motion.reward);
      }
    });
  });

  group('presets — Regular geometry (R2)', () {
    NuComboBurstPreset full(NuComboBurstTier t) =>
        NuComboBurst.presetFor(t, compact: false);
    final w4 = full(NuComboBurstTier.perfect);
    final w5 = full(NuComboBurstTier.unreal);

    test('W4 / W5 ring 1 at 0.10 / 0.30 / 0.70 (±1 px at R = 180)', () {
      const w4Px = [116.4, 163.8, 195.5];
      const w5Px = [123.0, 182.3, 221.8];
      const ts = [0.10, 0.30, 0.70];
      for (var i = 0; i < ts.length; i++) {
        expect(w4.ringRadius(0, ts[i]) * _ring, closeTo(w4Px[i], 1),
            reason: 'W4 t=${ts[i]}');
        expect(w5.ringRadius(0, ts[i]) * _ring, closeTo(w5Px[i], 1),
            reason: 'W5 t=${ts[i]}');
      }
      expect(w4.ringRadius(0, 0.30), closeTo(0.9101, 1 / _ring));
      expect(w5.ringRadius(0, 0.30), closeTo(1.0126, 1 / _ring));
      // W2 / W3 / W4 share ring 1.
      for (final t in ts) {
        expect(full(NuComboBurstTier.good).ringRadius(0, t),
            closeTo(w4.ringRadius(0, t), 1e-9));
        expect(full(NuComboBurstTier.great).ringRadius(0, t),
            closeTo(w4.ringRadius(0, t), 1e-9));
      }
    });

    test('rings are concentric with constant spacing (no delays)', () {
      // Spacing constants are the spec's 0.117 R / 0.147 R; drawn values are
      // checked at the spec's 1 px tolerance (R = 180).
      for (final t in [0.10, 0.30, 0.70]) {
        expect((w4.ringRadius(0, t) - w4.ringRadius(1, t)) * _ring,
            closeTo(21.1, 1));
        expect((w5.ringRadius(0, t) - w5.ringRadius(1, t)) * _ring,
            closeTo(26.4, 1));
        expect((w5.ringRadius(0, t) - w5.ringRadius(2, t)) * _ring,
            closeTo(52.7, 1));
      }
      // Spacing is identical at every instant (concentric, not delayed).
      final d0 = w5.ringRadius(0, 0.1) - w5.ringRadius(1, 0.1);
      final d1 = w5.ringRadius(0, 0.9) - w5.ringRadius(1, 0.9);
      expect(d0, closeTo(d1, 1e-12));
    });

    test('spark end radii: W4 0.619–0.700 R, W5 1.25–1.33 × W4, no gravity',
        () {
      expect(w4.sparkEndMin, 0.619);
      expect(w4.sparkEndMax, 0.700);
      expect(w5.sparkEndMin / w4.sparkEndMin, inInclusiveRange(1.25, 1.33));
      expect(w5.sparkEndMax / w4.sparkEndMax, inInclusiveRange(1.25, 1.33));
      for (final tier in [
        NuComboBurstTier.notBad,
        NuComboBurstTier.good,
        NuComboBurstTier.great,
        NuComboBurstTier.perfect,
      ]) {
        final p = full(tier);
        expect(p.sparkEndMin, greaterThanOrEqualTo(0.615), reason: '$tier');
        expect(p.sparkEndMax, lessThanOrEqualTo(0.722), reason: '$tier');
        expect(p.s0, 0.44, reason: '$tier');
      }
      expect(w5.s0, 0.32);
      // Drawn W4 spark (rEnd 116.6 px): 72.7 / 97.2 / 113.4 px.
      const end = 116.6 / _ring;
      expect(w4.radiusAt(end, 0.10) * _ring, closeTo(72.7, 1));
      expect(w4.radiusAt(end, 0.30) * _ring, closeTo(97.2, 1));
      expect(w4.radiusAt(end, 0.70) * _ring, closeTo(113.4, 1));
    });

    test('crackle (visible at t = 0.10) and diagonal accents', () {
      expect(w4.crackleCount, 10);
      expect(w5.crackleCount, 10);
      expect(w4.diagonalCount, 4);
      expect(w5.diagonalCount, 4);
      const ts = [0.10, 0.30, 0.70];
      const w4Crackle = [50.4, 67.2, 78.5];
      const w5Crackle = [50.1, 73.4, 88.9];
      const w4Diag = [84.1, 112.4, 131.2];
      const w5Diag = [92.4, 135.3, 164.0];
      for (var i = 0; i < ts.length; i++) {
        final t = ts[i];
        expect(w4.radiusAt(w4.crackleEnd, t, particleS0: w4.crackleS0) * _ring,
            closeTo(w4Crackle[i], 1));
        expect(w5.radiusAt(w5.crackleEnd, t, particleS0: w5.crackleS0) * _ring,
            closeTo(w5Crackle[i], 1));
        expect(w4.radiusAt(w4.diagonalEnd, t) * _ring, closeTo(w4Diag[i], 1));
        expect(w5.radiusAt(w5.diagonalEnd, t) * _ring, closeTo(w5Diag[i], 1));
      }
    });

    test('dot / trail shrink after 0.30 (0.70× size, 0.60× trail at 0.70)', () {
      expect(w4.dotFactor(0.10), 1);
      expect(w4.dotFactor(0.30), 1);
      expect(w4.dotFactor(0.70), closeTo(0.70, 1e-9));
      expect(w4.trailFactor(0.70), closeTo(0.60, 1e-9));
      expect(w4.sparkDotPx * w4.dotFactor(0.70), closeTo(4.2, 1e-9));
      expect(w4.trailPx * w4.trailFactor(0.70), closeTo(10.8, 1e-9));
      final w1 = full(NuComboBurstTier.notBad);
      expect(w1.sparkDotPx * w1.dotFactor(0.70), closeTo(3.5, 1e-9));
      expect(w1.trailPx, 0);
    });

    test('counts, rings, flash K 0.7 / 1.0 / 1.3 shrinking', () {
      const counts = [8, 12, 16, 16, 16];
      const rings = [0, 1, 1, 2, 3];
      const flashes = [
        NuComboBurstFlash.none,
        NuComboBurstFlash.none,
        NuComboBurstFlash.soft,
        NuComboBurstFlash.full,
        NuComboBurstFlash.hot,
      ];
      for (final tier in NuComboBurstTier.values) {
        final p = full(tier);
        expect(p.sparkCount, counts[tier.index], reason: '$tier');
        expect(p.ringCount, rings[tier.index], reason: '$tier');
        expect(p.flash, flashes[tier.index], reason: '$tier');
      }
      // Drawn diameters (px) at t = 0.10 -> 0.30.
      const drawn = {
        NuComboBurstTier.great: (70.0, 56.0),
        NuComboBurstTier.perfect: (100.0, 80.0),
        NuComboBurstTier.unreal: (130.0, 104.0),
      };
      for (final MapEntry(key: tier, value: (a, b)) in drawn.entries) {
        final p = full(tier);
        expect(p.flashDiameter(0.10) * _ring, closeTo(a, 1), reason: '$tier');
        expect(p.flashDiameter(0.30) * _ring, closeTo(b, 1), reason: '$tier');
      }
      expect(w5.flashFactor, 1.3);
      expect(full(NuComboBurstTier.good).flashDiameter(0.1), 0);
    });
  });

  group('presets — compact stays inside the ring radius (R6)', () {
    test('geometry', () {
      for (final tier in NuComboBurstTier.values) {
        final p = NuComboBurst.presetFor(tier, compact: true);
        expect(p.flash, NuComboBurstFlash.none, reason: '$tier');
        expect(p.crackleCount, 0, reason: '$tier');
        expect(p.diagonalCount, 0, reason: '$tier');
        expect(p.ringCount, lessThanOrEqualTo(2), reason: '$tier');
        expect(p.sparkEndMax, 0.4167, reason: '$tier');
        expect(p.radiusAt(p.sparkEndMax, 0.30), closeTo(0.4167, 1e-9));
        expect(p.radiusAt(p.sparkEndMax, 0.70), closeTo(0.4167, 1e-9));
        expect(p.radiusAt(p.sparkEndMax, 1) * _ring + p.sparkDotPx / 2,
            lessThanOrEqualTo(0.5 * _ring),
            reason: '$tier spark');
        if (p.ringCount > 0) {
          for (var i = 0; i <= 100; i++) {
            expect(p.ringRadius(0, i / 100) * _ring + 1.1,
                lessThanOrEqualTo(0.5 * _ring),
                reason: '$tier ring at t=${i / 100}');
          }
        }
        expect(p.maxExtent(_ring), lessThanOrEqualTo(0.5 * _ring),
            reason: '$tier');
      }
      final w4 =
          NuComboBurst.presetFor(NuComboBurstTier.perfect, compact: true);
      final w5 = NuComboBurst.presetFor(NuComboBurstTier.unreal, compact: true);
      expect(w4.ringRadius(0, 0.30) * _ring, closeTo(86.0, 0.5));
      expect(w4.ringRadius(0, 0.70) * _ring, closeTo(88.0, 0.5));
      expect(w4.ringRadius(1, 0.70) * _ring, closeTo(75.0, 0.5));
      for (final t in [0.1, 0.3, 0.5, 0.7, 0.9]) {
        expect(w5.radiusAt(w5.sparkEndMax, t), w4.radiusAt(w4.sparkEndMax, t));
        expect(w5.ringRadius(0, t), w4.ringRadius(0, t));
        expect(w5.ringRadius(1, t), w4.ringRadius(1, t));
      }
      // Dot 5 px at 0.30, 4 px at 0.70.
      expect(w4.sparkDotPx * w4.dotFactor(0.30), closeTo(5, 1e-9));
      expect(w4.sparkDotPx * w4.dotFactor(0.70), closeTo(4, 1e-9));
    });
  });

  group('compact pixels stay inside the ring radius', () {
    for (final tier in NuComboBurstTier.values) {
      testWidgets('compact $tier', (tester) async {
        final key = GlobalKey();
        await tester.pumpWidget(_app(_burst(
            token: 0, tier: tier, word: '', compact: true, boundaryKey: key)));
        await tester.pumpWidget(_app(_burst(
            token: 1, tier: tier, word: '', compact: true, boundaryKey: key)));
        final d = _motion.feedback;
        var elapsed = 0.0;
        for (final t in [0.2, 0.5, 0.8]) {
          await tester.pump(_at(t - elapsed, d));
          elapsed = t;
          expect(_burstPaint, findsOneWidget);
          final boundary =
              tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
          final bytes = await tester.runAsync(() async {
            final image = await boundary.toImage();
            final data =
                await image.toByteData(format: ui.ImageByteFormat.rawRgba);
            image.dispose();
            return data!;
          });
          var painted = 0;
          var outside = 0;
          const c = _ring / 2;
          for (var y = 0; y < _ring; y++) {
            for (var x = 0; x < _ring; x++) {
              final a = bytes!.getUint8((y * _ring.toInt() + x) * 4 + 3);
              if (a == 0) continue;
              painted++;
              final dist = math
                  .sqrt(math.pow(x + 0.5 - c, 2) + math.pow(y + 0.5 - c, 2));
              if (dist > 0.5 * _ring + 1) outside++;
            }
          }
          expect(painted, greaterThan(0), reason: 't=$t should paint');
          expect(outside, 0, reason: 't=$t painted outside the ring radius');
        }
        await tester.pumpAndSettle();
      });
    }
  });

  group('word cap (1.04 × ringSize)', () {
    /// The `FittedBox` scale-down applied to [shown] (measured under reduce
    /// motion, where the word's own scale is 1.0), after asserting the
    /// rendered width never exceeds the cap.
    Future<double> fitScaleOf(WidgetTester tester, String word, String shown,
        NuComboBurstTier tier) async {
      await tester.pumpWidget(_app(
          _burst(token: 0, tier: tier, word: word, box: _ring * 2.7),
          reduceMotion: true));
      await tester.pumpWidget(_app(
          _burst(token: 1, tier: tier, word: word, box: _ring * 2.7),
          reduceMotion: true));
      await tester.pump(_at(0.30, _motion.reward));
      final rendered = tester.getRect(find.text(shown).last).width;
      final natural = tester.getSize(find.text(shown).last).width;
      expect(rendered,
          lessThanOrEqualTo(NuComboBurst.wordCapFraction * _ring + 0.01));
      await tester.pumpAndSettle();
      return rendered / natural;
    }

    test('cap is 1.04', () => expect(NuComboBurst.wordCapFraction, 1.04));

    testWidgets('English PERFECT / UNREAL are not shrunk below 0.95',
        (tester) async {
      expect(
          await fitScaleOf(
              tester, 'Perfect', 'PERFECT', NuComboBurstTier.perfect),
          greaterThanOrEqualTo(0.95));
      expect(
          await fitScaleOf(tester, 'Unreal', 'UNREAL', NuComboBurstTier.unreal),
          greaterThanOrEqualTo(0.95));
    });

    testWidgets('long German / Vietnamese words are capped', (tester) async {
      // At the W5 size these overflow 1.04 R and must shrink.
      expect(
          await fitScaleOf(
              tester, 'Nicht übel', 'NICHT ÜBEL', NuComboBurstTier.unreal),
          lessThan(1.0));
      expect(
          await fitScaleOf(
              tester, 'Siêu đỉnh', 'SIÊU ĐỈNH', NuComboBurstTier.unreal),
          lessThan(1.0));
      expect(
          await fitScaleOf(
              tester, 'Nicht übel', 'NICHT ÜBEL', NuComboBurstTier.notBad),
          lessThanOrEqualTo(1.0));
    });
  });

  group('removed / token hygiene', () {
    test('NuComboEdgeGlow no longer exists (R3)', () {
      for (final path in [
        'lib/design/widgets/nu_combo_burst.dart',
        'lib/design/screens/nu_gameplay_screen.dart',
        'lib/design/nu_design.dart',
      ]) {
        expect(
            File(path).readAsStringSync().contains('NuComboEdgeGlow'), isFalse,
            reason: path);
      }
    });

    test('tokens only — no Colors.* or Duration( literals (R13)', () {
      final src =
          File('lib/design/widgets/nu_combo_burst.dart').readAsStringSync();
      expect(src.contains('Colors.'), isFalse);
      expect(src.contains('Duration('), isFalse);
    });
  });
}
