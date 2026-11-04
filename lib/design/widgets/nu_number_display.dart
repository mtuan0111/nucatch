import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// `design/nucatch-component-spec.md` §2 C17: "big Display number +
/// countdown indicator; phase: flash, hold, hide".
enum NuNumberPhase { flash, hold, hide }

/// C17 — the big memorize-phase number with a countdown ring
/// (component-spec §2/§3 C17: "~240 box phone").
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C17 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
///
/// Intentionally non-animated for this pass (no number pop-in, ring drain,
/// or ray rotation — rules §3b Theme A O6): this is a static-mockup build
/// with demo data, not wired to a real turn timer yet. [progress] renders
/// the ring at a fixed value; wiring a live countdown is for when this
/// connects to `TurnBloc`.
class NuNumberDisplay extends StatelessWidget {
  final String value;

  /// Countdown ring fill, 0..1 (1 = full time remaining).
  final double progress;
  final NuNumberPhase phase;

  const NuNumberDisplay({
    super.key,
    required this.value,
    this.progress = 1.0,
    this.phase = NuNumberPhase.hold,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.tealGlow:
        return _buildTealGlow(context, theme);
      default:
        throw UnimplementedError(
            'NuNumberDisplay for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(BuildContext context, NuTheme theme) {
    final size = nuIsTablet(context) ? 260.0 : 220.0;
    if (phase == NuNumberPhase.hide) {
      return SizedBox(width: size, height: size);
    }
    final ringSize = size * 0.82;
    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RaysPainter(color: theme.primary),
          child: Center(
            child: SizedBox(
              width: ringSize,
              height: ringSize,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(
                          0xFF062A2A), // Teal Glow's own mid gradient stop
                    ),
                  ),
                  CustomPaint(
                    size: Size(ringSize, ringSize),
                    painter: _CountdownRingPainter(
                        progress: progress, color: theme.primary),
                  ),
                  // Pick Right's `questionExpression` (e.g. "123 + 456 = ?")
                  // can run far longer than a short memorized number —
                  // `FittedBox` shrinks it to fit the ring's inner diameter
                  // instead of overflowing; short numeric values render at
                  // the same fixed 72px as before (never scaled up past it).
                  SizedBox(
                    width: ringSize * 0.78,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        value,
                        style: theme.display.copyWith(
                          fontSize: 72,
                          shadows: [
                            Shadow(
                                color: theme.primary.withValues(alpha: 0.6),
                                blurRadius: 24),
                            const Shadow(
                                color: Color(0xFF0B5E43), offset: Offset(0, 6)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CountdownRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  _CountdownRingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(7, 7, size.width - 14, size.height - 14);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress.clamp(0.0, 1.0),
        false, paint);
  }

  @override
  bool shouldRepaint(covariant _CountdownRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class _RaysPainter extends CustomPainter {
  final Color color;

  _RaysPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..color = color.withValues(alpha: 0.08)
      ..strokeWidth = 2;
    const rayCount = 16;
    final inner = size.width * 0.42;
    final outer = size.width * 0.5;
    for (var i = 0; i < rayCount; i++) {
      final angle = 2 * math.pi * i / rayCount;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
          center + direction * inner, center + direction * outer, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RaysPainter oldDelegate) =>
      oldDelegate.color != color;
}
