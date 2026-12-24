import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../theme/nu_reduce_motion.dart';
import '../layout/nu_breakpoints.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';
import '../theme/themes/holo_hud.dart';

/// C01 — the full-screen gradient/motif/ambient layer every screen sits on.
/// `design/nucatch-component-spec.md` §2/§3 C01.
///
/// Builds its look per [NuTheme.id]: Neon Arcade (grid floor, retro sunset,
/// starfield, scanlines — rules §3 Theme B signature motif 2, §3b object O1)
/// and Teal Glow (radial glow + faint drifting digits — rules §3 Theme A
/// signature motif 2, §3b object O1).
class NuBackground extends StatefulWidget {
  final Widget child;

  /// Full-bleed decorative content (e.g. [NuRadar]) that renders as an
  /// unconstrained `Stack` sibling of [child], ignoring [nuScreenMaxWidth]
  /// — for screens whose background decoration bleeds past the content
  /// column. Renders behind [child], in front of the ambient particle layer.
  final Widget? fullBleed;

  const NuBackground({super.key, required this.child, this.fullBleed});

  @override
  State<NuBackground> createState() => _NuBackgroundState();
}

class _NuBackgroundState extends State<NuBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 20));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = Theme.of(context).extension<NuMotion>()!;
    _controller.duration = motion.ambient;
    final reduceMotion = nuReduceMotion(context);
    if (reduceMotion && _controller.isAnimating) {
      _controller.stop();
    } else if (!reduceMotion && !_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.neonArcade:
        return _buildNeonArcade(theme);
      case NuThemeId.cosmic:
        return _buildCosmic(context, theme);
      case NuThemeId.tealGlow:
        return _buildTealGlow(context, theme);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(context, theme);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(theme);
      case NuThemeId.clayToy:
        return _buildClayToy(context, theme);
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(context, theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(context, theme);
      case NuThemeId.christmasNewYear:
        return _buildChristmasNewYear(context, theme);
      case NuThemeId.lunarNewYear:
        return _buildLunarNewYear(context, theme);
      default:
        throw UnimplementedError(
            'NuBackground for ${theme.id} is not implemented yet.');
    }
  }

  /// C01 — "pixel starfield, dithered gradients" (rules §3 Theme E bg row;
  /// §3b O1: "pixel stars blink; slow 1px-step parallax, 12 fps stepping").
  /// [PixelStarfieldPainter] draws whole-pixel stars + the dithered
  /// checkerboard band in one pass; `t` is quantized to 12 steps/cycle
  /// before driving the scroll offset so the drift jumps frame-to-frame
  /// instead of easing (Theme Lock E: "no smooth gradients").
  Widget _buildRetroPixel(BuildContext context, NuTheme theme) {
    return Material(
      type: MaterialType.transparency,
      child: Container(
        decoration: BoxDecoration(gradient: theme.background),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final steps = (_controller.value * 12).floor() / 12;
                  return CustomPaint(
                    painter: PixelStarfieldPainter(
                      starColor: theme.onSurface,
                      ditherColor: theme.containerHigh,
                      scrollSteps: steps * 120,
                    ),
                  );
                },
              ),
            ),
            if (widget.fullBleed != null) widget.fullBleed!,
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: nuScreenMaxWidth),
                child: widget.child,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// C01 — "Flat fill ... + 1px grid rules 8%" (component-spec §3 Theme F).
  /// `theme.background` is the flat dark fill (see `bold_swiss.dart`'s
  /// header doc for the known per-screen dark/light alternation gap this
  /// can't close). O1 — "Static; thin grid rules draw in once on enter" —
  /// rendered fully drawn (no one-shot animation): [NuBackground]'s shared
  /// lifecycle only exposes a continuously-*repeating* controller, and a
  /// true one-shot draw-in would need changing that shared, theme-agnostic
  /// code, which is out of this guardline. No ambient particle loop either
  /// (`NuMotion.ambientParticles` is 0) — the controller still ticks (shared
  /// code starts it whenever animations aren't reduced) but this painter
  /// ignores its value, so nothing animates.
  Widget _buildBoldSwiss(NuTheme theme) {
    return Material(
      type: MaterialType.transparency,
      child: Container(
        decoration: BoxDecoration(gradient: theme.background),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                painter: _BoldSwissGridPainter(color: theme.onSurface),
              ),
            ),
            if (widget.fullBleed != null) widget.fullBleed!,
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: nuScreenMaxWidth),
                child: widget.child,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Rules §3b object O1 ("Pastel blobs slowly morph; tiny stars bob | 8s
  /// loop easeInOut") + signature motif 2 ("cream with soft pastel blobs +
  /// tiny clay stars/hearts", registry `.blob`/`.doodle`). `theme.background`
  /// already supplies the flat cream fill; this adds the blurred blob +
  /// bobbing star/heart doodle layer on top of it.
  Widget _buildClayToy(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final tablet = nuIsTablet(context);
    final particleCount = tablet
        ? math.min((motion.ambientParticles * 1.5).round(), 60)
        : motion.ambientParticles;
    return Material(
      type: MaterialType.transparency,
      child: Container(
        decoration: BoxDecoration(gradient: theme.background),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => CustomPaint(
                  painter: _ClayBackgroundPainter(
                    // O1 "8s loop easeInOut" — the controller itself runs
                    // linear (`repeat()`); the easing is applied here so the
                    // morph/bob motion itself eases, not the loop timing.
                    t: Curves.easeInOut.transform(_controller.value),
                    particleCount: particleCount,
                    mintBlob: const Color(0xFFCFF5E1),
                    peach: theme.secondaryContainer,
                    lilac: theme.extreme,
                    coral: theme.secondary,
                  ),
                ),
              ),
            ),
            if (widget.fullBleed != null) widget.fullBleed!,
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: nuScreenMaxWidth),
                child: widget.child,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// C01 — "cream paper + light-blue grid + red margin line + spiral holes
  /// on the left edge" (`design/nucatch-component-spec.md` Theme G — Doodle
  /// Notebook). The grid/margin/holes are painted structurally (CSS
  /// `repeating-linear-gradient`s + a radial-dot column in the registry) —
  /// a flat background `Gradient` alone can't draw repeating hairlines.
  /// The margin rule + spiral holes are tablet-only, matching the
  /// registry's own `@media (max-width:900px){ display:none }` — on a
  /// narrow phone column they'd eat into the limited content width.
  Widget _buildDoodleNotebook(BuildContext context, NuTheme theme) {
    final tablet = nuIsTablet(context);
    return Material(
      type: MaterialType.transparency,
      child: Container(
        decoration: BoxDecoration(gradient: theme.background),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                painter: _DoodleBackgroundPainter(showMargin: tablet),
              ),
            ),
            if (widget.fullBleed != null) widget.fullBleed!,
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: nuScreenMaxWidth),
                child: widget.child,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Rules §3b object O1 ("3-layer parallax starfield; nebula drifts; stars
  /// twinkle; far 60s, near 20s") — deliberately NOT Teal Glow's drifting
  /// digits. `theme.background` already supplies the nebula gradient; this
  /// adds the starfield layer on top of it.
  Widget _buildCosmic(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final tablet = nuIsTablet(context);
    final particleCount = tablet
        ? math.min((motion.ambientParticles * 1.5).round(), 60)
        : motion.ambientParticles;
    return Material(
      type: MaterialType.transparency,
      child: Container(
        decoration: BoxDecoration(gradient: theme.background),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => CustomPaint(
                  painter: _CosmicBackgroundPainter(
                    t: _controller.value,
                    particleCount: particleCount,
                    starColor: theme.onSurface,
                    auroraColor: theme.primaryBright,
                    nebulaPrimary: theme.primary,
                    nebulaTertiary: theme.tertiary,
                  ),
                ),
              ),
            ),
            if (widget.fullBleed != null) widget.fullBleed!,
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: nuScreenMaxWidth),
                child: widget.child,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// C01 — seasonal Christmas & New Year background (`design/refs/
  /// xmas_screens_*.png`): the pine/cranberry `theme.background` wash with
  /// a warm string-light garland + soft bokeh glow drifting near the top,
  /// plus a holly/wreath accent clipped from `design/refs/assets/
  /// christmas-asset.eps` in each top corner — the "soft warm string-light
  /// bokeh" + "holly/pine-sprig accents" motif the reference images bake
  /// into every screen, which a flat `Gradient` alone can't draw (same
  /// rationale as Teal Glow's own drifting-digits layer on top of its
  /// radial glow).
  Widget _buildChristmasNewYear(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final tablet = nuIsTablet(context);
    final particleCount = tablet
        ? math.min((motion.ambientParticles * 1.5).round(), 60)
        : motion.ambientParticles;
    return Material(
      type: MaterialType.transparency,
      child: Container(
        decoration: BoxDecoration(gradient: theme.background),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => CustomPaint(
                  painter: _ChristmasBackgroundPainter(
                    t: _controller.value,
                    particleCount: particleCount,
                    warmGlow: theme.gold,
                    hollyGreen: theme.easy,
                    hollyBerry: theme.extreme,
                    snowColor: theme.onSurface,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 16,
              child: _ChristmasCornerSprig(flip: false),
            ),
            Positioned(
              top: 12,
              right: 16,
              child: _ChristmasCornerSprig(flip: true),
            ),
            if (widget.fullBleed != null) widget.fullBleed!,
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: nuScreenMaxWidth),
                child: widget.child,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNeonArcade(NuTheme theme) {
    // `Material` ancestry, not `Scaffold` — every screen is built on this,
    // and plain `Text` renders with a stray underline without a `Material`
    // ancestor in this Flutter build; `transparency` keeps no opinion on
    // fill/elevation so it doesn't fight the gradient below it.
    return Material(
      type: MaterialType.transparency,
      child: Container(
        decoration: BoxDecoration(gradient: theme.background),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => CustomPaint(
                  painter: _NeonBackgroundPainter(
                    t: _controller.value,
                    primary: theme.primary,
                    accent: theme.energy,
                    gold: theme.gold,
                    surfaceDim: theme.surfaceDim,
                  ),
                ),
              ),
            ),
            if (widget.fullBleed != null) widget.fullBleed!,
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: nuScreenMaxWidth),
                child: widget.child,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTealGlow(BuildContext context, NuTheme theme) {
    // Theme A's radial gradient (deep teal center -> near-black edge) is
    // already `theme.background` — signature motif 2 is just that gradient
    // plus faint drifting digits (rules §3b O1), no separate grid/sunset
    // layers like Neon Arcade needs.
    final motion = Theme.of(context).extension<NuMotion>()!;
    final tablet = nuIsTablet(context);
    final particleCount = tablet
        ? math.min((motion.ambientParticles * 1.5).round(), 60)
        : motion.ambientParticles;
    return Material(
      type: MaterialType.transparency,
      child: Container(
        decoration: BoxDecoration(gradient: theme.background),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => CustomPaint(
                  painter: _TealGlowBackgroundPainter(
                    t: _controller.value,
                    color: theme.primary,
                    particleCount: particleCount,
                    fontFamily: theme.h1.fontFamily,
                  ),
                ),
              ),
            ),
            if (widget.fullBleed != null) widget.fullBleed!,
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: nuScreenMaxWidth),
                child: widget.child,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// C01 — `design/refs/tet_board.png` C01 + `tet_screens_*.png`: the deep
  /// red/maroon radial glow (already `theme.background`) plus drifting gold
  /// coin discs and a few static hanging red-lantern silhouettes anchored
  /// near the top corners — the Lunar New Year signature motif, replacing
  /// Teal Glow's drifting-digits layer with something era-appropriate
  /// instead of reusing it unchanged.
  Widget _buildLunarNewYear(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final tablet = nuIsTablet(context);
    final particleCount = tablet
        ? math.min((motion.ambientParticles * 1.5).round(), 60)
        : motion.ambientParticles;
    return Material(
      type: MaterialType.transparency,
      child: Container(
        decoration: BoxDecoration(gradient: theme.background),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => CustomPaint(
                  painter: _LunarNewYearBackgroundPainter(
                    t: _controller.value,
                    coinColor: theme.gold,
                    lanternColor: theme.secondary,
                    lanternGlow: theme.glowPrimary,
                    particleCount: particleCount,
                  ),
                ),
              ),
            ),
            if (widget.fullBleed != null) widget.fullBleed!,
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: nuScreenMaxWidth),
                child: widget.child,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// C01 — "Hex grid faint pulse; horizontal scan line sweeps down; data
  /// ticks scroll" (`design/nucatch-design-consistency-rules.md` §3b
  /// Theme H O1). Registry `#hex` SVG pattern + `.scanline` (4s linear
  /// loop, `top:-2%` → `102%`) — reuses [HoloBackgroundPainter]
  /// (`lib/design/theme/themes/holo_hud.dart`); `motion.ambient` is already
  /// 4s to match the CSS keyframe exactly.
  Widget _buildHoloHud(BuildContext context, NuTheme theme) {
    const ticks = ['SYS.OK', 'v2.8.15', 'LAT 12ms', 'SIG 98%'];
    return Material(
      type: MaterialType.transparency,
      child: Container(
        decoration: BoxDecoration(gradient: theme.background),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => CustomPaint(
                  painter: HoloBackgroundPainter(
                    hexColor: theme.outlineVariant,
                    scanColor: theme.outline,
                    scanProgress: _controller.value,
                    ticks: ticks,
                    tickColor: theme.muted,
                    tickStyle: theme.caption.copyWith(fontSize: 9),
                  ),
                ),
              ),
            ),
            if (widget.fullBleed != null) widget.fullBleed!,
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: nuScreenMaxWidth),
                child: widget.child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NeonBackgroundPainter extends CustomPainter {
  final double t;
  final Color primary;
  final Color accent;
  final Color gold;
  final Color surfaceDim;

  _NeonBackgroundPainter({
    required this.t,
    required this.primary,
    required this.accent,
    required this.gold,
    required this.surfaceDim,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final horizonY = size.height * 0.74;
    _paintStars(canvas, size, horizonY);
    _paintSunset(canvas, size, horizonY);
    _paintGrid(canvas, size, horizonY);
    _paintScanlines(canvas, size);
  }

  void _paintStars(Canvas canvas, Size size, double horizonY) {
    final rnd = math.Random(7); // fixed seed: deterministic for goldens
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.6);
    for (var i = 0; i < 40; i++) {
      final dx = rnd.nextDouble() * size.width;
      final dy = rnd.nextDouble() * horizonY * 0.9;
      final r = rnd.nextDouble() * 1.2 + 0.4;
      canvas.drawCircle(Offset(dx, dy), r, paint);
    }
  }

  void _paintSunset(Canvas canvas, Size size, double horizonY) {
    final center = Offset(size.width / 2, horizonY);
    final radius = size.width * 0.3;
    final bandColors = [accent, gold, primary];
    final bandCount = 5;
    for (var i = 0; i < bandCount; i++) {
      final bandRadius = radius * (1 - i / bandCount);
      final color = bandColors[i % bandColors.length];
      final paint = Paint()
        ..color = color.withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (radius / bandCount) * 0.7;
      final rect = Rect.fromCircle(center: center, radius: bandRadius);
      canvas.drawArc(rect, math.pi, math.pi, false, paint);
    }
    // Slice the lower half of the sunset off with horizontal gaps (the
    // classic synthwave "sliced sun" look).
    final sliceGap = Paint()..color = surfaceDim;
    for (var i = 1; i <= 3; i++) {
      final y = horizonY - i * 6.0;
      canvas.drawRect(
          Rect.fromLTWH(center.dx - radius, y, radius * 2, 2.5), sliceGap);
    }
  }

  void _paintGrid(Canvas canvas, Size size, double horizonY) {
    final vanishingPoint = Offset(size.width / 2, horizonY);
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Radiating lines (perspective verticals converging at the horizon).
    const radialCount = 9;
    for (var i = 0; i <= radialCount; i++) {
      final fx = i / radialCount;
      final baseX = fx * size.width;
      linePaint.color =
          Color.lerp(primary, accent, fx)!.withValues(alpha: 0.45);
      canvas.drawLine(vanishingPoint, Offset(baseX, size.height), linePaint);
    }

    // Receding horizontal lines, spaced to simulate perspective, scrolling
    // toward the viewer with `t` (rules §3b O1 "scrolls toward the viewer").
    const rungCount = 10;
    for (var i = 0; i < rungCount; i++) {
      final progress = (i + t) / rungCount;
      final eased = progress * progress; // ease-in toward the viewer
      final y = horizonY + eased * (size.height - horizonY);
      if (y > size.height) continue;
      final alpha = (1 - progress).clamp(0.0, 1.0) * 0.5;
      linePaint.color = primary.withValues(alpha: alpha);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
  }

  void _paintScanlines(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.035);
    const spacing = 4.0;
    final offset = (t * spacing) % spacing;
    for (double y = -spacing + offset; y < size.height; y += spacing) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _NeonBackgroundPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.primary != primary ||
      oldDelegate.accent != accent ||
      oldDelegate.gold != gold ||
      oldDelegate.surfaceDim != surfaceDim;
}

/// Faint digits drifting upward and fading, slight rotation (rules §3b
/// Theme A O1). Each particle's path/size/phase is derived once from a
/// fixed-seed RNG so the set is stable across rebuilds; only its vertical
/// position (driven by [t]) and opacity change frame to frame.
class _TealGlowBackgroundPainter extends CustomPainter {
  final double t;
  final Color color;
  final int particleCount;
  final String? fontFamily;

  _TealGlowBackgroundPainter({
    required this.t,
    required this.color,
    required this.particleCount,
    this.fontFamily,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(11); // fixed seed: deterministic for goldens
    for (var i = 0; i < particleCount; i++) {
      final dxFrac = rnd.nextDouble();
      final phaseSeed = rnd.nextDouble();
      final digit = rnd.nextInt(10);
      final fontSize = 14.0 + rnd.nextDouble() * 20;
      // Whole number of drift cycles per ambient loop: keeps phase(t=0) ==
      // phase(t=1) exactly, so the loop reset has no visible jump.
      final speed = (1 + rnd.nextInt(2)).toDouble();
      final rotation = (rnd.nextDouble() - 0.5) * 0.5;
      final phase = (phaseSeed + t * speed) % 1.0;
      final dy = size.height * (1 - phase);
      final dx = dxFrac * size.width;
      final opacity = (math.sin(phase * math.pi) * 0.3).clamp(0.0, 0.3);
      if (opacity < 0.01) continue;
      final painter = TextPainter(
        text: TextSpan(
          text: '$digit',
          style: TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w800,
            fontSize: fontSize,
            color: color.withValues(alpha: opacity),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(rotation);
      painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _TealGlowBackgroundPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.color != color ||
      oldDelegate.particleCount != particleCount ||
      oldDelegate.fontFamily != fontFamily;
}

/// C01 — notebook paper: a light-blue 8px-period grid, a red margin rule at
/// x=72 and a column of spiral-binder holes along the left edge (registry
/// `body{background-image: repeating-linear-gradient(...)}` +
/// `body::before`/`body::after`). One-off literals scoped to this one
/// widget (same convention as `NuChip`'s outline colors) — not stored on
/// `NuTheme` since nothing else paints with them.
class _DoodleBackgroundPainter extends CustomPainter {
  static const _gridBlue = Color(0xFFD6E4F5);
  static const _marginRed = Color(0xFFF28B82);
  static const _holeColor = Color(0xFFCFCABD);

  final bool showMargin;

  _DoodleBackgroundPainter({required this.showMargin});

  @override
  void paint(Canvas canvas, Size size) {
    const period = 28.0;
    final gridPaint = Paint()
      ..color = _gridBlue
      ..strokeWidth = 1;
    for (double y = period; y < size.height; y += period) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    for (double x = period; x < size.width; x += period) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    if (!showMargin) return;

    canvas.drawRect(
      const Rect.fromLTWH(72, 0, 2, double.infinity)
          .intersect(Rect.fromLTWH(0, 0, size.width, size.height)),
      Paint()..color = _marginRed.withValues(alpha: 0.6),
    );

    const holeSpacing = 46.0;
    final holePaint = Paint()..color = _holeColor.withValues(alpha: 0.7);
    for (double y = holeSpacing / 2; y < size.height; y += holeSpacing) {
      canvas.drawCircle(const Offset(28, 0).translate(0, y), 5, holePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _DoodleBackgroundPainter oldDelegate) =>
      oldDelegate.showMargin != showMargin;
}

/// 3-layer parallax starfield with random twinkle (rules §3b Theme D O1).
/// `t` cycles over [NuMotion.ambient] (20s, the spec's "near" period); the
/// far/mid layers derive their own slower periods from it (60s / ~35s) so
/// no extra motion token is needed. Each star's position is fixed (only a
/// faint parallax drift, not a scroll) — twinkle is the dominant motion cue.
class _CosmicBackgroundPainter extends CustomPainter {
  final double t;
  final int particleCount;
  final Color starColor;
  final Color auroraColor;
  final Color nebulaPrimary;
  final Color nebulaTertiary;

  _CosmicBackgroundPainter({
    required this.t,
    required this.particleCount,
    required this.starColor,
    required this.auroraColor,
    required this.nebulaPrimary,
    required this.nebulaTertiary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // `theme.background` alone is a flat 4-stop linear gradient — the
    // reference mockups show soft colored cloud blobs (board-cell parity's
    // "nebula" sampled mostly in each screen's lower half, not full-bleed)
    // that gradient can't produce on its own. Painted first so the particle
    // layers below sit on top of it, not the other way round.
    _paintNebulaClouds(canvas, size);
    // far (60s/rev), mid (~35s/rev), near (20s/rev) — speed is relative to
    // the 20s base cycle driving `t`.
    _paintLayer(canvas, size,
        seed: 3,
        fraction: 0.4,
        speed: 1 / 3,
        radius: (0.5, 1.0),
        alpha: (0.18, 0.4),
        tint: 0);
    _paintLayer(canvas, size,
        seed: 5,
        fraction: 0.35,
        speed: 20 / 35,
        radius: (0.8, 1.4),
        alpha: (0.3, 0.6),
        tint: 0);
    _paintLayer(canvas, size,
        seed: 9,
        fraction: 0.25,
        speed: 1,
        radius: (1.1, 1.9),
        alpha: (0.45, 0.9),
        tint: 0.35);
  }

  /// Two large, soft radial blobs standing in for `cosmic_registry.html`'s
  /// painted nebula clouds — fixed fractional positions (not
  /// `Random`-seeded like the star layers) so every screen shows the same
  /// backdrop. Positions/alphas transcribed from the HTML's own three
  /// independent samples of this gradient (`body`'s page background,
  /// `.device-frame`'s screen-content background, and the `C01` board
  /// swatch), which all agree: violet top-left (`radial-gradient(900px
  /// 500px at 15% 0%, rgba(157,78,221,.25), ...)`), teal top-right
  /// (`...at 85% 15%, rgba(0,212,212,.16), ...)`) — not the lower-two-thirds
  /// placement an earlier pass guessed from a JPEG montage crop.
  void _paintNebulaClouds(Canvas canvas, Size size) {
    final shortest = math.min(size.width, size.height);
    final blobs = <(double, double, double, Color, double)>[
      (0.15, 0.02, 0.95, nebulaTertiary, 0.26),
      (0.85, 0.17, 0.85, nebulaPrimary, 0.16),
    ];
    for (final (fx, fy, rFrac, color, alpha) in blobs) {
      final center = Offset(size.width * fx, size.height * fy);
      final radius = shortest * rFrac;
      final paint = Paint()
        ..shader = RadialGradient(colors: [
          color.withValues(alpha: alpha),
          color.withValues(alpha: 0),
        ]).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }
  }

  void _paintLayer(
    Canvas canvas,
    Size size, {
    required int seed,
    required double fraction,
    required double speed,
    required (double, double) radius,
    required (double, double) alpha,
    required double tint,
  }) {
    final rnd = math.Random(seed); // fixed seed: deterministic for goldens
    final count = (particleCount * fraction).round();
    final color = Color.lerp(starColor, auroraColor, tint)!;
    for (var i = 0; i < count; i++) {
      final dxFrac = rnd.nextDouble();
      final dyFrac = rnd.nextDouble();
      final twinklePhase = rnd.nextDouble();
      final twinkleCycles = 1 + rnd.nextInt(3); // whole cycles per loop
      final r = radius.$1 + rnd.nextDouble() * (radius.$2 - radius.$1);
      final baseAlpha = alpha.$1 + rnd.nextDouble() * (alpha.$2 - alpha.$1);

      // Faint parallax wrap so farther layers creep slower than nearer ones.
      final driftPhase = (t * speed * 0.1) % 1.0;
      final dx = ((dxFrac + driftPhase) % 1.0) * size.width;
      final dy = dyFrac * size.height;

      final twinkle = 0.5 +
          0.5 * math.sin((twinklePhase + t * twinkleCycles) * 2 * math.pi);
      final opacity = (baseAlpha * (0.35 + 0.65 * twinkle)).clamp(0.0, 1.0);

      canvas.drawCircle(
          Offset(dx, dy), r, Paint()..color = color.withValues(alpha: opacity));
    }
  }

  @override
  bool shouldRepaint(covariant _CosmicBackgroundPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.particleCount != particleCount ||
      oldDelegate.starColor != starColor ||
      oldDelegate.auroraColor != auroraColor ||
      oldDelegate.nebulaPrimary != nebulaPrimary ||
      oldDelegate.nebulaTertiary != nebulaTertiary;
}

/// `swiss_registry.html` `.grid-rules`: a 64px repeating 1px line grid at
/// 8% opacity (rules §3b Theme F O1 "thin grid rules").
class _BoldSwissGridPainter extends CustomPainter {
  final Color color;
  const _BoldSwissGridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (double x = 0; x <= size.width; x += 64) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += 64) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BoldSwissGridPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Three soft blurred pastel blobs (registry `.b1`/`.b2`/`.b3`: mint-blob
/// top-right, peach bottom-left, lilac mid-right) that slowly scale/drift
/// ("morph"), plus a handful of bobbing tiny clay stars/hearts (registry
/// `.doodle`) — rules §3b Theme C O1.
class _ClayBackgroundPainter extends CustomPainter {
  final double t;
  final int particleCount;
  final Color mintBlob;
  final Color peach;
  final Color lilac;
  final Color coral;

  _ClayBackgroundPainter({
    required this.t,
    required this.particleCount,
    required this.mintBlob,
    required this.peach,
    required this.lilac,
    required this.coral,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _paintBlobs(canvas, size);
    _paintDoodles(canvas, size);
  }

  void _paintBlobs(Canvas canvas, Size size) {
    final morph = 0.9 + 0.1 * math.sin(t * 2 * math.pi);
    final blobs = <(double, double, double, Color)>[
      (0.82, -0.04, 0.34, mintBlob),
      (-0.06, 1.02, 0.30, peach),
      (1.02, 0.42, 0.24, lilac),
    ];
    for (final (fx, fy, rFrac, color) in blobs) {
      final shortest = math.min(size.width, size.height);
      final center = Offset(size.width * fx, size.height * fy);
      final radius = shortest * rFrac * morph;
      final paint = Paint()
        ..color = color.withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26);
      canvas.drawCircle(center, radius, paint);
    }
  }

  void _paintDoodles(Canvas canvas, Size size) {
    final rnd = math.Random(13); // fixed seed: deterministic for goldens
    for (var i = 0; i < particleCount; i++) {
      final dxFrac = rnd.nextDouble();
      final dyFrac = rnd.nextDouble();
      final phase = rnd.nextDouble();
      final isStar = rnd.nextBool();
      final size0 = 6.0 + rnd.nextDouble() * 6;
      final bob = math.sin((phase + t) * 2 * math.pi) * 6;
      final center =
          Offset(dxFrac * size.width, dyFrac * size.height * 0.9 + bob);
      final color = isStar ? lilac : coral;
      final paint = Paint()..color = color.withValues(alpha: 0.4);
      if (isStar) {
        _drawStar(canvas, center, size0, paint);
      } else {
        _drawHeart(canvas, center, size0, paint);
      }
    }
  }

  void _drawStar(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path();
    for (var i = 0; i < 5; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / 5;
      final outer = center + Offset(math.cos(angle), math.sin(angle)) * r;
      final innerAngle = angle + math.pi / 5;
      final inner = center +
          Offset(math.cos(innerAngle), math.sin(innerAngle)) * r * 0.45;
      if (i == 0) {
        path.moveTo(outer.dx, outer.dy);
      } else {
        path.lineTo(outer.dx, outer.dy);
      }
      path.lineTo(inner.dx, inner.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawHeart(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy + r * 0.7)
      ..cubicTo(
        center.dx - r * 1.4,
        center.dy - r * 0.6,
        center.dx - r * 0.4,
        center.dy - r * 1.3,
        center.dx,
        center.dy - r * 0.4,
      )
      ..cubicTo(
        center.dx + r * 0.4,
        center.dy - r * 1.3,
        center.dx + r * 1.4,
        center.dy - r * 0.6,
        center.dx,
        center.dy + r * 0.7,
      )
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ClayBackgroundPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.particleCount != particleCount ||
      oldDelegate.mintBlob != mintBlob ||
      oldDelegate.peach != peach ||
      oldDelegate.lilac != lilac ||
      oldDelegate.coral != coral;
}

/// A warm string-light garland looping across the top of the screen (small
/// bulbs on a thin wire, each with a soft bokeh glow that breathes in and
/// out out of phase with its neighbors) plus falling snow — `design/refs/
/// xmas_screens_*.png`'s signature background motif. Positions/phases are
/// derived once from a fixed-seed RNG so the layout is stable across
/// rebuilds; only each bulb's glow opacity animates with [t]. The top-corner
/// holly/wreath accents are a separate image layer — see
/// [_ChristmasCornerSprig] — not drawn by this painter.
class _ChristmasBackgroundPainter extends CustomPainter {
  final double t;
  final int particleCount;
  final Color warmGlow;
  final Color hollyGreen;
  final Color hollyBerry;
  final Color snowColor;

  _ChristmasBackgroundPainter({
    required this.t,
    required this.particleCount,
    required this.warmGlow,
    required this.hollyGreen,
    required this.hollyBerry,
    required this.snowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _paintSnow(canvas, size);
    _paintGarland(canvas, size);
  }

  /// Same drifting-particle technique [_TealGlowBackgroundPainter] uses for
  /// its "numbers flying up" motif (fixed-seed `Random` for determinism in
  /// goldens, a `phase = (phaseSeed + t * speed) % 1.0` loop, sine-eased
  /// fade in/out so flakes never pop at an edge) — flipped top-to-bottom
  /// since snow falls rather than rises, and drawn as plain dots rather
  /// than glyphs (a `❄` character reads as a blob at these sizes).
  ///
  /// A slight wind: each flake drifts sideways a little further the longer
  /// it's been falling (`wind`, strength randomized per flake so they don't
  /// all lean the same amount), plus a small sine wobble (`sway`) on top so
  /// the drift isn't a dead-straight diagonal line.
  void _paintSnow(Canvas canvas, Size size) {
    final rnd = math.Random(37); // fixed seed: deterministic for goldens
    for (var i = 0; i < particleCount; i++) {
      final dxFrac = rnd.nextDouble();
      final phaseSeed = rnd.nextDouble();
      final radius = 1.5 + rnd.nextDouble() * 2.5;
      final windStrength = 0.5 + rnd.nextDouble(); // per-flake lean, 0.5-1.5
      // Whole number of fall cycles per ambient loop: keeps phase(t=0) ==
      // phase(t=1) exactly, so the loop reset has no visible jump.
      final speed = (1 + rnd.nextInt(2)).toDouble();
      final phase = (phaseSeed + t * speed) % 1.0;
      final dy = size.height * phase;
      final wind = size.width * 0.05 * windStrength * phase;
      final sway =
          math.sin((phase * 3 + phaseSeed) * 2 * math.pi) * size.width * 0.012;
      final dx = dxFrac * size.width + wind + sway;
      final opacity = (math.sin(phase * math.pi) * 0.4).clamp(0.0, 0.4);
      if (opacity < 0.01) continue;
      canvas.drawCircle(
        Offset(dx, dy),
        radius,
        Paint()..color = snowColor.withValues(alpha: opacity),
      );
    }
  }

  /// A shallow sine-wave wire strung across the top ~14% of the screen,
  /// with a bulb + bokeh glow every ~1/bulbCount of the width — each bulb's
  /// twinkle phase offset by its own fixed-seed value so they don't all
  /// pulse in lockstep.
  void _paintGarland(Canvas canvas, Size size) {
    final wireY = size.height * 0.05;
    final amplitude = size.height * 0.03;
    final wirePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final wire = Path()..moveTo(0, wireY);
    const segments = 10;
    for (var i = 1; i <= segments; i++) {
      final x = size.width * i / segments;
      final y = wireY + amplitude * math.sin(i * math.pi / 2);
      wire.lineTo(x, y);
    }
    canvas.drawPath(wire, wirePaint);

    final rnd = math.Random(23); // fixed seed: deterministic for goldens
    final bulbCount = math.max(particleCount, 10);
    for (var i = 0; i < bulbCount; i++) {
      final fx = (i + 0.5) / bulbCount;
      final x = size.width * fx;
      final y = wireY + amplitude * math.sin(fx * segments * math.pi / 2);
      final phase = rnd.nextDouble();
      final twinkle = 0.5 + 0.5 * math.sin((phase + t) * 2 * math.pi + i * 0.7);
      final opacity = 0.35 + 0.45 * twinkle;
      final glowPaint = Paint()
        ..color = warmGlow.withValues(alpha: opacity * 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawCircle(Offset(x, y), 10, glowPaint);
      canvas.drawCircle(
        Offset(x, y),
        2.6,
        Paint()..color = warmGlow.withValues(alpha: opacity.clamp(0.0, 1.0)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ChristmasBackgroundPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.particleCount != particleCount ||
      oldDelegate.warmGlow != warmGlow ||
      oldDelegate.hollyGreen != hollyGreen ||
      oldDelegate.hollyBerry != hollyBerry ||
      oldDelegate.snowColor != snowColor;
}

/// 4 small holly/mistletoe sprigs exported from `design/refs/assets/
/// christmas-asset.eps` (an Illustrator "Christmas flower and wreath
/// collection") into `design/refs/assets/chirstmas-decoration/1x/
/// sub-items-*.png` — shown in their own native color (no theme tint; see
/// [_ChristmasCornerSprig]).
const List<String> _christmasCornerSprigAssets = [
  'assets/images/christmas/corner_sprig_1.png',
  'assets/images/christmas/corner_sprig_2.png',
  'assets/images/christmas/corner_sprig_3.png',
  'assets/images/christmas/corner_sprig_4.png',
];

/// 3 wreath/garland motifs from the same export
/// (`chirstmas-decoration/1x/center-items-*.png`), sized to sit behind
/// [NuLogo] on the Home screen — see [NuChristmasLogoBackdrop].
const List<String> _christmasCenterItemAssets = [
  'assets/images/christmas/center_item_1.png',
  'assets/images/christmas/center_item_2.png',
  'assets/images/christmas/center_item_3.png',
];

/// Picked once per app process — not per [NuBackground] instance, since
/// every screen builds its own — so the same motif shows in every corner,
/// on every screen, for the life of this session; a fresh pick only
/// happens on the next app launch.
final int _christmasCornerSprigVariant =
    math.Random().nextInt(_christmasCornerSprigAssets.length);

/// Picked independently from [_christmasCornerSprigVariant] — its own
/// random roll, same once-per-process lifetime.
final int _christmasCenterItemVariant =
    math.Random().nextInt(_christmasCenterItemAssets.length);

/// Confirms an asset actually loads via [rootBundle] before handing it to
/// [Image.asset] — e.g. before these motifs are exported/copied into
/// `assets/images/christmas/`. A missing asset throws synchronously out of
/// `rootBundle.load` rather than failing the returned Future, so a plain
/// `.catchError` doesn't see it; this needs a real try/catch around the
/// call itself, or the missing asset breaks the whole screen (as it did
/// here once already).
Future<bool> _christmasAssetLoads(String assetPath) async {
  try {
    await rootBundle.load(assetPath);
    return true;
  } catch (_) {
    return false;
  }
}

/// A holly/mistletoe corner accent built from the randomly-picked motif in
/// [_christmasCornerSprigAssets], shown in its own native color. Fixed
/// footprint so whichever motif is picked this session reads with the same
/// visual weight; [flip] mirrors it horizontally for the opposite corner.
/// Kept subtle (0.6 opacity) to match the painter-drawn accent it replaces,
/// rather than standing out as a focal illustration.
class _ChristmasCornerSprig extends StatefulWidget {
  const _ChristmasCornerSprig({required this.flip});

  final bool flip;

  @override
  State<_ChristmasCornerSprig> createState() => _ChristmasCornerSprigState();
}

class _ChristmasCornerSprigState extends State<_ChristmasCornerSprig> {
  static const double _size = 56;

  late final Future<bool> _assetLoads = _christmasAssetLoads(
      _christmasCornerSprigAssets[_christmasCornerSprigVariant]);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _assetLoads,
      builder: (context, snapshot) {
        if (snapshot.data != true) return const SizedBox.shrink();
        final sprig = Opacity(
          opacity: 0.6,
          child: Image.asset(
            _christmasCornerSprigAssets[_christmasCornerSprigVariant],
            width: _size,
            height: _size,
            fit: BoxFit.contain,
          ),
        );
        return widget.flip ? Transform.flip(flipX: true, child: sprig) : sprig;
      },
    );
  }
}

/// A wreath/garland backdrop rendered behind [NuLogo] on the Home screen
/// (Christmas & New Year theme only) — one of [_christmasCenterItemAssets],
/// picked once per app process via [_christmasCenterItemVariant]. Scaled to
/// ~1.6x [logoSize] so its edges peek out around the logo lockup, shown at
/// full opacity/native color — unlike [_ChristmasCornerSprig] this is a
/// deliberate backdrop, not a subtle accent, so it isn't dimmed down.
class NuChristmasLogoBackdrop extends StatefulWidget {
  const NuChristmasLogoBackdrop({super.key, required this.logoSize});

  final double logoSize;

  @override
  State<NuChristmasLogoBackdrop> createState() =>
      _NuChristmasLogoBackdropState();
}

class _NuChristmasLogoBackdropState extends State<NuChristmasLogoBackdrop> {
  late final Future<bool> _assetLoads = _christmasAssetLoads(
      _christmasCenterItemAssets[_christmasCenterItemVariant]);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _assetLoads,
      builder: (context, snapshot) {
        if (snapshot.data != true) return const SizedBox.shrink();
        return Image.asset(
          _christmasCenterItemAssets[_christmasCenterItemVariant],
          width: widget.logoSize * 1.6,
          fit: BoxFit.contain,
        );
      },
    );
  }
}

/// `design/refs/tet_board.png` C01 + `tet_screens_*.png` signature motif:
/// slow-drifting gold coin discs (each with a small square "hole", the
/// classic cash-coin silhouette) plus a handful of static red paper
/// lanterns with a soft gold glow, hanging from the top edge near the
/// corners — fixed-seed `Random` for the coins (deterministic for
/// goldens), same drifting-particle shape [_TealGlowBackgroundPainter]
/// above uses, swapped from text glyphs to a drawn coin shape.
class _LunarNewYearBackgroundPainter extends CustomPainter {
  final double t;
  final Color coinColor;
  final Color lanternColor;
  final Color lanternGlow;
  final int particleCount;

  _LunarNewYearBackgroundPainter({
    required this.t,
    required this.coinColor,
    required this.lanternColor,
    required this.lanternGlow,
    required this.particleCount,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _paintCoins(canvas, size);
    _paintLanterns(canvas, size);
  }

  void _paintCoins(Canvas canvas, Size size) {
    final rnd = math.Random(17); // fixed seed: deterministic for goldens
    for (var i = 0; i < particleCount; i++) {
      final dxFrac = rnd.nextDouble();
      final phaseSeed = rnd.nextDouble();
      final coinSize = 10.0 + rnd.nextDouble() * 12;
      // Whole number of drift cycles per ambient loop so the loop reset
      // has no visible jump (same convention as Teal Glow's digits).
      final speed = (1 + rnd.nextInt(2)).toDouble();
      final rotation = (rnd.nextDouble() - 0.5) * 0.6;
      final phase = (phaseSeed + t * speed) % 1.0;
      final dy = size.height * (1 - phase);
      final dx = dxFrac * size.width;
      final opacity = (math.sin(phase * math.pi) * 0.35).clamp(0.0, 0.35);
      if (opacity < 0.01) continue;

      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(rotation);
      final ringPaint = Paint()
        ..color = coinColor.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = coinSize * 0.14;
      canvas.drawCircle(Offset.zero, coinSize / 2, ringPaint);
      final holePaint = Paint()..color = coinColor.withValues(alpha: opacity);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: coinSize * 0.3,
          height: coinSize * 0.3,
        ),
        holePaint,
      );
      canvas.restore();
    }
  }

  /// Four fixed lantern silhouettes near the top corners (two per side at
  /// different depths) — static position, only the glow breathes with
  /// [t], matching the reference mockups' "a few hanging lanterns", not a
  /// dense repeating pattern.
  void _paintLanterns(Canvas canvas, Size size) {
    final glowT = (math.sin(t * 2 * math.pi) + 1) / 2; // 0..1 breathing
    final positions = <(double, double, double)>[
      (0.06, 0.0, 1.0),
      (0.16, 0.055, 0.78),
      (0.90, 0.0, 1.0),
      (0.80, 0.05, 0.8),
    ];
    for (final (fx, fy, scale) in positions) {
      final bodyWidth = 30.0 * scale;
      final bodyHeight = 40.0 * scale;
      final center = Offset(size.width * fx, size.height * fy + bodyHeight);
      canvas.save();
      canvas.translate(center.dx, center.dy);

      // Cord.
      canvas.drawLine(
        Offset(0, -bodyHeight / 2 - 10 * scale),
        Offset(0, -bodyHeight / 2),
        Paint()
          ..color = lanternColor.withValues(alpha: 0.5)
          ..strokeWidth = 1.5,
      );

      // Glow halo breathing softly.
      canvas.drawCircle(
        Offset.zero,
        bodyWidth * (0.9 + 0.15 * glowT),
        Paint()
          ..color = lanternGlow.withValues(alpha: 0.12 + 0.08 * glowT)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );

      // Lantern body (rounded barrel).
      final bodyRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset.zero, width: bodyWidth, height: bodyHeight),
        Radius.circular(bodyWidth * 0.4),
      );
      canvas.drawRRect(
        bodyRect,
        Paint()..color = lanternColor.withValues(alpha: 0.55),
      );
      // Gold cap top/bottom.
      final capPaint = Paint()..color = coinColor.withValues(alpha: 0.6);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(0, -bodyHeight / 2),
          width: bodyWidth * 0.5,
          height: 4 * scale,
        ),
        capPaint,
      );
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(0, bodyHeight / 2),
          width: bodyWidth * 0.5,
          height: 4 * scale,
        ),
        capPaint,
      );
      // Tassel.
      canvas.drawLine(
        Offset(0, bodyHeight / 2 + 2 * scale),
        Offset(0, bodyHeight / 2 + 10 * scale),
        Paint()
          ..color = coinColor.withValues(alpha: 0.5)
          ..strokeWidth = 1.5,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _LunarNewYearBackgroundPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.coinColor != coinColor ||
      oldDelegate.lanternColor != lanternColor ||
      oldDelegate.lanternGlow != lanternGlow ||
      oldDelegate.particleCount != particleCount;
}
