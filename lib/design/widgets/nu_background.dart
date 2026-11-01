import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// C01 — the full-screen gradient/motif/ambient layer every screen sits on.
/// `design/nucatch-component-spec.md` §2/§3 C01.
///
/// Builds its look per [NuTheme.id] — only Neon Arcade is implemented so far
/// (grid floor, retro sunset, starfield, scanlines — rules §3 Theme B
/// signature motif 2, §3b object O1).
class NuBackground extends StatefulWidget {
  final Widget child;

  const NuBackground({super.key, required this.child});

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
        AnimationController(vsync: this, duration: const Duration(seconds: 1));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = Theme.of(context).extension<NuMotion>()!;
    _controller.duration = motion.ambient;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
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
      default:
        throw UnimplementedError(
            'NuBackground for ${theme.id} is not implemented yet.');
    }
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
                    accent: theme.accent,
                    gold: theme.gold,
                  ),
                ),
              ),
            ),
            widget.child,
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

  _NeonBackgroundPainter({
    required this.t,
    required this.primary,
    required this.accent,
    required this.gold,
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
    final sliceGap = Paint()..color = const Color(0xFF0B0420);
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
      oldDelegate.gold != gold;
}
