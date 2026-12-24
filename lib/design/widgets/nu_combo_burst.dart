import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/nu_reduce_motion.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';

// ===========================================================================
// Shape constants — spec `.agents/specs/combo-word-bursts-ui-spec.md`,
// "Figma-wins revision (2026-12-15)" R1..R8. This is the ONE documented
// private constants block (R8): geometry/timing *shape* only. Colours come
// exclusively from `NuTheme`, durations from `NuMotion.feedback`/`reward`
// (rule R13). `t` is the controller value (a fraction of the run duration
// `D`); radii are fractions of `ringSize` (`R`) unless the name ends in `Px`
// (fixed logical px, not scaled by `R`). Keyframe lists are `(t, value)`
// pairs, interpolated piecewise-linearly (`_lerpKeys`).
// ===========================================================================

/// Piecewise-linear keyframes `(t, value)`, `t` ascending.
typedef _Keys = List<(double, double)>;

// --- R1 / R4: word layer ---------------------------------------------------

/// Word font size as a fraction of `R`, W1..W5 (confirmed by Figma).
const List<double> _kWordFractions = [0.16, 0.18, 0.20, 0.23, 0.26];

/// Word width cap (pre-scale), fraction of `R` (R1: was 0.96).
const double _kWordCap = 1.04;

/// Word scale envelope (R1): no overshoot above 1.06.
const _Keys _kScaleKeys = [
  (0.0, 0.55),
  (0.10, 0.87),
  (0.30, 1.04),
  (0.70, 1.06),
  (1.0, 1.06),
];

/// Word fill (and outline) alpha, full motion (R1).
const _Keys _kOpacityKeys = [
  (0.0, 0.0),
  (0.10, 0.60),
  (0.30, 1.00),
  (0.70, 0.40),
  (1.0, 0.0),
];

/// Word fill (and outline) alpha, reduce motion (R4).
const _Keys _kReduceOpacityKeys = [
  (0.0, 0.0),
  (0.10, 0.45),
  (0.30, 1.00),
  (0.70, 0.35),
  (1.0, 0.0),
];

/// Text-shadow alpha factor, independent of the fill alpha (R1).
const _Keys _kGlowAlphaKeys = [
  (0.0, 0.0),
  (0.10, 1.0),
  (0.30, 1.0),
  (0.70, 0.60),
  (1.0, 0.0),
];

/// Text-shadow blur as a multiple of the unscaled base font size (R1;
/// the t = 1 value is an extrapolation).
const _Keys _kGlowBlurKeys = [
  (0.0, 0.55),
  (0.30, 0.55),
  (0.70, 0.88),
  (1.0, 1.10),
];

/// Upward drift of the word, fraction of `R` (R1).
const _Keys _kDriftKeys = [
  (0.0, 0.0),
  (0.30, 0.0),
  (0.70, -0.04),
  (1.0, -0.04),
];

/// W5 UNREAL multiplies its `glowGold` shadow alpha by this (R1/R3).
const double _kUnrealGlowAlpha = 1.19;

/// W4/W5 gold outline stroke width, × base font size (unmeasured, kept).
const double _kOutlineWidth = 0.08;

// --- R2: full (Regular) particles, rings, flash -----------------------------

/// Growth law `G(t) = (1 − e^(−k t)) / (1 − e^(−k))` for every moving
/// element; `r(t) = rEnd × (s0 + (1 − s0) × G(t))`.
const double _kGrowthK = 3.91;

/// Fraction of the end radius already reached at t = 0.
const double _kS0 = 0.44; // W1..W4 sparks + W4 diagonal accents
const double _kS0Unreal = 0.32; // W5 sparks, crackle, diagonal accents
const double _kCrackleS0Perfect = 0.45; // W4 crackle

/// Spark dot-size / trail-length factors over time (R2): constant until
/// 0.30, then shrinking; extrapolated past 0.70 on the same slope.
const _Keys _kDotFactorKeys = [(0.0, 1.0), (0.30, 1.0), (0.70, 0.70)];
const _Keys _kTrailFactorKeys = [(0.0, 1.0), (0.30, 1.0), (0.70, 0.60)];

/// Crackle wave and diagonal-accent dot geometry (R2), fixed px.
const double _kCrackleDotPx = 3.5;
const double _kDiagonalDotPx = 5;
const double _kDiagonalTrailPx = 12;

/// Shockwave stroke widths (outermost first) and peak alpha — unmeasured,
/// kept from the previous painter; ring alpha is `_kRingAlpha × (1 − t)`.
const List<double> _kRingWidths = [2.2, 1.4, 1.0];
const double _kRingAlpha = 0.55;

/// Centre-flash diameter as a fraction of `K × R` (R2), extrapolated past
/// 0.30; the flash fades linearly to nothing by [_kFlashFadeEnd].
const _Keys _kFlashDiameterKeys = [(0.0, 0.611), (0.10, 0.556), (0.30, 0.444)];
const double _kFlashFadeEnd = 0.50;

/// Twinkle shimmer on each particle (unmeasured, kept).
const double _kTwinkleBase = 0.7;
const double _kTwinkleDepth = 0.3;
const double _kTwinkleRate = 10;

/// Spark glow-dot radius as a multiple of the dot radius (kept).
const double _kGlowDotScale = 2.6;
const double _kGlowDotAlpha = 0.4;
const double _kTrailAlpha = 0.35;

/// Regular burst canvas edge, × `R` (R2: was 2.2) — covers the W5 ring at
/// t = 1 (1.272 R) and the 0.94 R diagonal dots plus their glow.
const double _kRegularCanvas = 2.7;

// --- R6: compact (Pick Right) ----------------------------------------------

/// Compact sparks: 0.20 R at t = 0, easing out to 0.4167 R by t = 0.30,
/// then holding.
const double _kCompactSparkStart = 0.20;
const double _kCompactSparkEnd = 0.4167;
const double _kCompactSettle = 0.30;

/// Compact ring 1: `0.15 ×` its t = 0.30 radius at t = 0, easing out to
/// 0.478 R by 0.30, then linear to 0.489 R at 0.70 and holding (so the
/// outermost stroke never passes 0.5 R). Ring 2 sits 0.072 R inside it.
const double _kCompactRingStartFactor = 0.15;
const double _kCompactRing1Peak = 0.478;
const double _kCompactRing1Late = 0.489;
const double _kCompactRingLateT = 0.70;
const double _kCompactRingSpacing = 0.072;

/// Compact spark dot: 5 px until 0.30, 4 px at 0.70 (factor 0.80).
const _Keys _kCompactDotFactorKeys = [(0.0, 1.0), (0.30, 1.0), (0.70, 0.80)];
const double _kCompactDotPx = 5;
const double _kCompactTrailPx = 10;

// --- Curves (spec §1): `NuMotion` has no burst-curve slot, so — same
// precedent as `NuGameplayScreen`'s zoom-out/combo pulse — the compact
// expansion (unmeasured before t = 0.30) uses a Material curve directly.
const Curve _kCompactRiseCurve = Curves.easeOut;

/// Piecewise-linear interpolation through [keys]. Outside the keyed range
/// the end value holds, unless [extrapolate] continues the end segment.
double _lerpKeys(_Keys keys, double t, {bool extrapolate = false}) {
  final first = keys.first;
  final last = keys.last;
  if (t <= first.$1 && !extrapolate) return first.$2;
  if (t >= last.$1 && !extrapolate) return last.$2;
  var i = 0;
  if (t >= last.$1) {
    i = keys.length - 2;
  } else if (t > first.$1) {
    while (i < keys.length - 2 && t > keys[i + 1].$1) {
      i++;
    }
  }
  final (t0, v0) = keys[i];
  final (t1, v1) = keys[i + 1];
  if (t1 == t0) return v1;
  return v0 + (v1 - v0) * (t - t0) / (t1 - t0);
}

/// The five word tiers (W1..W5) of a Combo Word Burst. `lib/design/` owns its
/// own enum — the wired adapter maps the app's milestone enum onto this one,
/// so the catalog never imports helpers or BLoC types.
enum NuComboBurstTier { notBad, good, great, perfect, unreal }

/// Centre-flash strength of a preset (spec §4 / R2).
enum NuComboBurstFlash { none, soft, full, hot }

/// Pure-data geometry preset for one `(tier, compact)` pair (spec §4, with
/// the radii of R2 / R6). Radii are fractions of `ringSize` (`R`); dot and
/// trail sizes are fixed logical px.
@immutable
class NuComboBurstPreset {
  /// Pick Right reduced preset (R6 laws instead of R2's).
  final bool compact;

  /// Primary-wave spark count.
  final int sparkCount;

  /// Crackle-wave dot count (W4/W5 Regular: 10, 36° apart, no trail).
  final int crackleCount;

  /// Diagonal "energy accent" dot count (W4/W5 Regular: 4, at 45° + k·90°).
  final int diagonalCount;

  /// Number of concentric shockwave rings (0..3).
  final int ringCount;
  final NuComboBurstFlash flash;

  /// Primary-wave spark dot diameter / trail length at t ≤ 0.30 (px; 0
  /// trail = none).
  final double sparkDotPx;
  final double trailPx;

  /// Primary-wave spark end-radius range (× R). Sparks cycle through four
  /// evenly spaced radii inside it.
  final double sparkEndMin;
  final double sparkEndMax;

  /// Fraction of the end radius reached at t = 0 (sparks + diagonal dots).
  final double s0;

  /// Crackle end radius (× R) and its own `s0`.
  final double crackleEnd;
  final double crackleS0;

  /// Diagonal accent end radius (× R).
  final double diagonalEnd;

  /// Ring 1 (outermost) fit `r1(t) = R × (ringA − ringB × e^(−3.91 t))`
  /// and the constant spacing between concentric rings (× R).
  final double ringA;
  final double ringB;
  final double ringSpacing;

  /// Sigma of each particle's glow-dot blur (logical px).
  final double glowBlurSigma;

  const NuComboBurstPreset({
    required this.compact,
    required this.sparkCount,
    required this.crackleCount,
    required this.diagonalCount,
    required this.ringCount,
    required this.flash,
    required this.sparkDotPx,
    required this.trailPx,
    required this.sparkEndMin,
    required this.sparkEndMax,
    required this.s0,
    this.crackleEnd = 0,
    this.crackleS0 = 0,
    this.diagonalEnd = 0,
    this.ringA = 0,
    this.ringB = 0,
    this.ringSpacing = 0,
    required this.glowBlurSigma,
  });

  /// `G(t)` of R2 — 0 at t = 0, 1 at t = 1.
  static double growth(double t) =>
      (1 - math.exp(-_kGrowthK * t)) / (1 - math.exp(-_kGrowthK));

  /// Flash size factor `K` (R2): 0.7 / 1.0 / 1.3 for soft / full / hot.
  double get flashFactor => switch (flash) {
        NuComboBurstFlash.none => 0,
        NuComboBurstFlash.soft => 0.7,
        NuComboBurstFlash.full => 1.0,
        NuComboBurstFlash.hot => 1.3,
      };

  /// Radius (× R) at [t] of a particle whose end radius is [end] (× R).
  /// Full: `end × (s0 + (1 − s0) × G(t))` with [particleS0] (defaults to
  /// [s0]). Compact: eases from 0.20 R to [end] by t = 0.30, then holds.
  double radiusAt(double end, double t, {double? particleS0}) {
    final c = t.clamp(0.0, 1.0);
    if (compact) {
      final p = _kCompactRiseCurve.transform((c / _kCompactSettle).clamp(0, 1));
      return _kCompactSparkStart + (end - _kCompactSparkStart) * p;
    }
    final s = particleS0 ?? s0;
    return end * (s + (1 - s) * growth(c));
  }

  /// Radius (× R) of concentric ring [k] (0 = outermost) at [t]; ≤ 0 means
  /// not drawn.
  double ringRadius(int k, double t) {
    final c = t.clamp(0.0, 1.0);
    if (compact) {
      final double r1;
      if (c < _kCompactSettle) {
        const start = _kCompactRingStartFactor * _kCompactRing1Peak;
        r1 = start +
            (_kCompactRing1Peak - start) *
                _kCompactRiseCurve.transform(c / _kCompactSettle);
      } else if (c < _kCompactRingLateT) {
        r1 = _kCompactRing1Peak +
            (_kCompactRing1Late - _kCompactRing1Peak) *
                (c - _kCompactSettle) /
                (_kCompactRingLateT - _kCompactSettle);
      } else {
        r1 = _kCompactRing1Late;
      }
      return r1 - k * _kCompactRingSpacing;
    }
    return ringA - ringB * math.exp(-_kGrowthK * c) - k * ringSpacing;
  }

  /// Centre-flash diameter (× R) at [t] (R2) — shrinks; 0 without a flash.
  double flashDiameter(double t) {
    if (flash == NuComboBurstFlash.none) return 0;
    return flashFactor * _lerpKeys(_kFlashDiameterKeys, t, extrapolate: true);
  }

  /// Dot-size factor at [t] (R2 / R6); extrapolated past 0.70.
  double dotFactor(double t) => math.max(
      0,
      _lerpKeys(compact ? _kCompactDotFactorKeys : _kDotFactorKeys, t,
          extrapolate: t > 0.30));

  /// Trail-length factor at [t] (R2); extrapolated past 0.70.
  double trailFactor(double t) =>
      math.max(0, _lerpKeys(_kTrailFactorKeys, t, extrapolate: t > 0.30));

  /// Farthest painted point from the burst centre over the whole run, in
  /// logical px for a ring of [ringSize] — particle cores (centre + half the
  /// dot) and the outermost ring (+ half its stroke). Glow halos are not
  /// included (the compact `ClipOval` covers those).
  double maxExtent(double ringSize) {
    var extent = 0.0;
    for (var i = 0; i <= 100; i++) {
      final t = i / 100;
      if (sparkCount > 0) {
        extent = math.max(
            extent,
            radiusAt(sparkEndMax, t) * ringSize +
                sparkDotPx * dotFactor(t) / 2);
      }
      if (crackleCount > 0) {
        extent = math.max(
            extent,
            radiusAt(crackleEnd, t, particleS0: crackleS0) * ringSize +
                _kCrackleDotPx * dotFactor(t) / 2);
      }
      if (diagonalCount > 0) {
        extent = math.max(
            extent,
            radiusAt(diagonalEnd, t) * ringSize +
                _kDiagonalDotPx * dotFactor(t) / 2);
      }
      if (ringCount > 0) {
        extent = math.max(
            extent, ringRadius(0, t) * ringSize + _kRingWidths.first / 2);
      }
    }
    return extent;
  }
}

/// Full (Regular) presets, W1..W5 — spec §4 counts with R2 geometry.
const List<NuComboBurstPreset> _kFullPresets = [
  // W1 NOT BAD
  NuComboBurstPreset(
    compact: false,
    sparkCount: 8,
    crackleCount: 0,
    diagonalCount: 0,
    ringCount: 0,
    flash: NuComboBurstFlash.none,
    sparkDotPx: 5,
    trailPx: 0,
    sparkEndMin: 0.615,
    sparkEndMax: 0.722,
    s0: _kS0,
    glowBlurSigma: 5,
  ),
  // W2 GOOD
  NuComboBurstPreset(
    compact: false,
    sparkCount: 12,
    crackleCount: 0,
    diagonalCount: 0,
    ringCount: 1,
    flash: NuComboBurstFlash.none,
    sparkDotPx: 6,
    trailPx: 8,
    sparkEndMin: 0.625,
    sparkEndMax: 0.697,
    s0: _kS0,
    ringA: 1.1322,
    ringB: 0.7183,
    ringSpacing: 0.117,
    glowBlurSigma: 5,
  ),
  // W3 GREAT
  NuComboBurstPreset(
    compact: false,
    sparkCount: 16,
    crackleCount: 0,
    diagonalCount: 0,
    ringCount: 1,
    flash: NuComboBurstFlash.soft,
    sparkDotPx: 6,
    trailPx: 18,
    sparkEndMin: 0.636,
    sparkEndMax: 0.716,
    s0: _kS0,
    ringA: 1.1322,
    ringB: 0.7183,
    ringSpacing: 0.117,
    glowBlurSigma: 5,
  ),
  // W4 PERFECT — 16 + 10 crackle + 4 diagonal accents.
  NuComboBurstPreset(
    compact: false,
    sparkCount: 16,
    crackleCount: 10,
    diagonalCount: 4,
    ringCount: 2,
    flash: NuComboBurstFlash.full,
    sparkDotPx: 6,
    trailPx: 18,
    sparkEndMin: 0.619,
    sparkEndMax: 0.700,
    s0: _kS0,
    crackleEnd: 0.447,
    crackleS0: _kCrackleS0Perfect,
    diagonalEnd: 0.748,
    ringA: 1.1322,
    ringB: 0.7183,
    ringSpacing: 0.117,
    glowBlurSigma: 5,
  ),
  // W5 UNREAL — sparks end ~1.29× W4's; rings extend 1.25× past the ring.
  NuComboBurstPreset(
    compact: false,
    sparkCount: 16,
    crackleCount: 10,
    diagonalCount: 4,
    ringCount: 3,
    flash: NuComboBurstFlash.hot,
    sparkDotPx: 6,
    trailPx: 22,
    sparkEndMin: 0.798,
    sparkEndMax: 0.907,
    s0: _kS0Unreal,
    crackleEnd: 0.510,
    crackleS0: _kS0Unreal,
    diagonalEnd: 0.940,
    ringA: 1.2903,
    ringB: 0.8979,
    ringSpacing: 0.147,
    glowBlurSigma: 5,
  ),
];

/// Compact (Pick Right) presets, W1..W5 — spec §4 counts / trail kinds with
/// R6 geometry: every tier shares the same radii, no flash, no crackle, no
/// diagonal accents, at most 2 rings.
const List<NuComboBurstPreset> _kCompactPresets = [
  NuComboBurstPreset(
    compact: true,
    sparkCount: 4,
    crackleCount: 0,
    diagonalCount: 0,
    ringCount: 0,
    flash: NuComboBurstFlash.none,
    sparkDotPx: _kCompactDotPx,
    trailPx: 0,
    sparkEndMin: _kCompactSparkEnd,
    sparkEndMax: _kCompactSparkEnd,
    s0: 0,
    glowBlurSigma: 3,
  ),
  NuComboBurstPreset(
    compact: true,
    sparkCount: 6,
    crackleCount: 0,
    diagonalCount: 0,
    ringCount: 1,
    flash: NuComboBurstFlash.none,
    sparkDotPx: _kCompactDotPx,
    trailPx: 0,
    sparkEndMin: _kCompactSparkEnd,
    sparkEndMax: _kCompactSparkEnd,
    s0: 0,
    glowBlurSigma: 3,
  ),
  NuComboBurstPreset(
    compact: true,
    sparkCount: 6,
    crackleCount: 0,
    diagonalCount: 0,
    ringCount: 1,
    flash: NuComboBurstFlash.none,
    sparkDotPx: _kCompactDotPx,
    trailPx: _kCompactTrailPx,
    sparkEndMin: _kCompactSparkEnd,
    sparkEndMax: _kCompactSparkEnd,
    s0: 0,
    glowBlurSigma: 3,
  ),
  NuComboBurstPreset(
    compact: true,
    sparkCount: 8,
    crackleCount: 0,
    diagonalCount: 0,
    ringCount: 2,
    flash: NuComboBurstFlash.none,
    sparkDotPx: _kCompactDotPx,
    trailPx: _kCompactTrailPx,
    sparkEndMin: _kCompactSparkEnd,
    sparkEndMax: _kCompactSparkEnd,
    s0: 0,
    glowBlurSigma: 3,
  ),
  NuComboBurstPreset(
    compact: true,
    sparkCount: 10,
    crackleCount: 0,
    diagonalCount: 0,
    ringCount: 2,
    flash: NuComboBurstFlash.none,
    sparkDotPx: _kCompactDotPx,
    trailPx: _kCompactTrailPx,
    sparkEndMin: _kCompactSparkEnd,
    sparkEndMax: _kCompactSparkEnd,
    s0: 0,
    glowBlurSigma: 3,
  ),
];

/// Session-stable particle lists, one per `(tier, compact)` preset, built
/// once per process from a fixed seed (R19 hygiene: never re-rolled per play
/// or per build, so goldens and the compact-bounds test are deterministic).
final Map<String, List<_Spark>> _sparkCache = {};

List<_Spark> _sparksFor(NuComboBurstTier tier, bool compact) {
  return _sparkCache.putIfAbsent('${tier.index}-$compact', () {
    final preset = NuComboBurst.presetFor(tier, compact: compact);
    final rnd = math.Random(11);
    final sparks = <_Spark>[];

    // Primary wave: evenly spaced angles; end radii cycle through four
    // evenly spaced values inside the preset's range (R2).
    final n = preset.sparkCount;
    final span = preset.sparkEndMax - preset.sparkEndMin;
    for (var i = 0; i < n; i++) {
      sparks.add(_Spark(
        angle: (i / n) * 2 * math.pi,
        end: preset.sparkEndMin + span * (i % 4) / 3,
        s0: preset.s0,
        dotPx: preset.sparkDotPx,
        trailPx: preset.trailPx,
        phase: rnd.nextDouble() * math.pi * 2,
        tint: _primaryTint(tier, i),
      ));
    }

    // Crackle wave: 36° apart, no trail, visible from the start (R2).
    final c = preset.crackleCount;
    for (var i = 0; i < c; i++) {
      sparks.add(_Spark(
        angle: (i / c) * 2 * math.pi,
        end: preset.crackleEnd,
        s0: preset.crackleS0,
        dotPx: _kCrackleDotPx,
        trailPx: 0,
        phase: rnd.nextDouble() * math.pi * 2,
        tint: _crackleTint(tier, i),
      ));
    }

    // Diagonal energy accents at 45 / 135 / 225 / 315° (R2).
    final d = preset.diagonalCount;
    for (var i = 0; i < d; i++) {
      sparks.add(_Spark(
        angle: math.pi / 4 + i * math.pi / 2,
        end: preset.diagonalEnd,
        s0: preset.s0,
        dotPx: _kDiagonalDotPx,
        trailPx: _kDiagonalTrailPx,
        phase: rnd.nextDouble() * math.pi * 2,
        tint: _SparkTint.energy,
      ));
    }
    return List.unmodifiable(sparks);
  });
}

/// W5's primary-wave round-robin across the whole ladder (spec §4).
const List<_SparkTint> _kLadderTints = [
  _SparkTint.gold,
  _SparkTint.primary,
  _SparkTint.tertiary,
  _SparkTint.gold,
  _SparkTint.energy,
];

_SparkTint _primaryTint(NuComboBurstTier tier, int i) {
  switch (tier) {
    case NuComboBurstTier.notBad:
      return _SparkTint.primary;
    case NuComboBurstTier.good:
      return _SparkTint.tertiary;
    case NuComboBurstTier.great:
      return _SparkTint.gold;
    case NuComboBurstTier.perfect:
      return i % 4 == 0 ? _SparkTint.bright : _SparkTint.gold;
    case NuComboBurstTier.unreal:
      return i % 4 == 0
          ? _SparkTint.bright
          : _kLadderTints[i % _kLadderTints.length];
  }
}

_SparkTint _crackleTint(NuComboBurstTier tier, int i) {
  if (tier == NuComboBurstTier.unreal) {
    return i.isEven ? _SparkTint.bright : _SparkTint.energy;
  }
  return i % 3 == 0 ? _SparkTint.energy : _SparkTint.gold;
}

/// One-shot Combo Word Burst — idea 2026-12-14-02
/// (`docs/marketing-ideas/reports/2026-12-14-02-combo-word-bursts.md`, spec
/// `.agents/specs/combo-word-bursts-ui-spec.md`, "Figma-wins revision"). A
/// short emotional word ("NOT BAD" → "GOOD" → "GREAT" → "PERFECT" →
/// "UNREAL") that explodes over the number ring with a tier-scaled flash /
/// shockwave / spark burst, and is gone in ≤ `NuMotion.reward` — felt, not
/// read. W5 UNREAL gets a stronger word glow (no screen-edge glow).
///
/// Purely presentational: plays once each time [playToken] changes (never on
/// mount), latching [tier]/[word]/[compact]/reduce-motion at that moment so
/// a later rebuild can't alter a burst in flight. Renders nothing before the
/// first bump, at t = 0, at t = 1 and after a run. Its own root is
/// `ExcludeSemantics` + `IgnorePointer`; it takes whatever box the host gives
/// it and never affects layout.
///
/// [compact] is the Pick Right reduced preset: everything clamped inside
/// the ring radius (plus a `ClipOval` safety net), `NuMotion.feedback` for
/// every tier. Under `MediaQuery.disableAnimations` it is a plain word
/// opacity fade over the same duration — no particles, scale, drift or
/// shadow.
class NuComboBurst extends StatefulWidget {
  final int playToken;
  final NuComboBurstTier tier;

  /// Already-localized, title-case word (uppercased here for display). An
  /// empty word omits the word layer.
  final String word;
  final bool compact;

  /// Ring diameter the burst is sized from (`NuSizes.ringSize`).
  final double ringSize;

  const NuComboBurst({
    super.key,
    required this.playToken,
    required this.tier,
    required this.word,
    required this.ringSize,
    this.compact = false,
  });

  /// The geometry preset for [tier] (spec §4, R2 / R6).
  static NuComboBurstPreset presetFor(NuComboBurstTier tier,
          {required bool compact}) =>
      (compact ? _kCompactPresets : _kFullPresets)[tier.index];

  /// Burst duration `D` (spec §2): `feedback` for every compact tier and for
  /// W1/W2, `reward` for W3–W5 in Regular.
  static Duration durationFor(NuComboBurstTier tier,
      {required bool compact, required NuMotion motion}) {
    if (compact) return motion.feedback;
    return tier.index <= NuComboBurstTier.good.index
        ? motion.feedback
        : motion.reward;
  }

  /// Regular-mode burst canvas edge as a multiple of `ringSize` (R2) — the
  /// host's `OverflowBox` dimension.
  static const double regularCanvasFraction = _kRegularCanvas;

  /// Word font size as a fraction of `ringSize` (R1).
  static double wordFraction(NuComboBurstTier tier) =>
      _kWordFractions[tier.index];

  /// Word width cap (pre-scale) as a fraction of `ringSize` (R1).
  static const double wordCapFraction = _kWordCap;

  /// Word fill/outline alpha at burst progress [t] (R1 / R4). 0 at both
  /// ends by construction.
  static double wordOpacity(double t, {required bool reduceMotion}) {
    if (t <= 0 || t >= 1) return 0;
    return _lerpKeys(reduceMotion ? _kReduceOpacityKeys : _kOpacityKeys, t)
        .clamp(0.0, 1.0);
  }

  /// Word scale at burst progress [t] (R1): 0.55 → 0.87 → 1.04 → 1.06,
  /// never above 1.06. Reduce motion holds 1.0 (not applied here).
  static double wordScale(double t) =>
      _lerpKeys(_kScaleKeys, t.clamp(0.0, 1.0));

  /// Word upward drift at [t] as a fraction of `ringSize` (R1).
  static double wordDrift(double t) =>
      _lerpKeys(_kDriftKeys, t.clamp(0.0, 1.0));

  /// Text-shadow alpha factor at [t] (R1) — separate from the fill alpha.
  static double glowAlphaFactor(double t) {
    if (t <= 0 || t >= 1) return 0;
    return _lerpKeys(_kGlowAlphaKeys, t);
  }

  /// Text-shadow blur at [t] as a multiple of the unscaled font size (R1).
  static double glowBlurFactor(double t) =>
      _lerpKeys(_kGlowBlurKeys, t.clamp(0.0, 1.0));

  /// Multiplier on the tier glow colour's alpha (R1/R3): 1.19 for W5
  /// UNREAL, 1.0 otherwise.
  static double glowAlphaMultiplier(NuComboBurstTier tier) =>
      tier == NuComboBurstTier.unreal ? _kUnrealGlowAlpha : 1.0;

  @override
  State<NuComboBurst> createState() => _NuComboBurstState();
}

class _NuComboBurstState extends State<NuComboBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  /// True only while a run is in flight — the controller rests at 1.0 after
  /// finishing, so this (not the painter alone) guarantees nothing at t = 1.
  bool _active = false;

  // Snapshot taken at play time (spec §2 "Latch at play time").
  NuComboBurstTier _tier = NuComboBurstTier.notBad;
  String _word = '';
  bool _compact = false;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _active = false);
        }
      });
  }

  @override
  void didUpdateWidget(covariant NuComboBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playToken != widget.playToken) _play();
  }

  void _play() {
    _tier = widget.tier;
    _word = widget.word;
    _compact = widget.compact;
    _reduceMotion = nuReduceMotion(context);
    final motion = Theme.of(context).extension<NuMotion>()!;
    _controller.duration =
        NuComboBurst.durationFor(_tier, compact: _compact, motion: motion);
    _active = true;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: !_active
            ? const SizedBox.shrink()
            : AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => _buildFrame(context),
              ),
      ),
    );
  }

  Widget _buildFrame(BuildContext context) {
    final t = _controller.value;
    if (t <= 0 || t >= 1) return const SizedBox.shrink();
    final theme = Theme.of(context).extension<NuTheme>()!;
    final reduce = _reduceMotion || nuReduceMotion(context);
    return SizedBox.expand(
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (!reduce) Positioned.fill(child: _particles(theme, t)),
          if (_word.isNotEmpty) _wordLayer(theme, t, reduce),
        ],
      ),
    );
  }

  Color _glowFor(NuTheme theme) {
    switch (_tier) {
      case NuComboBurstTier.notBad:
        return theme.glowPrimary;
      case NuComboBurstTier.good:
        return theme.glowTertiary;
      case NuComboBurstTier.great:
      case NuComboBurstTier.perfect:
      case NuComboBurstTier.unreal:
        return theme.glowGold;
    }
  }

  Widget _particles(NuTheme theme, double t) {
    final paint = CustomPaint(
      painter: _BurstPainter(
        t: t,
        preset: NuComboBurst.presetFor(_tier, compact: _compact),
        sparks: _sparksFor(_tier, _compact),
        ringSize: widget.ringSize,
        primary: theme.primary,
        tertiary: theme.tertiary,
        gold: theme.gold,
        bright: theme.primaryBright,
        energy: theme.energy,
        glow: _glowFor(theme),
        flashCore: theme.onSurface,
      ),
    );
    // Hard safety net (spec §4 / R6): compact particles can never leak past
    // the ring's own circle, whatever a future preset tweak does.
    return _compact ? ClipOval(child: paint) : paint;
  }

  Widget _wordLayer(NuTheme theme, double t, bool reduce) {
    final ringSize = widget.ringSize;
    final fontSize = NuComboBurst.wordFraction(_tier) * ringSize;

    // R1/R4: the fill alpha goes on the fill (and outline) colour, the glow
    // alpha on the shadow colour — never a wrapping `Opacity`, which would
    // also fade the shadow.
    final alpha = NuComboBurst.wordOpacity(t, reduceMotion: reduce);
    final scale = reduce ? 1.0 : NuComboBurst.wordScale(t);
    final dy = reduce ? 0.0 : NuComboBurst.wordDrift(t) * ringSize;

    final glow = _glowFor(theme);
    final glowAlpha =
        math.min(1.0, glow.a * NuComboBurst.glowAlphaMultiplier(_tier)) *
            NuComboBurst.glowAlphaFactor(t);
    final List<Shadow> shadows = reduce
        ? const []
        : [
            Shadow(
              color: glow.withValues(alpha: glowAlpha),
              blurRadius: NuComboBurst.glowBlurFactor(t) * fontSize,
            ),
          ];

    final outlined =
        _tier == NuComboBurstTier.perfect || _tier == NuComboBurstTier.unreal;
    final Color fill = switch (_tier) {
      NuComboBurstTier.notBad => theme.primary,
      NuComboBurstTier.good => theme.tertiary,
      NuComboBurstTier.great => theme.gold,
      NuComboBurstTier.perfect ||
      NuComboBurstTier.unreal =>
        theme.primaryBright,
    };

    final base = theme.h1;
    final heavy = (base.fontWeight ?? FontWeight.w400).value >= 700;
    final style = base.copyWith(
      fontSize: fontSize,
      height: 1.0,
      letterSpacing: 0.04 * fontSize,
      fontWeight: heavy ? base.fontWeight : FontWeight.w800,
      color: fill.withValues(alpha: fill.a * alpha),
      shadows: outlined ? const [] : shadows,
    );
    final text = _word.toUpperCase();

    Text textWith(TextStyle s) => Text(
          text,
          style: s,
          maxLines: 1,
          softWrap: false,
          textAlign: TextAlign.center,
          textScaler: TextScaler.noScaling,
        );

    Widget word = textWith(style);
    if (outlined) {
      word = Stack(
        alignment: Alignment.center,
        children: [
          // `foreground` replaces the fill colour on this stroked copy.
          textWith(style.copyWith(
            shadows: shadows,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = _kOutlineWidth * fontSize
              ..strokeJoin = StrokeJoin.round
              ..color = theme.gold.withValues(alpha: theme.gold.a * alpha),
          )),
          word,
        ],
      );
    }

    final capWidth = NuComboBurst.wordCapFraction * ringSize;
    // The cap may exceed the host box (Pick Right's canvas is exactly the
    // ring square): the OverflowBox lets the capped word overhang as drawn.
    return OverflowBox(
      minWidth: 0,
      maxWidth: capWidth,
      child: Transform.translate(
        offset: Offset(0, dy),
        child: Transform.scale(
          scale: scale,
          child: SizedBox(
            width: capWidth,
            child: FittedBox(fit: BoxFit.scaleDown, child: word),
          ),
        ),
      ),
    );
  }
}

enum _SparkTint { primary, tertiary, gold, bright, energy }

class _Spark {
  final double angle;

  /// End radius, fraction of `ringSize`.
  final double end;

  /// Fraction of [end] already reached at t = 0 (full law only).
  final double s0;

  /// Dot diameter / trail length at t ≤ 0.30, fixed px (0 trail = none).
  final double dotPx;
  final double trailPx;

  /// Per-spark twinkle offset so sparks don't shimmer in lockstep.
  final double phase;
  final _SparkTint tint;

  const _Spark({
    required this.angle,
    required this.end,
    required this.s0,
    required this.dotPx,
    required this.trailPx,
    required this.phase,
    required this.tint,
  });
}

/// Tier-parameterised explosion (R2 / R6): a shrinking centre flash,
/// concentric shockwave rings, a primary spark wave with optional trails, a
/// crackle wave and diagonal accents — no gravity, all fully faded by
/// t = 1. Sized from [ringSize], not the canvas, so the canvas can be larger
/// than the burst.
class _BurstPainter extends CustomPainter {
  final double t;
  final NuComboBurstPreset preset;
  final List<_Spark> sparks;
  final double ringSize;
  final Color primary;
  final Color tertiary;
  final Color gold;
  final Color bright;
  final Color energy;
  final Color glow;
  final Color flashCore;

  _BurstPainter({
    required this.t,
    required this.preset,
    required this.sparks,
    required this.ringSize,
    required this.primary,
    required this.tertiary,
    required this.gold,
    required this.bright,
    required this.energy,
    required this.glow,
    required this.flashCore,
  });

  Color _colorFor(_SparkTint tint) {
    switch (tint) {
      case _SparkTint.primary:
        return primary;
      case _SparkTint.tertiary:
        return tertiary;
      case _SparkTint.gold:
        return gold;
      case _SparkTint.bright:
        return bright;
      case _SparkTint.energy:
        return energy;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final center = size.center(Offset.zero);
    _paintFlash(canvas, center);
    for (var k = 0; k < preset.ringCount && k < _kRingWidths.length; k++) {
      _paintShockwave(canvas, center, k);
    }
    final fade = 1 - t;
    final dotFactor = preset.dotFactor(t);
    final trailFactor = preset.trailFactor(t);
    for (final spark in sparks) {
      _paintSpark(canvas, center, spark, fade, dotFactor, trailFactor);
    }
  }

  /// The "camera flash" (R2): shrinking diameter, gone by t = 0.50.
  void _paintFlash(Canvas canvas, Offset center) {
    final (core, mid) = switch (preset.flash) {
      NuComboBurstFlash.none => (0.0, 0.0),
      NuComboBurstFlash.soft => (0.55, 0.35),
      NuComboBurstFlash.full => (0.9, 0.5),
      NuComboBurstFlash.hot => (1.0, 0.65),
    };
    if (core <= 0) return;
    final fade = (1 - t / _kFlashFadeEnd).clamp(0.0, 1.0);
    if (fade <= 0) return;
    final r = preset.flashDiameter(t) * ringSize / 2;
    if (r <= 0) return;
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          r,
          [
            flashCore.withValues(alpha: core * fade),
            gold.withValues(alpha: mid * fade),
            gold.withValues(alpha: 0),
          ],
          [0, 0.4, 1],
        ),
    );
  }

  /// Concentric ring [k] (0 = outermost), constant spacing, no delay (R2).
  void _paintShockwave(Canvas canvas, Offset center, int k) {
    final r = preset.ringRadius(k, t) * ringSize;
    if (r <= 0) return;
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _kRingWidths[k]
        ..color = glow.withValues(alpha: _kRingAlpha * (1 - t)),
    );
  }

  void _paintSpark(Canvas canvas, Offset center, _Spark spark, double fade,
      double dotFactor, double trailFactor) {
    final color = _colorFor(spark.tint);
    final dir = Offset(math.cos(spark.angle), math.sin(spark.angle));
    final dist = preset.radiusAt(spark.end, t, particleS0: spark.s0) * ringSize;
    final pos = center + dir * dist;

    if (spark.trailPx > 0) {
      final len = math.min(dist, spark.trailPx * trailFactor);
      canvas.drawLine(
        center + dir * (dist - len),
        pos,
        Paint()
          ..strokeWidth = spark.dotPx * 0.4
          ..strokeCap = StrokeCap.round
          ..color = color.withValues(alpha: _kTrailAlpha * fade),
      );
    }

    final twinkle = _kTwinkleBase +
        _kTwinkleDepth * math.sin(t * _kTwinkleRate + spark.phase);
    final alpha = (fade * twinkle).clamp(0.0, 1.0);
    final r = spark.dotPx * dotFactor / 2;
    if (r <= 0) return;

    canvas.drawCircle(
      pos,
      r * _kGlowDotScale,
      Paint()
        ..color = glow.withValues(alpha: _kGlowDotAlpha * alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, preset.glowBlurSigma),
    );
    canvas.drawCircle(pos, r, Paint()..color = color.withValues(alpha: alpha));
  }

  @override
  bool shouldRepaint(covariant _BurstPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.preset != preset ||
      oldDelegate.ringSize != ringSize ||
      oldDelegate.glow != glow;
}
