import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

const double _ring = 180;
final _bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
final _motion = _bundle.toThemeData().extension<NuMotion>()!;
final _d = _motion.reward;

Duration _at(double t) =>
    Duration(microseconds: (_d.inMicroseconds * t).round());

Widget _host(
  int token, {
  NuEmotionBurstPreset? preset,
  bool reduce = false,
  GlobalKey? boundary,
  double box = _ring * 2.7,
  Widget? under,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: _bundle.toThemeData(),
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
        child: Scaffold(
          backgroundColor: const Color(0xFF062A2A),
          body: Center(
            child: RepaintBoundary(
              key: boundary,
              child: SizedBox(
                width: box,
                height: box,
                child: Stack(
                  children: [
                    if (under != null) Center(child: under),
                    Positioned.fill(
                      child: NuEmotionBurst(
                        playToken: token,
                        preset: preset ?? NuEmotionPresets.perfect,
                        word: 'Perfect',
                        ringSize: _ring,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Finder get _paint => find.descendant(
    of: find.byType(NuEmotionBurst), matching: find.byType(CustomPaint));
Finder get _text => find.descendant(
    of: find.byType(NuEmotionBurst), matching: find.byType(Text));

double _opacityOfFill(WidgetTester tester) =>
    tester.widgetList<Text>(_text).last.style!.color!.a;

void main() {
  testWidgets('PERFECT duration is the reward token (600 ms)', (tester) async {
    expect(NuEmotionPresets.perfect.duration(_motion),
        const Duration(milliseconds: 600));
  });

  testWidgets('renders nothing on mount, plays on token change, clears at 600',
      (tester) async {
    await tester.pumpWidget(_host(0));
    expect(_text, findsNothing);
    await tester.pumpWidget(_host(1));
    await tester.pump(_at(0.10));
    expect(_text, findsWidgets);
    expect(_paint, findsOneWidget);
    await tester.pump(_at(0.90));
    await tester.pump(const Duration(milliseconds: 20));
    expect(_text, findsNothing);
    expect(_paint, findsNothing);
  });

  testWidgets('repeated trigger restarts and still clears', (tester) async {
    await tester.pumpWidget(_host(0));
    await tester.pumpWidget(_host(1));
    await tester.pump(_at(0.5));
    await tester.pumpWidget(_host(2));
    await tester.pump(_at(0.05));
    expect(_text, findsWidgets);
    await tester.pump(_d);
    await tester.pump(const Duration(milliseconds: 20));
    expect(_text, findsNothing);
  });

  testWidgets('unmount mid-run leaves no pending animation', (tester) async {
    await tester.pumpWidget(_host(0));
    await tester.pumpWidget(_host(1));
    await tester.pump(_at(0.3));
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await tester.pump(_d);
    expect(tester.takeException(), isNull);
  });

  testWidgets('never shifts layout and never intercepts taps', (tester) async {
    var taps = 0;
    final under = SizedBox(
      width: 80,
      height: 80,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => taps++,
      ),
    );
    await tester.pumpWidget(_host(0, under: under));
    final before = tester.getSize(find.byType(NuEmotionBurst));
    await tester.pumpWidget(_host(1, under: under));
    await tester.pump(_at(0.3));
    expect(tester.getSize(find.byType(NuEmotionBurst)), before);
    await tester.tapAt(tester.getCenter(find.byType(GestureDetector)));
    expect(taps, 1);
    expect(
        find.descendant(
            of: find.byType(NuEmotionBurst),
            matching: find.byType(IgnorePointer)),
        findsWidgets);
    await tester.pump(_d);
  });

  testWidgets('reduced motion: word opacity only', (tester) async {
    await tester.pumpWidget(_host(0, reduce: true));
    await tester.pumpWidget(_host(1, reduce: true));
    await tester.pump(_at(0.3));
    expect(_paint, findsNothing); // no flash / rings / sparks
    final scale = find.descendant(
        of: find.byType(NuEmotionBurst), matching: find.byType(Transform));
    for (final e in scale.evaluate()) {
      final m = (e.widget as Transform).transform.storage;
      expect(m[0], 1.0); // no scaling
      expect(m[13], 0.0); // no drift
    }
    for (final s in tester.widgetList<Text>(_text)) {
      expect(s.style!.shadows ?? const [], isEmpty);
    }
    expect(_opacityOfFill(tester), closeTo(1.0, 1e-6));
    await tester.pump(_at(0.7));
    await tester.pump(const Duration(milliseconds: 20));
    expect(_text, findsNothing);
  });

  testWidgets('word timeline: pop-in, peak, drift up + fade, gone',
      (tester) async {
    await tester.pumpWidget(_host(0));
    await tester.pumpWidget(_host(1));
    await tester.pump(_at(0.10));
    final a60 = _opacityOfFill(tester);
    await tester.pump(_at(0.20));
    final a180 = _opacityOfFill(tester);
    await tester.pump(_at(0.40));
    final a420 = _opacityOfFill(tester);
    expect(a60, lessThan(a180));
    expect(a180, closeTo(1.0, 1e-3));
    expect(a420, lessThan(0.5));
    final w = NuEmotionPresets.perfect.word;
    expect(w.drift.at(0.7), lessThan(0)); // up
    expect(w.scale.at(0.10), lessThan(w.scale.at(0.30)));
    await tester.pump(_d);
  });

  test('PERFECT preset content matches the brief', () {
    final p = NuEmotionPresets.perfect;
    final theme = _bundle.toThemeData().extension<NuTheme>()!;
    expect(p.shockwaves, hasLength(2));
    expect(p.shockwaves.map((s) => s.color(theme)),
        [theme.primary, theme.gold]); // mint, gold
    expect(p.sparkGroups.map((g) => g.count), [16, 10, 4]);
    expect(p.sparkGroups[0].color(theme), const Color(0xFF4DF8A9));
    expect(p.sparkGroups[1].color(theme), const Color(0xFFFFC83D));
    expect(p.sparkGroups[2].color(theme), const Color(0xFFC6FF3D));
    expect(p.sparkGroups[0].trailPx, greaterThan(0));
    expect(p.word.fill(theme), const Color(0xFF5FE8B5));
    expect(p.word.outline!(theme), const Color(0xFFFFC83D));
    // flash bright@60, weaker@180, gone@420
    final f = p.flash!;
    expect(f.alpha.at(0.10), greaterThan(f.alpha.at(0.30)));
    expect(f.alpha.at(0.70), 0);
  });

  testWidgets('a future emotion is configuration only (no flash/rings)',
      (tester) async {
    final calm = NuEmotionBurstPreset(
      duration: (m) => m.feedback,
      word: NuEmotionPresets.perfect.word,
      // no flash, no shockwaves, one spark group
      sparkGroups: [NuEmotionPresets.perfect.sparkGroups.first],
    );
    await tester.pumpWidget(_host(0, preset: calm));
    await tester.pumpWidget(_host(1, preset: calm));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_text, findsWidgets);
    await tester.pump(_motion.feedback);
    await tester.pump(const Duration(milliseconds: 20));
    expect(_text, findsNothing);
  });

  group('ladder presets', () {
    final theme = _bundle.toThemeData().extension<NuTheme>()!;
    final all = {
      'notBad': NuEmotionPresets.notBad,
      'good': NuEmotionPresets.good,
      'great': NuEmotionPresets.great,
      'perfect': NuEmotionPresets.perfect,
      'unreal': NuEmotionPresets.unreal,
    };

    test('durations: feedback for W1/W2, reward for W3-W5', () {
      expect(all['notBad']!.duration(_motion), _motion.feedback);
      expect(all['good']!.duration(_motion), _motion.feedback);
      for (final k in ['great', 'perfect', 'unreal']) {
        expect(all[k]!.duration(_motion), _motion.reward);
      }
    });

    test('word sizes 0.16/0.18/0.20/0.23/0.26', () {
      expect(all.values.map((p) => p.word.fontFraction),
          [0.16, 0.18, 0.20, 0.23, 0.26]);
    });

    test('W1 mint sparks only', () {
      final p = all['notBad']!;
      expect(p.flash, isNull);
      expect(p.shockwaves, isEmpty);
      expect(p.vignette, isNull);
      expect(p.sparkGroups.single.count, 8);
      expect(p.sparkGroups.single.trailPx, 0);
      expect(p.sparkGroups.single.color(theme), const Color(0xFF4DF8A9));
      expect(p.word.glow!(theme), theme.glowPrimary);
    });

    test('W2 pink sparks, trails, one ring, no flash', () {
      final p = all['good']!;
      expect(p.flash, isNull);
      expect(p.shockwaves, hasLength(1));
      expect(p.sparkGroups.single.count, 12);
      expect(p.sparkGroups.single.trailPx, greaterThan(0));
      expect(p.sparkGroups.single.color(theme), const Color(0xFFFA5B93));
      expect(p.word.glow!(theme), theme.glowTertiary);
    });

    test('W3 gold comets, one ring, soft flash', () {
      final p = all['great']!;
      expect(p.flash, isNotNull);
      expect(p.shockwaves, hasLength(1));
      expect(p.sparkGroups.single.count, 16);
      expect(p.sparkGroups.single.color(theme), const Color(0xFFFFC83D));
      expect(p.word.glow!(theme), theme.glowGold);
      expect(p.flash!.coreAlpha, lessThan(all['perfect']!.flash!.coreAlpha));
    });

    test('W5 three rings, hot flash, vignette, ~1.25x travel, multicolour', () {
      final p = all['unreal']!;
      final w4 = all['perfect']!;
      expect(p.shockwaves, hasLength(3));
      expect(p.flash!.coreAlpha, greaterThan(w4.flash!.coreAlpha));
      expect(
          p.flash!.diameter.at(0.1), greaterThan(w4.flash!.diameter.at(0.1)));
      expect(p.vignette, isNotNull);
      expect(p.vignette!.alpha.at(0.2), greaterThan(0));
      expect(p.vignette!.alpha.at(0.7), 0); // fades out
      expect(p.sparkGroups[0].endMax / w4.sparkGroups[0].endMax,
          closeTo(1.25, 0.06));
      final cyc = p.sparkGroups[0].colorCycle!.map((c) => c(theme)).toSet();
      expect(
          cyc,
          containsAll(
              [theme.primary, theme.tertiary, theme.gold, theme.energy]));
      expect(w4.vignette, isNull); // W4 unchanged
    });

    test('W4 is unchanged (counts / geometry / duration)', () {
      final p = all['perfect']!;
      expect(p.sparkGroups.map((g) => g.count), [16, 10, 4]);
      expect(p.shockwaves, hasLength(2));
      expect(p.word.fontFraction, 0.23);
      expect(p.word.scale.at(0.30), 1.04);
    });

    for (final e in all.entries) {
      testWidgets('${e.key}: plays, clears at the end, reduced motion ok',
          (tester) async {
        final d = e.value.duration(_motion);
        await tester.pumpWidget(_host(0, preset: e.value));
        await tester.pumpWidget(_host(1, preset: e.value));
        await tester.pump(d * 0.3);
        expect(_text, findsWidgets);
        expect(_paint, findsOneWidget);
        await tester.pump(d);
        await tester.pump(const Duration(milliseconds: 20));
        expect(_text, findsNothing);
        expect(_paint, findsNothing);

        await tester.pumpWidget(_host(0, preset: e.value, reduce: true));
        await tester.pumpWidget(_host(1, preset: e.value, reduce: true));
        await tester.pump(d * 0.3);
        expect(_paint, findsNothing);
        expect(_text, findsWidgets);
        await tester.pump(d);
        await tester.pump(const Duration(milliseconds: 20));
        expect(_text, findsNothing);
      });
    }
  });

  // Captures for manual comparison with Figma — only when asked.
  testWidgets('capture frames', (tester) async {
    final dir = Platform.environment['BURST_CAPTURE_DIR'];
    if (dir == null) return;
    for (final e in {
      'w1': NuEmotionPresets.notBad,
      'w2': NuEmotionPresets.good,
      'w3': NuEmotionPresets.great,
      'w4': NuEmotionPresets.perfect,
      'w5': NuEmotionPresets.unreal,
    }.entries) {
      final key = GlobalKey();
      await tester.pumpWidget(_host(0, boundary: key, preset: e.value));
      await tester.pumpWidget(_host(1, boundary: key, preset: e.value));
      var elapsed = Duration.zero;
      final dur = e.value.duration(_motion);
      for (final f in [0.1, 0.3, 0.7, 0.98]) {
        final ms = (dur.inMilliseconds * f).round();
        await tester.pump(Duration(milliseconds: ms) - elapsed);
        elapsed = Duration(milliseconds: ms);
        await tester.runAsync(() async {
          final b =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final img = await b.toImage(pixelRatio: 1);
          final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
          File('$dir/${e.key}_$ms.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
      await tester.pump(_d);
    }
  });
}
