import 'dart:ui' show Color;

import 'nu_emotion_burst.dart';

/// Emotion presets for [NuEmotionBurst]. Each is pure configuration — the
/// renderer never looks at which emotion it is playing. Add the next word
/// here (and map its event at the call site); do not touch the renderer.
abstract final class NuEmotionPresets {
  /// PERFECT — Figma `NuCatch — Teal Glow` nodes 429:1038 (60 ms / t 0.10),
  /// 429:1097 (180 ms / 0.30), 429:1156 (420 ms / 0.70), run over
  /// `NuMotion.reward` (600 ms). Geometry is a fraction of the ring (the
  /// Figma tile's 180-unit ring), so it scales with `NuSizes.ringSize`.
  static final NuEmotionBurstPreset perfect = NuEmotionBurstPreset(
    duration: (motion) => motion.reward,
    word: NuEmotionWordStyle(
      fill: (t) => t.primaryBright, // #5FE8B5
      outline: (t) => t.gold, // #FFC83D
      glow: (t) => t.glowGold,
      fontFraction: 0.23,
      scale: const NuBurstKeys([
        (0.0, 0.55),
        (0.10, 0.87),
        (0.30, 1.04),
        (0.70, 1.06),
        (1.0, 1.2), // slight zoom-out while fading
      ]),
      opacity: const NuBurstKeys([
        (0.0, 0.0),
        (0.10, 0.60),
        (0.30, 1.00),
        (0.70, 0.30),
        (0.88, 0.0), // fast fade-out
        (1.0, 0.0),
      ]),
      reducedOpacity: const NuBurstKeys([
        (0.0, 0.0),
        (0.30, 1.00),
        (0.70, 1.00),
        (1.0, 0.0),
      ]),
      glowAlpha: const NuBurstKeys([
        (0.0, 0.0),
        (0.10, 1.0),
        (0.30, 1.0),
        (0.70, 0.40),
        (0.88, 0.0),
        (1.0, 0.0),
      ]),
      glowBlur: const NuBurstKeys([
        (0.0, 0.55),
        (0.30, 0.55),
        (0.70, 0.88),
        (1.0, 1.10),
      ]),
      drift: const NuBurstKeys([
        (0.0, 0.0),
        (0.30, 0.0),
        (0.70, -0.04),
        (1.0, -0.04),
      ]),
    ),
    // Mint-white: the mint fill pushed toward the surface-white token.
    flash: NuEmotionFlash(
      core: (t) => Color.lerp(t.primaryBright, t.onSurface, 0.6)!,
      mid: (t) => t.primary,
      diameter: const NuBurstKeys([
        (0.0, 0.611),
        (0.10, 0.556),
        (0.30, 0.444),
        (0.50, 0.332),
      ]),
      // Bright at 60 ms, weaker at 180 ms, gone by 50 % (< 420 ms).
      alpha: const NuBurstKeys([(0.0, 1.0), (0.50, 0.0)]),
    ),
    shockwaves: [
      // Outer mint, inner gold (60 ms frame); both fade with the run.
      NuEmotionShockwave(
        color: (t) => t.primary,
        radius: NuBurstKeys.expOut(0.414, 1.1322),
        strokeWidth: 3,
        alpha: const NuBurstKeys([(0.0, 0.9), (0.85, 0.0), (1.0, 0.0)]),
      ),
      NuEmotionShockwave(
        color: (t) => t.gold,
        radius: NuBurstKeys.expOut(0.297, 1.0152),
        strokeWidth: 2.4,
        alpha: const NuBurstKeys([(0.0, 0.9), (0.85, 0.0), (1.0, 0.0)]),
      ),
    ],
    sparkGroups: [
      // 16 mint sparks with short trails.
      NuEmotionSparkGroup(
        count: 16,
        color: (t) => t.primary, // #4DF8A9
        glow: (t) => t.primary,
        dotPx: 7,
        trailPx: 18,
        endMin: 0.619,
        endMax: 0.700,
        startFraction: 0.44,
        dotScale: _dotScale,
        trailScale: _trailScale,
        alpha: _sparkFade,
      ),
      // 10 small gold sparks.
      NuEmotionSparkGroup(
        count: 10,
        color: (t) => t.gold, // #FFC83D
        glow: (t) => t.gold,
        dotPx: 3.5,
        endMin: 0.447,
        endMax: 0.447,
        startFraction: 0.45,
        dotScale: _dotScale,
        trailScale: _trailScale,
        alpha: _sparkFade,
      ),
      // 4 lime accents on the diagonals.
      NuEmotionSparkGroup(
        count: 4,
        color: (t) => t.energy, // #C6FF3D
        glow: (t) => t.energy,
        dotPx: 5,
        trailPx: 12,
        endMin: 0.748,
        endMax: 0.748,
        startFraction: 0.44,
        angleOffset: 0.7853981633974483, // 45°
        dotScale: _dotScale,
        trailScale: _trailScale,
        alpha: _sparkFade,
      ),
    ],
  );

  // ---- W1..W3, W5 ---------------------------------------------------------
  // Same shared word timeline as PERFECT (Figma frames at 10/30/70 %); only
  // the configuration differs. Geometry measured from node 429:768's frames.

  static NuEmotionWordStyle _word({
    required NuColorOf fill,
    required NuColorOf glow,
    NuColorOf? outline,
    required double fontFraction,
    double glowBoost = 1.0,
  }) {
    final base = perfect.word;
    return NuEmotionWordStyle(
      fill: fill,
      outline: outline,
      glow: glow,
      fontFraction: fontFraction,
      scale: base.scale,
      opacity: base.opacity,
      reducedOpacity: base.reducedOpacity,
      glowAlpha: NuBurstKeys([
        for (final (t, v) in base.glowAlpha.keys) (t, v * glowBoost),
      ]),
      glowBlur: base.glowBlur,
      drift: base.drift,
    );
  }

  /// Soft ring fading with the run (alpha includes the fade-out).
  static NuEmotionShockwave _ring(NuColorOf color, double from, double to,
          {double width = 3}) =>
      NuEmotionShockwave(
        color: color,
        radius: NuBurstKeys.expOut(from, to),
        strokeWidth: width,
        alpha: const NuBurstKeys([(0.0, 0.9), (0.85, 0.0), (1.0, 0.0)]),
      );

  /// W1 NOT BAD — streak 2, `NuMotion.feedback`: eight mint sparks only.
  static final NuEmotionBurstPreset notBad = NuEmotionBurstPreset(
    duration: (motion) => motion.feedback,
    word: _word(
      fill: (t) => t.primary,
      glow: (t) => t.glowPrimary,
      fontFraction: 0.16,
    ),
    sparkGroups: [
      NuEmotionSparkGroup(
        count: 8,
        color: (t) => t.primary,
        glow: (t) => t.primary,
        dotPx: 5,
        endMin: 0.615,
        endMax: 0.722,
        startFraction: 0.44,
        dotScale: _dotScale,
        trailScale: _trailScale,
        alpha: _sparkFade,
      ),
    ],
  );

  /// W2 GOOD — streak 3, `NuMotion.feedback`: twelve pink sparks with short
  /// trails and one pink shockwave.
  static final NuEmotionBurstPreset good = NuEmotionBurstPreset(
    duration: (motion) => motion.feedback,
    word: _word(
      fill: (t) => t.tertiary,
      glow: (t) => t.glowTertiary,
      fontFraction: 0.18,
    ),
    shockwaves: [_ring((t) => t.tertiary, 0.414, 1.1322)],
    sparkGroups: [
      NuEmotionSparkGroup(
        count: 12,
        color: (t) => t.tertiary,
        glow: (t) => t.tertiary,
        dotPx: 7,
        trailPx: 8,
        endMin: 0.625,
        endMax: 0.697,
        startFraction: 0.44,
        dotScale: _dotScale,
        trailScale: _trailScale,
        alpha: _sparkFade,
      ),
    ],
  );

  /// W3 GREAT — streak 4, `NuMotion.reward`: sixteen gold comet sparks, one
  /// gold shockwave and a soft centre flash.
  static final NuEmotionBurstPreset great = NuEmotionBurstPreset(
    duration: (motion) => motion.reward,
    word: _word(
      fill: (t) => t.gold,
      glow: (t) => t.glowGold,
      fontFraction: 0.20,
    ),
    flash: NuEmotionFlash(
      core: (t) => t.onSurface,
      mid: (t) => t.gold,
      diameter: const NuBurstKeys([
        (0.0, 0.428),
        (0.10, 0.389),
        (0.30, 0.311),
        (0.50, 0.232),
      ]),
      alpha: const NuBurstKeys([(0.0, 1.0), (0.50, 0.0)]),
      coreAlpha: 0.55,
      midAlpha: 0.35,
    ),
    shockwaves: [_ring((t) => t.gold, 0.414, 1.1322)],
    sparkGroups: [
      NuEmotionSparkGroup(
        count: 16,
        color: (t) => t.gold,
        glow: (t) => t.gold,
        dotPx: 7,
        trailPx: 18,
        endMin: 0.636,
        endMax: 0.716,
        startFraction: 0.44,
        dotScale: _dotScale,
        trailScale: _trailScale,
        alpha: _sparkFade,
      ),
    ],
  );

  /// W5 UNREAL — streak 10, then every +5, `NuMotion.reward`. PERFECT's
  /// word treatment with a stronger glow, multicolour sparks travelling
  /// ~1.25× PERFECT's radius, three shockwaves, a hot flash and a subtle
  /// gold edge wash.
  static final NuEmotionBurstPreset unreal = NuEmotionBurstPreset(
    duration: (motion) => motion.reward,
    word: _word(
      fill: (t) => t.primaryBright,
      outline: (t) => t.gold,
      glow: (t) => t.glowGold,
      fontFraction: 0.26,
      glowBoost: 1.19,
    ),
    flash: NuEmotionFlash(
      core: (t) => Color.lerp(t.primaryBright, t.onSurface, 0.6)!,
      mid: (t) => t.gold,
      diameter: const NuBurstKeys([
        (0.0, 0.794),
        (0.10, 0.723),
        (0.30, 0.577),
        (0.50, 0.432),
      ]),
      alpha: const NuBurstKeys([(0.0, 1.0), (0.50, 0.0)]),
      coreAlpha: 1.0,
      midAlpha: 0.65,
    ),
    vignette: NuEmotionVignette(
      color: (t) => t.gold,
      alpha: const NuBurstKeys(
          [(0.0, 0.0), (0.10, 0.2), (0.30, 0.2), (0.60, 0.0)]),
    ),
    shockwaves: [
      _ring((t) => t.primary, 0.3924, 1.2903),
      _ring((t) => t.gold, 0.2454, 1.1433),
      _ring((t) => t.tertiary, 0.0984, 0.9963),
    ],
    sparkGroups: [
      // Multicolour primary wave: gold, mint, pink, gold, lime.
      NuEmotionSparkGroup(
        count: 16,
        color: (t) => t.gold,
        colorCycle: [
          (t) => t.gold,
          (t) => t.primary,
          (t) => t.tertiary,
          (t) => t.gold,
          (t) => t.energy,
        ],
        glow: (t) => t.gold,
        dotPx: 7,
        trailPx: 22,
        endMin: 0.798,
        endMax: 0.907,
        startFraction: 0.32,
        dotScale: _dotScale,
        trailScale: _trailScale,
        alpha: _sparkFade,
      ),
      NuEmotionSparkGroup(
        count: 10,
        color: (t) => t.primaryBright,
        colorCycle: [(t) => t.gold, (t) => t.energy],
        glow: (t) => t.gold,
        dotPx: 3.5,
        endMin: 0.510,
        endMax: 0.510,
        startFraction: 0.32,
        dotScale: _dotScale,
        trailScale: _trailScale,
        alpha: _sparkFade,
      ),
      NuEmotionSparkGroup(
        count: 4,
        color: (t) => t.energy,
        glow: (t) => t.energy,
        dotPx: 5,
        trailPx: 12,
        endMin: 0.940,
        endMax: 0.940,
        startFraction: 0.32,
        angleOffset: 0.7853981633974483, // 45°
        dotScale: _dotScale,
        trailScale: _trailScale,
        alpha: _sparkFade,
      ),
    ],
  );

  // Constant to t = 0.30, then shrinking (extrapolated past 0.70).
  static const _dotScale = NuBurstKeys([(0.0, 1.0), (0.30, 1.0), (0.70, 0.70)]);
  static const _trailScale =
      NuBurstKeys([(0.0, 1.0), (0.30, 1.0), (0.70, 0.60)]);
  // Solid and saturated to the peak, dim by 70 %, gone by 90 %.
  static const _sparkFade = NuBurstKeys(
      [(0.0, 1.0), (0.30, 1.0), (0.70, 0.3), (0.9, 0.0), (1.0, 0.0)]);
}
