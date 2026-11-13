import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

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
      default:
        throw UnimplementedError(
            'NuScanIndicator for ${theme.id} is not implemented yet.');
    }
  }

  static const _size = 240.0;

  /// Signature motif 7 ("combat screens use... a pulsing star signal") +
  /// rules §3b O11 ("star signal pulses outward... 2s loop") —
  /// deliberately NOT Teal Glow's rotating crosshair/sweep radar: staggered
  /// expanding-and-fading rings (a "ping") from a central glowing star,
  /// with the same twinkling star blips.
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
                  painter: _StarSignalPainter(
                    t: _controller.value,
                    ringColor: theme.primaryBright,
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

/// Staggered expanding-and-fading ring pulses ("star signal") + twinkling
/// star blips (rules §3b Theme D O11).
class _StarSignalPainter extends CustomPainter {
  final double t;
  final Color ringColor;
  final Color blipGold;
  final Color blipMint;

  _StarSignalPainter({
    required this.t,
    required this.ringColor,
    required this.blipGold,
    required this.blipMint,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxR = size.width / 2;

    const ringCount = 3;
    for (var i = 0; i < ringCount; i++) {
      final phase = (t + i / ringCount) % 1.0;
      final r = maxR * phase;
      final alpha = (1 - phase) * 0.5;
      if (alpha <= 0.01) continue;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = ringColor.withValues(alpha: alpha),
      );
    }

    final rnd = math.Random(3); // fixed seed: deterministic blip positions
    final blipColors = [blipGold, blipMint];
    for (var i = 0; i < 4; i++) {
      final angle = rnd.nextDouble() * 2 * math.pi;
      final r = maxR * (0.4 + rnd.nextDouble() * 0.5);
      final pos = center + Offset(math.cos(angle), math.sin(angle)) * r;
      final blipColor = blipColors[i % blipColors.length];
      final twinkle =
          (0.5 + 0.5 * math.sin((t * 2 * math.pi * 2) + i)).clamp(0.3, 1.0);
      canvas.drawCircle(
          pos, 3, Paint()..color = blipColor.withValues(alpha: twinkle));
    }
  }

  @override
  bool shouldRepaint(covariant _StarSignalPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.ringColor != ringColor ||
      oldDelegate.blipGold != blipGold ||
      oldDelegate.blipMint != blipMint;
}
