import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/nu_reduce_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';

/// `design/canvas/NuRadar.dc.html` `tone` prop.
enum NuRadarTone { primary, tertiary }

/// `--nu-motion-sweep` — the sweep rotation's full-turn duration. Scoped to
/// this one widget (its only consumer), same "one-off token" convention as
/// `NuGlassPanel`'s literal shadow color.
const _sweepDuration = Duration(milliseconds: 2400);

/// C-series background flourish — a sweeping radar circle
/// (`design/canvas/NuRadar.dc.html`): 3 concentric rings, a crosshair, a
/// rotating conic sweep, 2 static "blip" dots, and an optional center
/// bluetooth badge on the combat gradient. Purely decorative
/// (`aria-hidden="true"` in the canvas) — excluded from the semantics tree.
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their look is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuRadar extends StatefulWidget {
  final NuRadarTone tone;
  final double size;

  const NuRadar({
    super.key,
    this.tone = NuRadarTone.primary,
    this.size = 140,
  });

  @override
  State<NuRadar> createState() => _NuRadarState();
}

class _NuRadarState extends State<NuRadar> with SingleTickerProviderStateMixin {
  late final AnimationController _sweepController;

  @override
  void initState() {
    super.initState();
    _sweepController =
        AnimationController(vsync: this, duration: _sweepDuration);
  }

  void _syncSweep(bool reduceMotion) {
    if (!reduceMotion && !_sweepController.isAnimating) {
      _sweepController.repeat();
    } else if (reduceMotion && _sweepController.isAnimating) {
      _sweepController
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _sweepController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    final reduceMotion = nuReduceMotion(context);
    _syncSweep(reduceMotion);
    switch (theme.id) {
      // C24 — "Pulsing star signal rings": every color this method reads
      // (radarFillPrimary/Tertiary, radarRingPrimary/Tertiary,
      // radarGlowPrimary/Tertiary, radarSweepPrimary/Tertiary, gold,
      // glowGold, primary, glowPrimary) is already a theme-parameterized
      // NuTheme field — CosmicTheme already overrides every one of them
      // with its own distinct values (confirmed: nothing else in the
      // codebase consumes the radar* fields, so they exist specifically
      // for this widget). No Teal-Glow-specific literal lives in this
      // method body, so it's shared rather than forked.
      // Clay Toy: `clay_toy.dart` already populates every `radar*` field
      // this method reads (radarFillPrimary/Tertiary, radarRingPrimary/
      // Tertiary, radarGlowPrimary/Tertiary, radarSweepPrimary/Tertiary) at
      // mint/coral-tinted low-alpha values specifically so this purely
      // decorative background flourish can reuse the shared build — no
      // bespoke clay case needed (this is ambient chrome, not one of the
      // "no borders" catalog components R13 governs).
      // Audit (theme-parity/neon-arcade): every color `_buildShared` reads
      // is already a `NuTheme` field; Neon Arcade just needed its own
      // radar*/glowTertiary/glowGold values (added to `neon_arcade.dart`)
      // instead of falling through to the generic Teal-tinted defaults.
      case NuThemeId.cosmic:
      case NuThemeId
            .lunarNewYear: // every radar*/glow* field is NuTheme-parameterized
      case NuThemeId
            .christmasNewYear: // every radar*/glow* field is NuTheme-parameterized
      case NuThemeId.tealGlow:
      case NuThemeId.clayToy:
      case NuThemeId.holoHud:
      case NuThemeId.neonArcade:
        return _buildShared(theme);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(theme);
      case NuThemeId.boldSwiss:
        // No radar motif in Bold Swiss: its C24 cell is a looping progress
        // bar + "Searching" label (`NuScanIndicator`'s own boldSwiss
        // build), not a background radar flourish, and this widget's
        // glow/ring recipe would violate "no gradients, no glows" (Theme
        // Lock F) anyway. Purely decorative (`ExcludeSemantics`) — an empty
        // box is a faithful "no additional decoration" render, not a bug.
        return const SizedBox.shrink();
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(theme);
      default:
        throw UnimplementedError(
            'NuRadar for ${theme.id} is not implemented yet.');
    }
  }

  /// C24 — "pixel radar rings" (`design/nucatch-component-spec.md` Theme E
  /// C24) — concentric square outlines (no blur/glow) and a stepped
  /// rotating wedge (4 positions, [StepCurve]) instead of the smooth
  /// `SweepGradient`, matching Theme Lock E's "no smooth gradients or
  /// glows, perfectly aligned pixels".
  Widget _buildRetroPixel(NuTheme theme) {
    final pink = widget.tone == NuRadarTone.tertiary;
    final ring = pink ? theme.radarRingTertiary : theme.radarRingPrimary;
    final fill = pink ? theme.radarFillTertiary : theme.radarFillPrimary;
    final size = widget.size / 1.2;
    const stepCurve = StepCurve(4);

    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(color: fill, width: size, height: size),
            for (final inset in [0.0, 0.14, 0.28, 0.42])
              Positioned(
                left: size * inset,
                right: size * inset,
                top: size * inset,
                bottom: size * inset,
                child: DecoratedBox(
                  decoration: BoxDecoration(border: Border.all(color: ring)),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              top: size * 0.50,
              child: Container(height: 2, color: ring),
            ),
            Positioned(
              top: 0,
              bottom: 0,
              left: size * 0.50,
              child: Container(width: 2, color: ring),
            ),
            AnimatedBuilder(
              animation: _sweepController,
              builder: (context, child) {
                final step = stepCurve.transform(_sweepController.value);
                final quadrant = (step * 4).round() % 4;
                const alignments = [
                  Alignment.topRight,
                  Alignment.bottomRight,
                  Alignment.bottomLeft,
                  Alignment.topLeft,
                ];
                return Align(
                  alignment: alignments[quadrant],
                  child: Container(
                    width: size / 2,
                    height: size / 2,
                    color: ring.withValues(alpha: 0.35),
                  ),
                );
              },
            ),
            Positioned.fill(
              child: Align(
                alignment: const Alignment(-0.56, -0.60),
                child: Container(
                    width: size * 0.06, height: size * 0.06, color: theme.gold),
              ),
            ),
            Positioned.fill(
              child: Align(
                alignment: const Alignment(0.56, 0.60),
                child: Container(
                    width: size * 0.06,
                    height: size * 0.06,
                    color: theme.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// No dedicated registry row for this purely-decorative background
  /// flourish, and Theme Lock forbids gradients/glow/blur entirely — a
  /// flat ink-outlined "hand-drawn compass" instead of [_buildShared]'s
  /// radial-fill-and-glow rings: concentric wobbly circles, a crosshair,
  /// and a rotating needle line standing in for the sweep.
  Widget _buildDoodleNotebook(NuTheme theme) {
    final pink = widget.tone == NuRadarTone.tertiary;
    final accent = pink ? theme.tertiary : theme.primary;
    final size = widget.size / 1.2;

    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: AnimatedBuilder(
          animation: _sweepController,
          builder: (context, _) => CustomPaint(
            painter: _DoodleCompassPainter(
              t: _sweepController.value,
              ink: theme.outline,
              accent: accent,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShared(NuTheme theme) {
    final pink = widget.tone == NuRadarTone.tertiary;
    final fill = pink ? theme.radarFillTertiary : theme.radarFillPrimary;
    final ring = pink ? theme.radarRingTertiary : theme.radarRingPrimary;
    final glow = pink ? theme.radarGlowTertiary : theme.radarGlowPrimary;
    final sweep = pink ? theme.radarSweepTertiary : theme.radarSweepPrimary;
    final size = widget.size / 1.2;

    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [fill, fill.withValues(alpha: 0)],
                  stops: const [0, 0.72],
                ),
                border: Border.all(color: ring, width: 2),
                boxShadow: [BoxShadow(color: glow, blurRadius: 18)],
              ),
            ),
            for (final inset in [0.12, 0.26, 0.40])
              Positioned(
                left: size * inset,
                right: size * inset,
                top: size * inset,
                bottom: size * inset,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: ring),
                  ),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              top: size * 0.50,
              child: Container(height: 1, color: ring),
            ),
            // adjust the left to be half of the with size of the radar
            Positioned(
              top: 0,
              bottom: 0,
              left: size * 0.50,
              child: Container(width: 1, color: ring),
            ),
            ClipOval(
              child: AnimatedBuilder(
                animation: _sweepController,
                builder: (context, child) {
                  return Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      gradient: SweepGradient(
                        transform: GradientRotation(
                            _sweepController.value * 2 * math.pi),
                        colors: [
                          sweep,
                          sweep.withValues(alpha: 0),
                          sweep.withValues(alpha: 0)
                        ],
                        stops: const [0, 80 / 360, 1],
                      ),
                    ),
                  );
                },
              ),
            ),
            Positioned.fill(
              child: Align(
                alignment: const Alignment(-0.56, -0.60),
                child: Container(
                  width: size * 0.04,
                  height: size * 0.04,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.gold,
                    boxShadow: [
                      BoxShadow(color: theme.glowGold, blurRadius: 14),
                    ],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: Align(
                alignment: const Alignment(0.56, 0.60),
                child: Container(
                  width: size * 0.04,
                  height: size * 0.04,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.primary,
                    boxShadow: [
                      BoxShadow(color: theme.glowPrimary, blurRadius: 22)
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A hand-drawn-looking compass: 3 concentric ink rings, a crosshair, and
/// a rotating needle line (standing in for [_buildShared]'s gradient
/// sweep) with two small accent dot "blips" — everything flat/opaque, no
/// gradients or blur per the Theme Lock.
class _DoodleCompassPainter extends CustomPainter {
  final double t;
  final Color ink;
  final Color accent;

  _DoodleCompassPainter(
      {required this.t, required this.ink, required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxR = size.width / 2;
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = ink.withValues(alpha: 0.35);
    for (final f in [1.0, 0.72, 0.44]) {
      canvas.drawCircle(center, maxR * f, ringPaint);
    }
    canvas.drawLine(Offset(center.dx - maxR, center.dy),
        Offset(center.dx + maxR, center.dy), ringPaint);
    canvas.drawLine(Offset(center.dx, center.dy - maxR),
        Offset(center.dx, center.dy + maxR), ringPaint);

    final angle = t * 2 * math.pi;
    final needleEnd =
        center + Offset(math.cos(angle), math.sin(angle)) * maxR * 0.9;
    canvas.drawLine(
      center,
      needleEnd,
      Paint()
        ..color = accent
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );

    for (final f in [(-0.56, -0.60), (0.56, 0.60)]) {
      canvas.drawCircle(
        center + Offset(f.$1 * maxR, f.$2 * maxR),
        maxR * 0.045,
        Paint()..color = accent,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DoodleCompassPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.ink != ink ||
      oldDelegate.accent != accent;
}
