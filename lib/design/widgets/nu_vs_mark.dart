import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/nu_reduce_motion.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';
import '../theme/themes/holo_hud.dart';

/// `--nu-grad-vs` — scoped to this one widget, no other consumer.
const _gradVs = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFFFF0B0), Color(0xFFFFB13D), Color(0xFFF0601E)],
  stops: [0, 0.45, 1],
);
const _textShadow = Color(0xE6FF8C28); // 0 0 6px rgba(255,140,40,.9)
const _boltColor = Color(0xD9FFD27A); // #FFD27A @ 0.85 opacity
const _glowInner = Color(0xBFFFAA3C); // rgba(255,170,60,.75)
const _glowOuter = Color(0x00FF7828); // rgba(255,120,40,0)

/// `--nu-motion-flicker` has no CSS var (nuFlicker's duration is a literal
/// `1.2s` in `.nu-anim-flicker`) — kept as a local constant, same scoping
/// as `NuRadar`'s `_sweepDuration`.
const _flickerDuration = Duration(milliseconds: 1200);

/// C22 — the "VS" mark between the two Duel player panels
/// (`design/canvas/NuVs.dc.html`): a radial glow circle, a lightning bolt
/// behind the text, and "VS" gradient-filled text with a drop-shadow, all
/// pulsing via the `nuFlicker` opacity keyframes.
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C22 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuVsMark extends StatefulWidget {
  /// Canvas base is 84px; callers scale it per device (`vsScale` in
  /// `Duel.dc.html`'s own D-table) by passing a different [size] rather
  /// than wrapping in `Transform.scale` — equivalent to the canvas's own
  /// CSS `scale()` on a fixed-size element.
  final double size;

  const NuVsMark({super.key, this.size = 84});

  @override
  State<NuVsMark> createState() => _NuVsMarkState();
}

class _NuVsMarkState extends State<NuVsMark> with TickerProviderStateMixin {
  late final AnimationController _controller;

  /// Cosmic's shooting-star loop (rules §3b O12 "turn passes as a shooting
  /// star... 500ms") — separate from [_controller] (Teal Glow's flicker).
  late final AnimationController _starController;

  /// Clay Toy's idle bounce loop (rules §3b Theme C O12 "VS bounces | T7 |
  /// 300ms") — a gentle continuous squash/stretch, same family as every
  /// other Clay idle-jelly motion (O3), on its own controller since the
  /// 300ms period doesn't match Teal Glow's 1200ms flicker or Cosmic's
  /// 500ms star sweep.
  late final AnimationController _bounceController;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _flickerDuration);
    _starController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _bounceController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
  }

  void _syncFlicker(bool reduceMotion) {
    if (!reduceMotion && !_controller.isAnimating) {
      _controller.repeat();
    } else if (reduceMotion && _controller.isAnimating) {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  void _syncStar(bool reduceMotion) {
    if (!reduceMotion && !_starController.isAnimating) {
      _starController.repeat();
    } else if (reduceMotion && _starController.isAnimating) {
      _starController
        ..stop()
        ..value = 0;
    }
  }

  void _syncBounce(bool reduceMotion) {
    if (!reduceMotion && !_bounceController.isAnimating) {
      _bounceController.repeat(reverse: true);
    } else if (reduceMotion && _bounceController.isAnimating) {
      _bounceController
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _starController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  // `@keyframes nuFlicker { 0%,100% { opacity:1 } 45% { opacity:.75 } 50%
  // { opacity:1 } 70% { opacity:.85 } }` — linear interpolation between
  // these stops.
  static double _flickerOpacity(double t) {
    const stops = [0.0, 0.45, 0.5, 0.7, 1.0];
    const values = [1.0, 0.75, 1.0, 0.85, 1.0];
    for (var i = 0; i < stops.length - 1; i++) {
      if (t >= stops[i] && t <= stops[i + 1]) {
        final segT = (t - stops[i]) / (stops[i + 1] - stops[i]);
        return values[i] + (values[i + 1] - values[i]) * segT;
      }
    }
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    final reduceMotion = nuReduceMotion(context);
    _syncFlicker(reduceMotion);
    switch (theme.id) {
      case NuThemeId.cosmic:
        _syncStar(reduceMotion);
        return _buildCosmic(theme);
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(theme);
      case NuThemeId.lunarNewYear: // bridges to Teal Glow's token-driven build
      case NuThemeId.tealGlow:
      case NuThemeId.christmasNewYear:
        return _buildTealGlow(theme);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(context, theme);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(theme);
      case NuThemeId.clayToy:
        _syncBounce(reduceMotion);
        return _buildClayToy(theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(theme);
      default:
        throw UnimplementedError(
            'NuVsMark for ${theme.id} is not implemented yet.');
    }
  }

  /// C22 — "'VS' pixel text with pixel lightning"
  /// (`design/nucatch-component-spec.md` Theme E C22) — flat lime text with
  /// a hard black outline instead of the gradient-filled/glow text the
  /// other themes use; the blink is a hard on/off (rules §3b Theme E O12
  /// "panels flash on turn change") via [PixelBlink] instead of the eased
  /// `nuFlicker` curve.
  Widget _buildRetroPixel(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = nuReduceMotion(context);
    final size = widget.size;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: PixelBlink(
          period: motion.ctaPulse,
          enabled: !reduceMotion,
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: Size(size, size),
                  painter: _BoltPainter(color: theme.secondary),
                ),
                PixelOutlinedText(
                  text: 'VS',
                  style: TextStyle(
                    fontFamily: theme.h1.fontFamily,
                    fontWeight: FontWeight.w700,
                    fontSize: size * 40 / 84,
                    height: 1,
                    color: theme.primary,
                  ),
                  outlineColor: Colors.black,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// C22 — "'VS' chunky clay letters with a small clay lightning"
  /// (`design/nucatch-component-spec.md` Theme C — Clay Toy); registry CSS
  /// `.vs-mark`/`.vs-mark .bolt` — a flat clay-cream disc (not a gradient
  /// text treatment like Teal Glow/Cosmic) with a small butter-rim bolt
  /// badge at the top-right, idle-bouncing per rules §3b Theme C O12.
  Widget _buildClayToy(NuTheme theme) {
    final size = widget.size;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _bounceController,
          builder: (context, child) {
            final bounce = Curves.easeInOut.transform(_bounceController.value);
            final scale = 1 - 0.05 * bounce;
            return Transform.scale(scale: scale, child: child);
          },
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.container,
                    boxShadow: [
                      BoxShadow(
                        offset: const Offset(0, 6),
                        blurRadius: 12,
                        spreadRadius: -3,
                        color: theme.onSurface.withValues(alpha: 0.3),
                      ),
                    ],
                  ),
                ),
                Text(
                  'VS',
                  style: TextStyle(
                    fontFamily: theme.h1.fontFamily,
                    fontWeight: FontWeight.bold,
                    fontSize: size * 16 / 58,
                    height: 1,
                    color: theme.onSurface,
                  ),
                ),
                Positioned(
                  top: -size * 10 / 58,
                  right: -size * 6 / 58,
                  child:
                      Icon(Icons.bolt, size: size * 18 / 58, color: theme.gold),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// C22 — "'VS' Inter Tight 800 italic, orange" (component-spec §3 Theme
  /// F) — plain static text, no glow/bolt/flicker (`swiss_registry.html`
  /// `.vs-mark`: no animation declared at all).
  Widget _buildBoldSwiss(NuTheme theme) {
    return ExcludeSemantics(
      child: Text(
        'VS',
        style: TextStyle(
          fontFamily: theme.h1.fontFamily,
          fontWeight: FontWeight.w800,
          fontStyle: FontStyle.italic,
          fontSize: widget.size * 22 / 84,
          height: 1,
          color: theme.secondary,
        ),
      ),
    );
  }

  /// Signature motif 7 ("combat accent: red-pen boxes + doodled lightning
  /// VS") + rules §3b O12 ("lightning VS doodle redraws... 400ms") —
  /// registry `.vs-mark`: red-pen "VS" in the display font with a small
  /// ink-stroked highlighter-yellow bolt above it, no glow/flicker (Theme
  /// Lock: no glow anywhere). The redraw motif is a tiny continuous
  /// "boil" wiggle (rules O1) reusing [_controller], which already ticks
  /// continuously regardless of theme.
  Widget _buildDoodleNotebook(NuTheme theme) {
    final size = widget.size;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            // 8 discrete steps/loop ("stepped" boil, not a smooth ease).
            final step = (_controller.value * 8).floor() / 8;
            final angle = math.sin(step * 2 * math.pi) * 0.025;
            return Transform.rotate(
              angle: angle,
              child: SizedBox(
                width: size,
                height: size,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      top: size * 0.08,
                      child: Icon(Icons.bolt,
                          size: size * 0.26,
                          color: theme.gold,
                          shadows: [Shadow(color: theme.outline)]),
                    ),
                    Text(
                      'VS',
                      style: TextStyle(
                        fontFamily: theme.display.fontFamily,
                        fontWeight: FontWeight.w700,
                        fontSize: size * 40 / 84,
                        height: 1,
                        color: theme.tertiary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// C22 — HTML `.vs-mark`: 52×52 circle, `#140A2E` fill, 1.5px magenta
  /// border, 16px magenta bloom, skewed Audiowide "VS" text. Motion O12
  /// ("VS lightning strobe ... 150ms strobes") reuses [_controller]'s
  /// flicker curve — no separate 150ms token exists, and this keyframe
  /// already reads as a strobe at this scale.
  Widget _buildNeonArcade(NuTheme theme) {
    final size = widget.size;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final strobe = _flickerOpacity(_controller.value);
            return Opacity(
              opacity: strobe,
              child: Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF140A2E),
                  border: Border.all(color: theme.energy, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                        color: theme.energy.withValues(alpha: 0.7),
                        blurRadius: 16),
                  ],
                ),
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.skewX(-0.14),
                  child: Text(
                    'VS',
                    style: theme.h2.copyWith(
                        fontSize: size * (15 / 52), color: theme.onSurface),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Rules §3b object O12 ("turn passes as a shooting star between panels,
  /// 500ms") — deliberately NOT Teal Glow's lightning bolt + flicker
  /// (Theme D's "calm gravity" tone has no flicker motif for O12): a
  /// continuous shooting-star streak behind the "VS" text, using
  /// `theme.vsHot` — defined specifically for this mark.
  Widget _buildCosmic(NuTheme theme) {
    final size = widget.size;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _starController,
          builder: (context, child) {
            return SizedBox(
              width: size,
              height: size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          theme.vsHot.withValues(alpha: 0.7),
                          theme.vsHot.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                  CustomPaint(
                    size: Size(size, size),
                    painter: _ShootingStarPainter(
                      t: _starController.value,
                      starColor: Colors.white,
                      trailColor: theme.primaryBright,
                    ),
                  ),
                  ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (bounds) => LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.white, theme.vsHot, theme.tertiary],
                    ).createShader(bounds),
                    child: Text(
                      'VS',
                      style: TextStyle(
                        fontFamily: theme.h1.fontFamily,
                        fontWeight: FontWeight.w700,
                        fontStyle: FontStyle.italic,
                        fontSize: size * 40 / 84,
                        height: 1,
                        color: theme.onSurface,
                        shadows: [
                          Shadow(
                              color: theme.vsHot.withValues(alpha: 0.85),
                              blurRadius: 8),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTealGlow(NuTheme theme) {
    final size = widget.size;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Opacity(
              opacity: _flickerOpacity(_controller.value),
              child: child,
            );
          },
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [_glowInner, _glowOuter],
                    ),
                  ),
                ),
                CustomPaint(
                  size: Size(size, size),
                  painter: _BoltPainter(),
                ),
                ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (bounds) => _gradVs.createShader(bounds),
                  child: Text(
                    'VS',
                    style: TextStyle(
                      fontFamily: theme.h1.fontFamily,
                      fontWeight: FontWeight.w700,
                      fontStyle: FontStyle.italic,
                      fontSize: size * 40 / 84,
                      height: 1,
                      color: theme.onSurface,
                      shadows: const [
                        Shadow(color: _textShadow, blurRadius: 6),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// C22 — "'VS' Orbitron inside two converging lock-on reticles"
  /// (`design/nucatch-component-spec.md` Theme H). Registry `.vs-mark` is a
  /// tall hexagon ([HoloTallHexClipper]) with a 1.5px amber border + glow —
  /// the static board shows this frame, not literal reticle rings (R1); the
  /// `_controller` flicker drives a glow breathe standing in for O12's
  /// "lock-on reticles converge" pulse.
  Widget _buildHoloHud(NuTheme theme) {
    final size = widget.size;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final t = _flickerOpacity(_controller.value);
            final glowBlur =
                ui.lerpDouble(theme.glowBlurMin, theme.glowBlurMax * 1.2, t)!;
            return SizedBox(
              width: size,
              height: size,
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                        color: theme.tertiary.withValues(alpha: 0.5),
                        blurRadius: glowBlur),
                  ],
                ),
                child: ClipPath(
                  clipper: const HoloTallHexClipper(),
                  child: Container(
                    padding: EdgeInsets.all(theme.outlineWidth * 1.5),
                    color: theme.tertiary,
                    child: ClipPath(
                      clipper: const HoloTallHexClipper(),
                      child: Container(
                        alignment: Alignment.center,
                        color: const Color(0xFF071628),
                        child: Text(
                          'VS',
                          style: theme.display.copyWith(
                            fontSize: size * 14 / 52,
                            color: theme.tertiary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// `M52 6L34 40h12L36 84l24-46H48z` in a 90×90 viewBox, scaled to the
/// painter's actual size — same raw-SVG-coordinates + `canvas.scale(s,s)`
/// technique as `NuRankBadge`'s shield painter.
class _BoltPainter extends CustomPainter {
  /// Defaults to Teal Glow's own [_boltColor] literal; [NuVsMark]'s
  /// retroPixel build passes `theme.secondary` instead (a flat pixel-art
  /// fill, no gradient).
  final Color color;

  _BoltPainter({this.color = _boltColor});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 90;
    canvas.scale(s, s);
    final path = Path()
      ..moveTo(52, 6)
      ..lineTo(34, 40)
      ..relativeLineTo(12, 0) // h12 -> (46, 40)
      ..lineTo(36, 84)
      ..relativeLineTo(24, -46) // l24-46 -> (60, 38)
      ..lineTo(48, 38) // H48, same y
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _BoltPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// A small star + fading tail sweeping diagonally behind the "VS" text,
/// looping continuously (rules §3b Theme D O12). Fades in/out near the
/// ends of its path so the loop reset isn't a visible jump-cut.
class _ShootingStarPainter extends CustomPainter {
  final double t;
  final Color starColor;
  final Color trailColor;

  _ShootingStarPainter({
    required this.t,
    required this.starColor,
    required this.trailColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final start = Offset(size.width * 0.08, size.height * 0.12);
    final end = Offset(size.width * 0.92, size.height * 0.88);
    final pos = Offset.lerp(start, end, t)!;
    final dir = end - start;
    final tailEnd = pos - dir * 0.18;
    final edgeFade = math.sin(t * math.pi).clamp(0.0, 1.0);
    if (edgeFade <= 0.01) return;

    canvas.drawLine(
      pos,
      tailEnd,
      Paint()
        ..shader = ui.Gradient.linear(pos, tailEnd, [
          trailColor.withValues(alpha: 0.8 * edgeFade),
          trailColor.withValues(alpha: 0),
        ])
        ..strokeWidth = size.width * 0.03
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      pos,
      size.width * 0.025,
      Paint()..color = starColor.withValues(alpha: edgeFade),
    );
  }

  @override
  bool shouldRepaint(covariant _ShootingStarPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.starColor != starColor ||
      oldDelegate.trailColor != trailColor;
}
