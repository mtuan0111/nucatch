import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/nu_reduce_motion.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';
import '../theme/themes/holo_hud.dart';

/// C24 — the Bluetooth-lobby radar/scanning animation (component-spec
/// §2/§3 C24: "Pink radar: concentric rings + `SweepGradient` sweep +
/// gold/mint blips around a pink Bluetooth tile", size 240; rules §3b
/// Theme A: "radar sweep 2.4s").
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C24 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuScanIndicator extends StatefulWidget {
  const NuScanIndicator({super.key});

  @override
  State<NuScanIndicator> createState() => _NuScanIndicatorState();
}

class _NuScanIndicatorState extends State<NuScanIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2400));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final theme = Theme.of(context).extension<NuTheme>()!;
    // Rules §3b Theme C O11 ("Clay radar = bouncing dots ... 1.2s loop") —
    // a shorter loop than Teal Glow/Cosmic's 2.4s sweep.
    _controller.duration = theme.id == NuThemeId.clayToy
        ? const Duration(milliseconds: 1200)
        : const Duration(milliseconds: 2400);
    final reduceMotion = nuReduceMotion(context);
    if (reduceMotion) {
      if (_controller.isAnimating) _controller.stop();
    } else if (!_controller.isAnimating) {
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
      case NuThemeId.cosmic:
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
        return _buildClayToy(theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(theme);
      default:
        throw UnimplementedError(
            'NuScanIndicator for ${theme.id} is not implemented yet.');
    }
  }

  /// C24 — "'SEARCHING' + blinking dots, pixel radar rings"
  /// (`design/nucatch-component-spec.md` Theme E C24) — square concentric
  /// rings + a stepped rotating quadrant highlight (rules §3b Theme E O11
  /// "stepped", [StepCurve]) instead of the smooth `SweepGradient`, square
  /// blips, and a flat bluetooth tile; "SEARCHING" label blinks its
  /// trailing dots via [PixelBlink].
  Widget _buildRetroPixel(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = nuReduceMotion(context);
    const stepCurve = StepCurve(4);

    return RepaintBoundary(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final quadrant =
                  (stepCurve.transform(_controller.value) * 4).round() % 4;
              const alignments = [
                Alignment.topRight,
                Alignment.bottomRight,
                Alignment.bottomLeft,
                Alignment.topLeft,
              ];
              return SizedBox(
                width: _size,
                height: _size,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    for (var i = 1; i <= 4; i++)
                      Positioned(
                        left: _size / 2 - (_size / 2) * i / 4,
                        right: _size / 2 - (_size / 2) * i / 4,
                        top: _size / 2 - (_size / 2) * i / 4,
                        bottom: _size / 2 - (_size / 2) * i / 4,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                              border: Border.all(
                                  color: theme.primary.withValues(alpha: 0.5))),
                        ),
                      ),
                    Align(
                      alignment: alignments[quadrant],
                      child: Container(
                        width: _size / 2,
                        height: _size / 2,
                        color: theme.primary.withValues(alpha: 0.25),
                      ),
                    ),
                    for (final blip in const [
                      Alignment(-0.5, -0.3),
                      Alignment(0.6, -0.5),
                      Alignment(-0.4, 0.6),
                      Alignment(0.5, 0.5),
                    ])
                      Align(
                        alignment: blip,
                        child: Container(
                            width: 8, height: 8, color: theme.secondary),
                      ),
                    PixelChrome(
                      fill: theme.primary,
                      outline: theme.outline,
                      outlineWidth: theme.outlineWidth,
                      notch: 0,
                      shadowDepth: 0,
                      bevel: false,
                      width: 56,
                      height: 56,
                      child: Icon(Icons.bluetooth,
                          color: retroPixelOnColor(theme, theme.primary),
                          size: 28),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('SEARCHING',
                  style: theme.label.copyWith(color: theme.primary)),
              PixelBlink(
                period: motion.ctaPulse,
                enabled: !reduceMotion,
                child: Text('...',
                    style: theme.label.copyWith(color: theme.primary)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// C24 — "Thick looping progress bar + 'Searching' label" (component-spec
  /// §3 Theme F) — no radar circle/Bluetooth badge at all, a structurally
  /// different look from every other theme's C24.
  Widget _buildBoldSwiss(NuTheme theme) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          // A short filled segment sweeping left->right, looping — "thick
          // looping progress bar".
          final start = (t * 1.3 - 0.3).clamp(0.0, 1.0);
          final end = (t * 1.3).clamp(0.0, 1.0);
          return SizedBox(
            width: 240,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 8,
                  width: double.infinity,
                  color: theme.track,
                  child: Stack(
                    children: [
                      FractionallySizedBox(
                        alignment: Alignment((start + end) - 1, 0),
                        widthFactor: (end - start).clamp(0.02, 1.0),
                        child: Container(color: theme.primary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text('Searching…',
                    style: theme.label.copyWith(color: theme.onSurface)),
              ],
            ),
          );
        },
      ),
    );
  }

  /// C24 — "Pencil scribble loop spinner" (component-spec §3 Theme G).
  /// Deliberately NOT [_RadarPainter]'s concentric-rings-and-sweep look
  /// (the registry's own C23-24 cell shows a single rotating hand-drawn
  /// loop glyph, no rings at all) — a small ink spiral rotating at rules
  /// §3b's 1.2s/loop (this controller's own duration stays the shared
  /// 2.4s; halving its value here reaches 1.2s without touching the
  /// shared, unconditional `initState`). The registry's own "searching…"
  /// caption is caller-supplied copy, not drawn by this widget in any
  /// theme (no current caller passes one — see `grep -rn NuScanIndicator
  /// lib/`), so none is added here either (localization rule: never
  /// hardcode a user-facing string).
  Widget _buildDoodleNotebook(NuTheme theme) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final loopT = (_controller.value * 2) % 1.0;
          return SizedBox(
            width: _size,
            height: _size,
            child: Center(
              child: Transform.rotate(
                angle: loopT * 2 * math.pi,
                child: CustomPaint(
                  size: const Size(60, 60),
                  painter: _DoodleLoopPainter(color: theme.outline),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  static const _size = 240.0;

  /// C24 — "Bouncing clay dots + clay signal arcs"
  /// (`design/nucatch-component-spec.md` Theme C — Clay Toy); registry CSS
  /// `.scan`/`.scan .dot`/`.scan .ico` — a much smaller flat coral-tint
  /// disc (116px, scaled up here to this widget's shared 240px footprint)
  /// with 3 bouncing coral dots around a coral-rim Bluetooth glyph —
  /// deliberately NOT Teal Glow/Cosmic's rings + crosshair + sweep
  /// (rules §3b Theme C O11 only calls for bouncing dots, no sweep wedge).
  Widget _buildClayToy(NuTheme theme) {
    const discSize = _size * (116 / 240);
    const dotPositions = [
      Alignment(0, -0.69), // d1: top:18px of 116 → ~ -0.69
      Alignment(-0.38, 0.59), // d2: bottom:24px, left:28px
      Alignment(0.38, 0.59), // d3: bottom:24px, right:28px
    ];
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return SizedBox(
            width: _size,
            height: _size,
            child: Center(
              child: SizedBox(
                width: discSize,
                height: discSize,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFFFE4DC),
                      ),
                    ),
                    Icon(Icons.bluetooth, color: theme.error, size: 24),
                    for (var i = 0; i < dotPositions.length; i++)
                      Align(
                        alignment: dotPositions[i],
                        child: Builder(builder: (context) {
                          final phase = i / dotPositions.length;
                          final bounce = (0.5 +
                                  0.5 *
                                      math.sin((_controller.value + phase) *
                                          2 *
                                          math.pi))
                              .clamp(0.0, 1.0);
                          final scale = 0.7 + 0.5 * bounce;
                          return Transform.scale(
                            scale: scale,
                            child: Container(
                              width: discSize * (9 / 116),
                              height: discSize * (9 / 116),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: theme.secondary,
                              ),
                            ),
                          );
                        }),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// C24 — "Neon radar arcs (cyan) on the grid floor" (component-spec §3
  /// Theme B C24); HTML `.scan`: a grid-pattern circle (not Teal/Cosmic's
  /// crosshair+sweep+blips radar), 2 concentric cyan rings, a centered
  /// radar icon. Motion O11 ("neon radar arcs ... 2s loop") drives a
  /// rotating arc segment in [_NeonRadarPainter].
  Widget _buildNeonArcade(NuTheme theme) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return SizedBox(
            width: _size,
            height: _size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(_size, _size),
                  painter: _NeonRadarPainter(
                      t: _controller.value, color: theme.primary),
                ),
                Icon(Icons.radar, color: theme.primary, size: 48),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Component board C23-24 samples the same crosshair-ring-and-sweep radar
  /// Teal Glow already builds (rings + crosshair + rotating `SweepGradient`
  /// wedge + blips) — not this widget's earlier "pulsing star signal"
  /// interpretation of signature motif 7, which the board doesn't actually
  /// show for this component. Reuses [_RadarPainter] directly with Cosmic's
  /// own aurora-teal palette.
  Widget _buildCosmic(NuTheme theme) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return SizedBox(
            width: _size,
            height: _size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(_size, _size),
                  painter: _RadarPainter(
                    t: _controller.value,
                    color: theme.primary,
                    blipGold: theme.gold,
                    blipMint: theme.tertiary,
                  ),
                ),
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [Colors.white, theme.primary],
                    ),
                    boxShadow: [
                      BoxShadow(
                          color: theme.glowPrimary.withValues(alpha: 0.7),
                          blurRadius: 20),
                    ],
                  ),
                  child: const Icon(Icons.bluetooth,
                      color: Colors.white, size: 28),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTealGlow(NuTheme theme) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return SizedBox(
            width: _size,
            height: _size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(_size, _size),
                  painter: _RadarPainter(
                    t: _controller.value,
                    color: theme.tertiary,
                    blipGold: theme.gold,
                    blipMint: theme.primary,
                  ),
                ),
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.tertiary,
                    boxShadow: [
                      BoxShadow(
                          color: theme.tertiary.withValues(alpha: 0.6),
                          blurRadius: 16),
                    ],
                  ),
                  child: const Icon(Icons.bluetooth,
                      color: Colors.white, size: 28),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// C24 — "Concentric scan rings + rotating sweep + 'SCANNING' ticker"
  /// (`design/nucatch-component-spec.md` Theme H). Registry `.scan`: 3
  /// concentric cyan-faint rings + a rotating conic-gradient sweep (2.4s,
  /// matching this widget's own controller duration) around a bare radar
  /// glyph — reuses [HoloScanRingsPainter]
  /// (`lib/design/theme/themes/holo_hud.dart`). The "SCANNING" ticker isn't
  /// baked into this widget (neither is a caption in the other themes'
  /// builds) — composed by the host screen alongside it.
  Widget _buildHoloHud(NuTheme theme) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return SizedBox(
            width: _size,
            height: _size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(_size, _size),
                  painter: HoloScanRingsPainter(
                    sweepAngle: _controller.value * 2 * math.pi,
                    ringColor: theme.outlineVariant,
                    sweepColor: theme.outline,
                  ),
                ),
                Icon(Icons.radar, color: theme.primary, size: 40),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  final double t;
  final Color color;
  final Color blipGold;
  final Color blipMint;

  _RadarPainter({
    required this.t,
    required this.color,
    required this.blipGold,
    required this.blipMint,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxR = size.width / 2;

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: 0.3);
    for (var i = 1; i <= 4; i++) {
      canvas.drawCircle(center, maxR * i / 4, ringPaint);
    }
    canvas.drawLine(Offset(center.dx - maxR, center.dy),
        Offset(center.dx + maxR, center.dy), ringPaint);
    canvas.drawLine(Offset(center.dx, center.dy - maxR),
        Offset(center.dx, center.dy + maxR), ringPaint);

    final sweepPaint = Paint()
      ..shader = SweepGradient(
        colors: [color.withValues(alpha: 0), color.withValues(alpha: 0.45)],
        stops: const [0, 1],
        transform: GradientRotation(t * 2 * math.pi),
      ).createShader(Rect.fromCircle(center: center, radius: maxR));
    canvas.drawCircle(center, maxR, sweepPaint);

    final rnd = math.Random(3); // fixed seed: deterministic blip positions
    final blipColors = [blipGold, blipMint];
    for (var i = 0; i < 4; i++) {
      final angle = rnd.nextDouble() * 2 * math.pi;
      final r = maxR * (0.3 + rnd.nextDouble() * 0.6);
      final pos = center + Offset(math.cos(angle), math.sin(angle)) * r;
      final blipColor = blipColors[i % blipColors.length];
      final pulse =
          (0.5 + 0.5 * math.sin((t * 2 * math.pi) + i)).clamp(0.3, 1.0);
      canvas.drawCircle(
          pos, 4, Paint()..color = blipColor.withValues(alpha: pulse));
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.color != color;
}

/// A single hand-drawn spiral stroke — registry `#i-loop` symbol
/// (`M12 4c5 0 8 3 8 7s-3.5 7-7 6c-2.4-.6-3.5-2.5-3-4.3.4-1.5 1.8-2 3-1.6`),
/// approximated as an Archimedean-ish spiral path rather than porting the
/// exact bezier, since only its silhouette (a pencil "loop") matters here.
class _DoodleLoopPainter extends CustomPainter {
  final Color color;
  const _DoodleLoopPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxR = size.shortestSide * 0.42;
    final path = Path();
    const turns = 1.6;
    const steps = 48;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final angle = t * turns * 2 * math.pi;
      final r = maxR * t;
      final p = center + Offset(math.cos(angle), math.sin(angle)) * r;
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _DoodleLoopPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// HTML `.scan`: a grid-pattern background (`repeating-linear-gradient`
/// both axes) + 2 concentric inset rings (`::before`/`::after`), all
/// `rgba(cyan,.12-.3)`, plus a rotating arc segment standing in for motion
/// O11 ("neon radar arcs ... 2s loop") — the static mockup has no sweep.
class _NeonRadarPainter extends CustomPainter {
  final double t;
  final Color color;
  _NeonRadarPainter({required this.t, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxR = size.width / 2;

    final gridPaint = Paint()
      ..color = color.withValues(alpha: 0.12)
      ..strokeWidth = 1;
    final spacing = size.width / 8;
    for (var x = 0.0; x <= size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = 0.0; y <= size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: 0.3);
    canvas.drawCircle(center, maxR, ringPaint);
    canvas.drawCircle(center, maxR * 0.72, ringPaint);
    canvas.drawCircle(center, maxR * 0.44, ringPaint);

    final sweepPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = color.withValues(alpha: 0.6);
    final sweepStart = t * 2 * math.pi;
    canvas.drawArc(Rect.fromCircle(center: center, radius: maxR * 0.72),
        sweepStart, math.pi / 3, false, sweepPaint);
  }

  @override
  bool shouldRepaint(covariant _NeonRadarPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.color != color;
}
