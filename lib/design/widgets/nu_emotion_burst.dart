import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/nu_reduce_motion.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';

// ===========================================================================
// EmotionBurst — one reusable start → peak → fade animation. The renderer
// ([NuEmotionBurst]) knows nothing about any emotion: every word, colour,
// timing key, flash, shockwave and spark group comes from a
// [NuEmotionBurstPreset]. A new emotion is a new preset (see
// `nu_emotion_burst_presets.dart`) plus an event→preset mapping at the call
// site — never a renderer change. Colours resolve from [NuTheme] and the run
// duration from [NuMotion] (rule R13); nothing here hardcodes either.
//
// `t` is the controller value (0..1 of the preset duration). Radii are
// fractions of `ringSize` (`R`), sizes in logical px. Keyframe lists are
// `(t, value)` pairs interpolated piecewise-linearly.
// ===========================================================================

/// Piecewise-linear keyframes `(t, value)`, `t` ascending.
@immutable
class NuBurstKeys {
  final List<(double, double)> keys;

  const NuBurstKeys(this.keys) : _constant = null;

  /// A constant value for the whole run.
  const NuBurstKeys.constant(double v)
      : keys = const [(0.0, 0.0)],
        _constant = v;

  final double? _constant;

  /// Samples `from + (to − from) × G(t)` with `G(t) = (1 − e^(−k t)) /
  /// (1 − e^(−k))` at [steps] + 1 evenly spaced points: the fast-out,
  /// slow-settle law used for every expanding element.
  factory NuBurstKeys.expOut(double from, double to,
      {double k = 3.91, int steps = 20}) {
    final denom = 1 - math.exp(-k);
    return NuBurstKeys([
      for (var i = 0; i <= steps; i++)
        (
          i / steps,
          from + (to - from) * (1 - math.exp(-k * i / steps)) / denom,
        ),
    ]);
  }

  /// Value at [t]. Outside the keyed range the end value holds unless
  /// [extrapolate] continues the end segment.
  double at(double t, {bool extrapolate = false}) {
    final c = _constant;
    if (c != null) return c;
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
}

/// Resolves a colour from the ambient [NuTheme].
typedef NuColorOf = Color Function(NuTheme theme);

/// The word layer. [text] is passed to the widget (it is localized).
@immutable
class NuEmotionWordStyle {
  /// Fill colour.
  final NuColorOf fill;

  /// Outline colour; null = no outline.
  final NuColorOf? outline;

  /// Glow (text-shadow) colour; null = no glow.
  final NuColorOf? glow;

  /// Font size as a fraction of `R`.
  final double fontFraction;

  /// Word width cap (pre-scale), fraction of `R`.
  final double capFraction;

  /// Minimum weight; a heavier theme weight is kept.
  final FontWeight weight;

  /// Outline stroke width × font size; letter spacing × font size.
  final double outlineWidth;
  final double letterSpacing;

  final NuBurstKeys scale;

  /// Fill + outline alpha (full motion / reduced motion).
  final NuBurstKeys opacity;
  final NuBurstKeys reducedOpacity;

  /// Shadow alpha factor and blur (× font size).
  final NuBurstKeys glowAlpha;
  final NuBurstKeys glowBlur;

  /// Vertical drift, fraction of `R` (negative = up).
  final NuBurstKeys drift;

  const NuEmotionWordStyle({
    required this.fill,
    this.outline,
    this.glow,
    required this.fontFraction,
    this.capFraction = 1.04,
    this.weight = FontWeight.w800,
    this.outlineWidth = 0.08,
    this.letterSpacing = 0.04,
    required this.scale,
    required this.opacity,
    required this.reducedOpacity,
    required this.glowAlpha,
    required this.glowBlur,
    required this.drift,
  });
}

/// Radial centre flash.
@immutable
class NuEmotionFlash {
  /// Centre / mid stop colours (the edge stop fades to transparent).
  final NuColorOf core;
  final NuColorOf mid;

  /// Diameter, fraction of `R`.
  final NuBurstKeys diameter;

  /// Overall alpha factor over time; the centre/mid stop alphas scale it.
  final NuBurstKeys alpha;
  final double coreAlpha;
  final double midAlpha;

  const NuEmotionFlash({
    required this.core,
    required this.mid,
    required this.diameter,
    required this.alpha,
    this.coreAlpha = 0.9,
    this.midAlpha = 0.5,
  });
}

/// Optional soft edge wash over the particle canvas (default off): clear in
/// the middle, [color] at the edges, fading out with [alpha].
@immutable
class NuEmotionVignette {
  final NuColorOf color;

  /// Alpha factor over time (0 = invisible).
  final NuBurstKeys alpha;

  /// Where the clear centre ends, fraction of `R` from the centre; the wash
  /// reaches full strength at [outer] (× R).
  final double inner;
  final double outer;

  const NuEmotionVignette({
    required this.color,
    required this.alpha,
    this.inner = 0.6,
    this.outer = 1.1,
  });
}

/// One expanding ring.
@immutable
class NuEmotionShockwave {
  final NuColorOf color;

  /// Radius, fraction of `R`.
  final NuBurstKeys radius;
  final double strokeWidth;

  /// Alpha over time (already includes the fade-out).
  final NuBurstKeys alpha;

  const NuEmotionShockwave({
    required this.color,
    required this.radius,
    required this.strokeWidth,
    required this.alpha,
  });
}

/// A ring of identical-purpose sparks flying outward.
@immutable
class NuEmotionSparkGroup {
  final int count;
  final NuColorOf color;

  /// Optional multicolour mode (default off): spark `i` takes
  /// `colorCycle[i % length]` — and its halo — instead of [color]/[glow].
  final List<NuColorOf>? colorCycle;

  /// Colour of the soft halo behind each dot.
  final NuColorOf glow;

  /// Dot diameter / trail length (px) before the size keys apply; 0 trail =
  /// none.
  final double dotPx;
  final double trailPx;

  /// End radius range (× R); sparks cycle through four evenly spaced values.
  final double endMin;
  final double endMax;

  /// Fraction of the end radius already reached at t = 0; [growthK] shapes
  /// the outward motion.
  final double startFraction;
  final double growthK;

  /// First spark angle (radians); sparks are evenly spaced around the circle.
  final double angleOffset;

  /// Dot-size / trail-length factors and overall alpha over time.
  final NuBurstKeys dotScale;
  final NuBurstKeys trailScale;
  final NuBurstKeys alpha;

  /// Shimmer: `base + depth × sin(t × rate + phase)`; phase is derived from
  /// the spark index, so runs are deterministic.
  final double twinkleBase;
  final double twinkleDepth;
  final double twinkleRate;
  final double glowBlurSigma;

  const NuEmotionSparkGroup({
    required this.count,
    required this.color,
    this.colorCycle,
    required this.glow,
    required this.dotPx,
    this.trailPx = 0,
    required this.endMin,
    required this.endMax,
    required this.startFraction,
    this.growthK = 3.91,
    this.angleOffset = 0,
    required this.dotScale,
    required this.trailScale,
    required this.alpha,
    this.twinkleBase = 0.92,
    this.twinkleDepth = 0.08,
    this.twinkleRate = 10,
    this.glowBlurSigma = 5,
  });
}

/// All the configuration of one emotion. Turn an effect off by leaving it
/// null / empty — the timeline never changes.
@immutable
class NuEmotionBurstPreset {
  /// Run duration from the motion tokens (e.g. `(m) => m.reward`).
  final Duration Function(NuMotion motion) duration;
  final NuEmotionWordStyle word;
  final NuEmotionFlash? flash;

  /// Optional edge wash; null = none.
  final NuEmotionVignette? vignette;
  final List<NuEmotionShockwave> shockwaves;
  final List<NuEmotionSparkGroup> sparkGroups;

  /// Square particle canvas edge, × `R` (the host gives the burst this much
  /// room; it takes no layout space).
  final double canvasFraction;

  const NuEmotionBurstPreset({
    required this.duration,
    required this.word,
    this.flash,
    this.vignette,
    this.shockwaves = const [],
    this.sparkGroups = const [],
    this.canvasFraction = 2.7,
  });
}

/// One-shot emotion burst. Plays once each time [playToken] changes (never on
/// mount), latching [preset]/[word]/reduce-motion at that moment so a later
/// rebuild can't alter a run in flight; a new token restarts it. Renders
/// nothing before the first play, at t = 1 and after a run. Non-interactive,
/// hidden from semantics, never affects layout (takes the host's box).
///
/// Reduced motion (`MediaQuery.disableAnimations`): only the word, fading in
/// and out over the preset duration — no flash, particles, rings, scale,
/// drift or glow.
class NuEmotionBurst extends StatefulWidget {
  final int playToken;
  final NuEmotionBurstPreset preset;

  /// Already-localized, title-case word (uppercased for display). Empty
  /// omits the word layer.
  final String word;

  /// Ring diameter the burst is sized from (`NuSizes.ringSize`).
  final double ringSize;

  const NuEmotionBurst({
    super.key,
    required this.playToken,
    required this.preset,
    required this.word,
    required this.ringSize,
  });

  @override
  State<NuEmotionBurst> createState() => _NuEmotionBurstState();
}

class _NuEmotionBurstState extends State<NuEmotionBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _active = false;

  late NuEmotionBurstPreset _preset;
  String _word = '';
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _preset = widget.preset;
    _controller = AnimationController(vsync: this)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _active = false);
        }
      });
  }

  @override
  void didUpdateWidget(covariant NuEmotionBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playToken != widget.playToken) _play();
  }

  void _play() {
    _preset = widget.preset;
    _word = widget.word;
    _reduceMotion = nuReduceMotion(context);
    final motion = Theme.of(context).extension<NuMotion>()!;
    _controller.duration = _preset.duration(motion);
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
                builder: (context, _) => _frame(context),
              ),
      ),
    );
  }

  Widget _frame(BuildContext context) {
    final t = _controller.value;
    if (t <= 0 || t >= 1) return const SizedBox.shrink();
    final theme = Theme.of(context).extension<NuTheme>()!;
    final reduce = _reduceMotion || nuReduceMotion(context);
    return SizedBox.expand(
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (!reduce)
            Positioned.fill(
              child: CustomPaint(
                painter: _EmotionPainter(
                  t: t,
                  preset: _preset,
                  ringSize: widget.ringSize,
                  theme: theme,
                ),
              ),
            ),
          if (_word.isNotEmpty) _wordLayer(theme, t, reduce),
        ],
      ),
    );
  }

  Widget _wordLayer(NuTheme theme, double t, bool reduce) {
    final w = _preset.word;
    final ringSize = widget.ringSize;
    final fontSize = w.fontFraction * ringSize;

    // Alpha goes on the fill/outline colour and on the shadow colour
    // separately — a wrapping Opacity would fade the shadow with the fill.
    final alpha = (t <= 0 || t >= 1)
        ? 0.0
        : (reduce ? w.reducedOpacity : w.opacity).at(t).clamp(0.0, 1.0);
    final scale = reduce ? 1.0 : w.scale.at(t);
    final dy = reduce ? 0.0 : w.drift.at(t) * ringSize;

    final List<Shadow> shadows = (reduce || w.glow == null)
        ? const []
        : () {
            final g = w.glow!(theme);
            return [
              Shadow(
                color: g.withValues(alpha: g.a * w.glowAlpha.at(t)),
                blurRadius: w.glowBlur.at(t) * fontSize,
              ),
            ];
          }();

    final base = theme.h1;
    final heavy = (base.fontWeight ?? FontWeight.w400).value >= w.weight.value;
    final fill = w.fill(theme);
    final style = base.copyWith(
      fontSize: fontSize,
      height: 1.0,
      letterSpacing: w.letterSpacing * fontSize,
      fontWeight: heavy ? base.fontWeight : w.weight,
      color: fill.withValues(alpha: fill.a * alpha),
      shadows: w.outline == null ? shadows : const [],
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
    if (w.outline != null) {
      final o = w.outline!(theme);
      word = Stack(
        alignment: Alignment.center,
        children: [
          // `foreground` replaces the fill colour on this stroked copy.
          textWith(style.copyWith(
            shadows: shadows,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = w.outlineWidth * fontSize
              ..strokeJoin = StrokeJoin.round
              ..color = o.withValues(alpha: o.a * alpha),
          )),
          word,
        ],
      );
    }

    final capWidth = w.capFraction * ringSize;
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

/// Flash, shockwaves, then every spark group — all driven purely by the
/// preset; deterministic for a given `t`.
class _EmotionPainter extends CustomPainter {
  final double t;
  final NuEmotionBurstPreset preset;
  final double ringSize;
  final NuTheme theme;

  _EmotionPainter({
    required this.t,
    required this.preset,
    required this.ringSize,
    required this.theme,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final center = size.center(Offset.zero);
    _vignette(canvas, size, center);
    _flash(canvas, center);
    for (final ring in preset.shockwaves) {
      final r = ring.radius.at(t) * ringSize;
      final a = ring.alpha.at(t).clamp(0.0, 1.0);
      if (r <= 0 || a <= 0) continue;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = ring.strokeWidth
          ..color = ring.color(theme).withValues(alpha: a),
      );
    }
    for (final group in preset.sparkGroups) {
      _sparks(canvas, center, group);
    }
  }

  void _vignette(Canvas canvas, Size size, Offset center) {
    final v = preset.vignette;
    if (v == null) return;
    final a = v.alpha.at(t).clamp(0.0, 1.0);
    if (a <= 0) return;
    final c = v.color(theme);
    final radius = v.outer * ringSize;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          radius,
          [
            c.withValues(alpha: 0),
            c.withValues(alpha: 0),
            c.withValues(alpha: c.a * a)
          ],
          [0, (v.inner / v.outer).clamp(0.0, 1.0), 1],
        ),
    );
  }

  void _flash(Canvas canvas, Offset center) {
    final f = preset.flash;
    if (f == null) return;
    final fade = f.alpha.at(t, extrapolate: true).clamp(0.0, 1.0);
    final r = f.diameter.at(t, extrapolate: true) * ringSize / 2;
    if (fade <= 0 || r <= 0) return;
    final mid = f.mid(theme);
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          r,
          [
            f.core(theme).withValues(alpha: f.coreAlpha * fade),
            mid.withValues(alpha: f.midAlpha * fade),
            mid.withValues(alpha: 0),
          ],
          [0, 0.4, 1],
        ),
    );
  }

  void _sparks(Canvas canvas, Offset center, NuEmotionSparkGroup g) {
    final denom = 1 - math.exp(-g.growthK);
    final growth = (1 - math.exp(-g.growthK * t)) / denom;
    final span = g.endMax - g.endMin;
    final fade = g.alpha.at(t).clamp(0.0, 1.0);
    final dotFactor = math.max(0.0, g.dotScale.at(t, extrapolate: t > 0.3));
    final trailFactor = math.max(0.0, g.trailScale.at(t, extrapolate: t > 0.3));
    final r = g.dotPx * dotFactor / 2;

    for (var i = 0; i < g.count; i++) {
      final cycle = g.colorCycle;
      final color =
          cycle == null ? g.color(theme) : cycle[i % cycle.length](theme);
      final glow = cycle == null ? g.glow(theme) : color;
      final angle = g.angleOffset + (i / g.count) * 2 * math.pi;
      final end = g.endMin + span * (i % 4) / 3;
      final dist =
          end * (g.startFraction + (1 - g.startFraction) * growth) * ringSize;
      final dir = Offset(math.cos(angle), math.sin(angle));
      final pos = center + dir * dist;

      if (g.trailPx > 0) {
        final len = math.min(dist, g.trailPx * trailFactor);
        canvas.drawLine(
          center + dir * (dist - len),
          pos,
          Paint()
            ..strokeWidth = g.dotPx * 0.45
            ..strokeCap = StrokeCap.round
            ..color = color.withValues(alpha: 0.75 * fade),
        );
      }

      // Golden-angle phase: spreads the shimmer without any RNG.
      final phase = i * 2.399963;
      final twinkle =
          g.twinkleBase + g.twinkleDepth * math.sin(t * g.twinkleRate + phase);
      final a = (fade * twinkle).clamp(0.0, 1.0);
      if (r <= 0) continue;
      canvas.drawCircle(
        pos,
        r * 2.6,
        Paint()
          ..color = glow.withValues(alpha: 0.5 * a)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, g.glowBlurSigma),
      );
      canvas.drawCircle(pos, r, Paint()..color = color.withValues(alpha: a));
    }
  }

  @override
  bool shouldRepaint(covariant _EmotionPainter old) =>
      old.t != t ||
      old.preset != preset ||
      old.ringSize != ringSize ||
      old.theme != theme;
}
