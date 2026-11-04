import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// `design/canvas/NuRadar.dc.html` `tone` prop.
enum NuRadarTone { primary, tertiary }

/// `--nu-motion-sweep` — the sweep rotation's full-turn duration. Scoped to
/// this one widget (its only consumer), same "one-off token" convention as
/// `NuGlassPanel`'s literal shadow color.
const _sweepDuration = Duration(milliseconds: 2400);

/// `--nu-elev-combat`'s glow term (`0 0 26px rgba(255,77,141,.45)`) — no
/// reusable `NuTheme` slot (`gradCombat`/`edgeCombat` cover the fill/edge,
/// not this specific glow alpha).
const _combatGlow = Color(0x73FF4D8D);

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
  final bool center;

  const NuRadar({
    super.key,
    this.tone = NuRadarTone.primary,
    this.size = 140,
    this.center = false,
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
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    _syncSweep(reduceMotion);
    switch (theme.id) {
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuRadar for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(NuTheme theme) {
    final pink = widget.tone == NuRadarTone.tertiary;
    final fill = pink ? const Color(0x33FF4D8D) : const Color(0x5956A091);
    final ring = pink ? const Color(0x61FF4D8D) : const Color(0x736EDC96);
    final glow = pink ? const Color(0x4DFF4D8D) : const Color(0x5950C878);
    final sweep = pink ? const Color(0x73FF4D8D) : const Color(0x8C78FFA0);
    final size = widget.size;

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
              top: size / 2 - 0.5,
              child: Container(height: 1, color: ring),
            ),
            Positioned(
              top: 0,
              bottom: 0,
              left: size / 2 - 0.5,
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
            Positioned(
              left: size * 0.26,
              top: size * 0.30,
              child: Container(
                width: size * 0.04,
                height: size * 0.04,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.gold,
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x8CFFC83D),
                        blurRadius: 14), // --nu-glow-gold
                  ],
                ),
              ),
            ),
            Positioned(
              right: size * 0.24,
              bottom: size * 0.30,
              child: Container(
                width: size * 0.035,
                height: size * 0.035,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.primary,
                  boxShadow: [
                    BoxShadow(color: theme.glowPrimary, blurRadius: 22)
                  ],
                ),
              ),
            ),
            if (widget.center)
              Container(
                width: size * 0.24,
                height: size * 0.24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: theme.gradCombat,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                        offset: const Offset(0, 6), color: theme.edgeCombat),
                    const BoxShadow(color: _combatGlow, blurRadius: 26),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 2,
                          color: Colors.white.withValues(alpha: 0.4),
                        ),
                      ),
                      Icon(
                        Icons.bluetooth,
                        size: size * 0.12,
                        color: const Color(0xFFFFE6EF),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
