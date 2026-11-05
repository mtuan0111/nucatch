import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// One-shot visual feedback [NuNumberRing] plays when it changes from
/// [none] to [correct]/[wrong] (`design/HANDOFF_teal_glow.md` step 4: "a
/// short scale/glow pulse on the ring for correct and an error-tint shake
/// for wrong"). The caller flips back to [none] once the feedback has been
/// shown (e.g. on the next turn) — [NuNumberRing] itself doesn't time that
/// out, so the same feedback never silently repeats on an unrelated rebuild.
enum NuRingFeedback { none, correct, wrong }

/// nu.css `--nu-color-track`'s sibling for `NuNumberRing.dc.html`'s own SVG
/// track stroke (`#0C3E3B`) — a one-off literal distinct from
/// `NuTheme.track` (`#123537`, `NuHud`'s progress-bar track), no shared slot.
const _trackColor = Color(0xFF0C3E3B);

/// C17 — the big gameplay number with a countdown-arc ring
/// (`design/canvas/NuNumberRing.dc.html`, `design/canvas/nu.css` `.nu-anim-
/// orbit`): a dark disc, a track ring, a glowing primary arc that sweeps
/// from 12 o'clock as [progress] drains, a slow rotating tick ring, and the
/// number itself in big tabular digits.
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C17 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
///
/// Animates itself: changing [progress] tweens the arc smoothly between the
/// old and new value (so a caller can just rebuild on every `TurnBloc` tick
/// without hand-rolling its own animation controller), and the whole widget
/// is wrapped in its own [RepaintBoundary] so that repainting the ring never
/// repaints the rest of the screen.
class NuNumberRing extends StatefulWidget {
  final String value;

  /// Countdown ring fill, 0..1 (1 = full time remaining, 0 = time's up).
  final double progress;
  final double size;
  final NuRingFeedback feedback;

  const NuNumberRing({
    super.key,
    required this.value,
    required this.progress,
    required this.size,
    this.feedback = NuRingFeedback.none,
  });

  @override
  State<NuNumberRing> createState() => _NuNumberRingState();
}

class _NuNumberRingState extends State<NuNumberRing>
    with TickerProviderStateMixin {
  late final AnimationController _progressController;
  late Animation<double> _progressAnimation;
  late final AnimationController _orbitController;
  late final AnimationController _feedbackController;

  @override
  void initState() {
    super.initState();
    _progressAnimation = AlwaysStoppedAnimation(widget.progress);
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    // nu.css `--nu-motion-orbit: 18s` — no shared `NuMotion` slot (every
    // other theme's idle loop is a different duration; this one is specific
    // to this single component), transcribed as a literal.
    _orbitController =
        AnimationController(vsync: this, duration: const Duration(seconds: 18));
    _feedbackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      if (_orbitController.isAnimating) _orbitController.stop();
    } else if (!_orbitController.isAnimating) {
      _orbitController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant NuNumberRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (oldWidget.progress != widget.progress) {
      final from = _progressAnimation.value;
      if (reduceMotion) {
        _progressAnimation = AlwaysStoppedAnimation(widget.progress);
      } else {
        _progressAnimation =
            Tween<double>(begin: from, end: widget.progress).animate(
          CurvedAnimation(parent: _progressController, curve: Curves.easeOut),
        );
        _progressController.forward(from: 0);
      }
    }
    if (oldWidget.feedback == NuRingFeedback.none &&
        widget.feedback != NuRingFeedback.none &&
        !reduceMotion) {
      _feedbackController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    _orbitController.dispose();
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuNumberRing for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(NuTheme theme) {
    return Semantics(
      container: true,
      label: 'Number ${widget.value}',
      child: RepaintBoundary(
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedBuilder(
            animation: Listenable.merge(
                [_progressController, _orbitController, _feedbackController]),
            builder: (context, _) {
              final feedbackT = _feedbackController.value;
              final isWrong = widget.feedback == NuRingFeedback.wrong &&
                  _feedbackController.isAnimating;
              final isCorrect = widget.feedback == NuRingFeedback.correct &&
                  _feedbackController.isAnimating;
              final shakeX = isWrong ? _shakeOffset(feedbackT) : 0.0;
              final pulseScale =
                  isCorrect ? 1 + (0.08 * _pulseEnvelope(feedbackT)) : 1.0;
              return Transform.translate(
                offset: Offset(shakeX, 0),
                child: Transform.scale(
                  scale: pulseScale,
                  child: CustomPaint(
                    painter: _RingPainter(
                      progress: _progressAnimation.value,
                      orbitT: _orbitController.value,
                      wrongTint:
                          isWrong ? (1 - feedbackT).clamp(0.0, 1.0) : 0.0,
                      trackColor: _trackColor,
                      discColor: theme.surface,
                      arcColor: theme.primary,
                      glowColor: theme.glowPrimary,
                      errorColor: theme.error,
                    ),
                    child: Center(
                      child: ExcludeSemantics(
                        // Capped to the ring's own inscribe ratio so longer
                        // values `NuNumberDisplay` reuses this core for
                        // (Pick Right's question expressions, localized
                        // "READY!!"/"GO" countdown text) shrink to fit
                        // instead of overflowing the disc — a no-op for
                        // every short digit value already within this width.
                        child: SizedBox(
                          width: widget.size * 0.78,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              widget.value,
                              style: theme.display.copyWith(
                                // NuNumberRing.dc.html: `fontSize:
                                // round(size * 0.365)`.
                                fontSize: widget.size * 0.365,
                                decoration: TextDecoration.none,
                                shadows: [
                                  Shadow(
                                    color: theme.glowPrimary
                                        .withValues(alpha: 0.7),
                                    blurRadius: 22,
                                  ),
                                ],
                              ),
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
      ),
    );
  }

  /// Damped sine shake, dying out over the feedback window.
  double _shakeOffset(double t) =>
      math.sin(t * math.pi * 6) * 8 * (1 - t).clamp(0.0, 1.0);

  /// Rises then falls within the feedback window (0 → 1 → 0).
  double _pulseEnvelope(double t) => math.sin(t.clamp(0.0, 1.0) * math.pi);
}

class _RingPainter extends CustomPainter {
  final double progress;
  final double orbitT;
  final double wrongTint;
  final Color trackColor;
  final Color discColor;
  final Color arcColor;
  final Color glowColor;
  final Color errorColor;

  _RingPainter({
    required this.progress,
    required this.orbitT,
    required this.wrongTint,
    required this.trackColor,
    required this.discColor,
    required this.arcColor,
    required this.glowColor,
    required this.errorColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    // NuNumberRing.dc.html: viewBox 230, `cx/cy 115`, `r 96`, `stroke-width
    // 15` — kept as exact ratios of the box so the ring scales with [size].
    final radius = size.width * (96 / 230);
    final strokeWidth = size.width * (15 / 230);
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      // transparent
      Paint()..color = Color(0x00000000),
    );
    _paintOrbitTicks(canvas, size * 1.1, center);

    canvas.drawArc(
      rect,
      0,
      2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = trackColor,
    );

    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    if (sweep <= 0) return;
    final effectiveArcColor = Color.lerp(arcColor, errorColor, wrongTint)!;

    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = glowColor.withValues(alpha: 0.85)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = effectiveArcColor,
    );
  }

  /// Approximates NuNumberRing.dc.html's CSS `repeating-conic-gradient` tick
  /// ring (`6deg` tick / `14deg` gap, masked to a thin annulus inset from
  /// the main ring) as a rotating dashed stroke — not a pixel-exact port of
  /// the CSS mask geometry, just the same "slow rotating tick ring" motif.
  void _paintOrbitTicks(Canvas canvas, Size size, Offset center) {
    final innerR = size.width * 1.2 * 0.30;
    final outerR = size.width * 1.2 * 0.40;
    final midR = (innerR + outerR) / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = outerR - innerR
      ..color = glowColor.withValues(alpha: 0.09);
    const tickDeg = 6.0, gapDeg = 14.0, periodDeg = tickDeg + gapDeg;
    final tickCount = (360 / periodDeg).floor();
    final rotation = orbitT * 2 * math.pi;
    for (var i = 0; i < tickCount; i++) {
      final startAngle = rotation + (i * periodDeg) * math.pi / 180;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: midR),
        startAngle,
        tickDeg * math.pi / 180,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.orbitT != orbitT ||
      oldDelegate.wrongTint != wrongTint ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.discColor != discColor ||
      oldDelegate.arcColor != arcColor ||
      oldDelegate.glowColor != glowColor ||
      oldDelegate.errorColor != errorColor;
}
