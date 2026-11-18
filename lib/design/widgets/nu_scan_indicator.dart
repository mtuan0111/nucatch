import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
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
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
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
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(theme);
      default:
        throw UnimplementedError(
            'NuScanIndicator for ${theme.id} is not implemented yet.');
    }
  }

  static const _size = 240.0;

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
