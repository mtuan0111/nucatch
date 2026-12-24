import 'package:flutter/material.dart';

import '../theme/nu_motion.dart';
import '../theme/nu_reduce_motion.dart';
import '../theme/nu_theme.dart';

/// A small line chart of a score series with a moving-average line over it
/// ("Your Progress", idea 2026-12-24-08). Presentational: colours come from
/// [NuTheme], and it draws in place with one left-to-right reveal on
/// [NuMotion.reward] (static under reduced motion). No text is painted, so
/// no font has to be passed in.
class NuTrendLine extends StatefulWidget {
  /// Raw scores, oldest first.
  final List<int> scores;

  /// Moving average aligned with [scores]; null entries are skipped.
  final List<double?> average;
  final double height;

  const NuTrendLine({
    super.key,
    required this.scores,
    required this.average,
    this.height = 96,
  });

  @override
  State<NuTrendLine> createState() => _NuTrendLineState();
}

class _NuTrendLineState extends State<NuTrendLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _reveal;

  @override
  void initState() {
    super.initState();
    _reveal = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = Theme.of(context).extension<NuMotion>()!;
    _reveal.duration = motion.reward;
    if (nuReduceMotion(context)) {
      _reveal.value = 1;
    } else if (_reveal.value == 0) {
      _reveal.forward();
    }
  }

  @override
  void didUpdateWidget(NuTrendLine old) {
    super.didUpdateWidget(old);
    // A different series replays the reveal once (unless motion is reduced).
    if (old.scores != widget.scores && !nuReduceMotion(context)) {
      _reveal.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    final motion = Theme.of(context).extension<NuMotion>()!;
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _reveal,
        builder: (context, _) => CustomPaint(
          painter: _TrendPainter(
            scores: widget.scores,
            average: widget.average,
            progress: motion.settleCurve.transform(_reveal.value),
            rawColor: theme.muted,
            averageColor: theme.primary,
            gridColor: theme.track,
          ),
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  final List<int> scores;
  final List<double?> average;
  final double progress;
  final Color rawColor;
  final Color averageColor;
  final Color gridColor;

  _TrendPainter({
    required this.scores,
    required this.average,
    required this.progress,
    required this.rawColor,
    required this.averageColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (scores.isEmpty) return;
    const pad = 6.0;
    final w = size.width - pad * 2;
    final h = size.height - pad * 2;
    var maxV = 0.0;
    for (final s in scores) {
      if (s > maxV) maxV = s.toDouble();
    }
    if (maxV <= 0) maxV = 1;
    double x(int i) =>
        scores.length == 1 ? pad + w / 2 : pad + w * i / (scores.length - 1);
    double y(double v) => pad + h * (1 - v / maxV);

    // Baseline.
    canvas.drawLine(
      Offset(pad, pad + h),
      Offset(pad + w, pad + h),
      Paint()
        ..color = gridColor
        ..strokeWidth = 1,
    );

    canvas.save();
    // Left-to-right reveal.
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width * progress, size.height));

    final raw = Path();
    for (var i = 0; i < scores.length; i++) {
      final p = Offset(x(i), y(scores[i].toDouble()));
      i == 0 ? raw.moveTo(p.dx, p.dy) : raw.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      raw,
      Paint()
        ..color = rawColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round,
    );
    final dot = Paint()..color = rawColor;
    for (var i = 0; i < scores.length; i++) {
      canvas.drawCircle(Offset(x(i), y(scores[i].toDouble())), 2.5, dot);
    }

    final avg = Path();
    var started = false;
    for (var i = 0; i < average.length; i++) {
      final v = average[i];
      if (v == null) continue;
      final p = Offset(x(i), y(v));
      if (!started) {
        avg.moveTo(p.dx, p.dy);
        started = true;
      } else {
        avg.lineTo(p.dx, p.dy);
      }
    }
    if (started) {
      canvas.drawPath(
        avg,
        Paint()
          ..color = averageColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.scores != scores ||
      old.average != average ||
      old.progress != progress ||
      old.rawColor != rawColor ||
      old.averageColor != averageColor ||
      old.gridColor != gridColor;
}
