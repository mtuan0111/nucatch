import 'package:flutter/material.dart';

/// Holly-leaf scalloped top edge for the Christmas & New Year theme's
/// primary/secondary buttons (`.plans/christmas-button-shape/PLAN.md`) — 3
/// convex bumps + 2 flat valleys replace the plain straight top edge of the
/// usual full-stadium pill; bottom/sides stay the ordinary semicircular
/// stadium caps every other theme already uses. Shared by both button
/// widgets so they draw one consistent shape family instead of two
/// hand-rolled copies.
///
/// The bumps rise *above* where a plain pill's top edge would sit, so every
/// caller must size its paint box `pillHeight + HollyScallop.bumpHeight(r)`
/// tall (not just `pillHeight`) — otherwise the bump portion of the fill
/// falls outside the painted widget's own bounds and a `ClipPath` has
/// nothing there to reveal. All coordinates below are relative to that
/// taller box: `y = bumpHeight(r)` is where a plain pill's flat top edge
/// would have been (valleys sit exactly there), `y = 0` is the bump peaks.
class HollyScallop {
  const HollyScallop._();

  /// Bump peak height above the flat edge, as a fraction of the button's
  /// corner radius — keeps the motif proportional at both the primary
  /// (taller) and secondary (shorter) button heights instead of a fixed px
  /// value that would look oversized or disappear depending on which one.
  static const double _bumpHeightRatio = 0.5;

  /// Flat valley width, as a fraction of the corner radius.
  static const double _valleyWidthRatio = 0.9;

  static double bumpHeight(double radius) => radius * _bumpHeightRatio;

  static double _valleyWidthFor(double r, double flatWidth) =>
      (r * _valleyWidthRatio).clamp(0.0, flatWidth / 5);

  /// Outer path: standard rounded-rect/stadium on the bottom+sides, 3
  /// bumps + 2 valleys on the top edge. [size] must be `pillHeight +
  /// bumpHeight(radius)` tall (see class doc).
  static Path path(Size size, double radius) {
    final r = radius;
    final bumpH = bumpHeight(r);
    final top = bumpH; // where a plain pill's flat top edge would sit
    final bottom = size.height;
    final flatStart = r;
    final flatEnd = size.width - r;
    final flatWidth = flatEnd - flatStart;
    final valleyW = _valleyWidthFor(r, flatWidth);
    final bumpW = (flatWidth - 2 * valleyW) / 3;

    final path = Path()..moveTo(flatStart, top);
    var x = flatStart;
    for (var i = 0; i < 3; i++) {
      final midX = x + bumpW / 2;
      final endX = x + bumpW;
      // Peak (t=0.5) lands at `top - bumpH` = 0, the very top of the box.
      path.quadraticBezierTo(midX, top - 2 * bumpH, endX, top);
      x = endX;
      if (i < 2) {
        final valleyEndX = x + valleyW;
        path.lineTo(valleyEndX, top);
        x = valleyEndX;
      }
    }
    path
      ..lineTo(flatEnd, top)
      ..arcToPoint(Offset(size.width, top + r),
          radius: Radius.circular(r), clockwise: true)
      ..lineTo(size.width, bottom - r)
      ..arcToPoint(Offset(size.width - r, bottom),
          radius: Radius.circular(r), clockwise: true)
      ..lineTo(r, bottom)
      ..arcToPoint(Offset(0, bottom - r),
          radius: Radius.circular(r), clockwise: true)
      ..lineTo(0, top + r)
      ..arcToPoint(Offset(flatStart, top),
          radius: Radius.circular(r), clockwise: true)
      ..close();
    return path;
  }

  /// The 2 valley center points (local coordinates, flush with where a
  /// plain pill's top edge would sit) — where each red berry dot nestles.
  static List<Offset> valleyPoints(Size size, double radius) {
    final r = radius;
    final top = bumpHeight(r);
    final flatStart = r;
    final flatWidth = size.width - 2 * r;
    final valleyW = _valleyWidthFor(r, flatWidth);
    final bumpW = (flatWidth - 2 * valleyW) / 3;
    final v1 = flatStart + bumpW + valleyW / 2;
    final v2 = flatStart + 2 * bumpW + valleyW + valleyW / 2;
    return [Offset(v1, top), Offset(v2, top)];
  }

  /// A point along the scalloped top edge at fraction [t] across the flat
  /// span (0 = left corner, 1 = right corner) — lets the primary button's
  /// twinkling string-lights dip into each valley instead of sitting on a
  /// straight line.
  static Offset topEdgePointAt(Size size, double radius, double t) {
    final r = radius;
    final bumpH = bumpHeight(r);
    final top = bumpH;
    final flatStart = r;
    final flatWidth = size.width - 2 * r;
    final valleyW = _valleyWidthFor(r, flatWidth);
    final bumpW = (flatWidth - 2 * valleyW) / 3;
    final x = flatStart + t.clamp(0.0, 1.0) * flatWidth;

    final segLens = [bumpW, valleyW, bumpW, valleyW, bumpW];
    var cursor = flatStart;
    for (var i = 0; i < segLens.length; i++) {
      final segStart = cursor;
      final segEnd = cursor + segLens[i];
      if (x <= segEnd || i == segLens.length - 1) {
        final localT = segLens[i] == 0 ? 0.0 : (x - segStart) / segLens[i];
        final isBump = i.isEven;
        if (!isBump) return Offset(x, top);
        final y = top - 4 * bumpH * (1 - localT) * localT;
        return Offset(x, y);
      }
      cursor = segEnd;
    }
    return Offset(x, top);
  }
}

class HollyScallopClipper extends CustomClipper<Path> {
  final double radius;
  const HollyScallopClipper({required this.radius});

  @override
  Path getClip(Size size) => HollyScallop.path(size, radius);

  @override
  bool shouldReclip(covariant HollyScallopClipper oldClipper) =>
      oldClipper.radius != radius;
}

/// Paints the scalloped silhouette's "glossy 3D edge" — an optional blurred
/// glow behind, then a flat offset-color copy of the same path (the pill's
/// usual bottom-offset `BoxShadow` edge, hand-painted here since a custom
/// path can't ride `BoxDecoration.boxShadow` the way `BorderRadius` can).
/// Meant as a `CustomPaint(painter: ...)` *behind* a `ClipPath`-wrapped fill,
/// same layering [NuPrimaryButton]/[NuSecondaryButton]'s Teal Glow builds
/// already use (outer shadow container, inner clipped fill).
class HollyScallopEdgePainter extends CustomPainter {
  final double radius;
  final double edgeDepth;
  final Color edgeColor;
  final Color? glowColor;
  final double glowAlpha;
  final double glowBlur;
  final bool disabled;

  const HollyScallopEdgePainter({
    required this.radius,
    required this.edgeDepth,
    required this.edgeColor,
    this.glowColor,
    this.glowAlpha = 0,
    this.glowBlur = 0,
    this.disabled = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (disabled) return;
    final path = HollyScallop.path(size, radius);
    if (glowColor != null && glowBlur > 0) {
      canvas.drawPath(
        path,
        Paint()
          ..color = glowColor!.withValues(alpha: glowAlpha)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, glowBlur),
      );
    }
    canvas.save();
    canvas.translate(0, edgeDepth);
    canvas.drawPath(path, Paint()..color = edgeColor);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant HollyScallopEdgePainter oldDelegate) =>
      oldDelegate.radius != radius ||
      oldDelegate.edgeDepth != edgeDepth ||
      oldDelegate.edgeColor != edgeColor ||
      oldDelegate.glowColor != glowColor ||
      oldDelegate.glowAlpha != glowAlpha ||
      oldDelegate.glowBlur != glowBlur ||
      oldDelegate.disabled != disabled;
}

/// Paints the 2 holly berries nestled in the scallop's valleys — shared dot
/// recipe (filled circle + a small gloss highlight) so primary and
/// secondary's berries read as the same species of dot.
class HollyBerryPainter extends CustomPainter {
  final double radius;
  final Color color;

  const HollyBerryPainter({required this.radius, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final berryRadius = (radius * 0.16).clamp(3.0, 7.0);
    for (final p in HollyScallop.valleyPoints(size, radius)) {
      canvas.drawCircle(p, berryRadius, Paint()..color = color);
      canvas.drawCircle(
        p.translate(-berryRadius * 0.3, -berryRadius * 0.3),
        berryRadius * 0.35,
        Paint()..color = Colors.white.withValues(alpha: 0.55),
      );
    }
  }

  @override
  bool shouldRepaint(covariant HollyBerryPainter oldDelegate) =>
      oldDelegate.radius != radius || oldDelegate.color != color;
}
