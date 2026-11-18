import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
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

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _flickerDuration);
    _starController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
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

  @override
  void dispose() {
    _controller.dispose();
    _starController.dispose();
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
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    _syncFlicker(reduceMotion);
    switch (theme.id) {
      case NuThemeId.cosmic:
        _syncStar(reduceMotion);
        return _buildCosmic(theme);
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(theme);
      default:
        throw UnimplementedError(
            'NuVsMark for ${theme.id} is not implemented yet.');
    }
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
    canvas.drawPath(path, Paint()..color = _boltColor);
  }

  @override
  bool shouldRepaint(covariant _BoltPainter oldDelegate) => false;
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
