import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// `design/canvas/NuRankBadge.dc.html` `rank` prop — `medal` is the
/// generic "you finished" badge Game Over uses (not a leaderboard
/// position); [NuRankRow] handles its own rank-4+ fallback separately
/// (that badge isn't part of this component's spec).
enum NuRankBadgeKind { one, two, three, medal }

class _RankPalette {
  final Color shieldTop, shieldBottom, wingTop, wingBottom, stroke;
  const _RankPalette({
    required this.shieldTop,
    required this.shieldBottom,
    required this.wingTop,
    required this.wingBottom,
    required this.stroke,
  });
}

// Exact gradient stops transcribed from `NuRankBadge.dc.html`'s inline SVG
// `<linearGradient>`s — a bespoke per-rank palette, not derived from
// `NuTheme` roles.
const _rank1Palette = _RankPalette(
  shieldTop: Color(0xFFFF8DB5),
  shieldBottom: Color(0xFFD42F6C),
  wingTop: Color(0xFFFFB0CC),
  wingBottom: Color(0xFFE84784),
  stroke: Color(0xFFFFD3E2),
);
const _rank2Palette = _RankPalette(
  shieldTop: Color(0xFF8FB4FF),
  shieldBottom: Color(0xFF3B5FC0),
  wingTop: Color(0xFFA9C6FF),
  wingBottom: Color(0xFF4A77CC),
  stroke: Color(0xFFDCE7FF),
);
const _rank3Palette = _RankPalette(
  shieldTop: Color(0xFF9FDA8A),
  shieldBottom: Color(0xFF4E8E43),
  wingTop: Color(0xFF8CCB7A),
  wingBottom: Color(0xFF3F7A38),
  stroke: Color(0xFFE2F7DA),
);
const _medalPalette = _RankPalette(
  shieldTop: Color(0xFFFFE27A),
  shieldBottom: Color(0xFFD98A12),
  wingTop: Color(0xFFFFD98A),
  wingBottom: Color(0xFFC47A10),
  stroke: Color(0xFFFFF3C4),
);
const _crownStroke = Color(0xFFC88A12);
const _medalGlyphColor = Color(0xFF7A4A00);

/// C20 — the podium rank badge: winged shield for ranks 1-3 (crown on #1,
/// white numeral) and a winged medal (bell + ribbon glyph, no numeral) for
/// a plain "you finished" result (`design/canvas/NuRankBadge.dc.html`).
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C20 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuRankBadge extends StatelessWidget {
  final NuRankBadgeKind kind;

  /// `design/canvas/NuRankBadge.dc.html` `width` prop — height follows the
  /// SVG's own aspect ratio (rank 1's viewBox is taller, for its crown).
  final double width;

  const NuRankBadge({super.key, required this.kind, this.width = 80});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.cosmic:
        return _buildCosmic(theme);
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(theme);
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuRankBadge for ${theme.id} is not implemented yet.');
    }
  }

  /// C20 — "Doodled medals 1-3 (gold/silver/bronze crayon fill) with star
  /// scribbles" (component-spec §3 Theme G). Registry `.rank-badge`: a
  /// dome-topped, flat-bottomed "bullet" badge (`border-radius:50% 50%
  /// 14% 14% / 60% 60% 10% 10%`) in the rank's crayon fill, "1st"/"2nd"/
  /// "3rd" text, and a small star glyph on #1 only — not the winged-
  /// shield/crown silhouette the glossy themes use, and not a circular
  /// medal+ribbon (an earlier, un-sourced guess at "star scribbles" this
  /// corrects to match the registry's actual markup).
  Widget _buildDoodleNotebook(NuTheme theme) {
    final (label, text, fill) = switch (kind) {
      NuRankBadgeKind.one => ('Rank 1', '1st', const Color(0xFFFFD43B)),
      NuRankBadgeKind.two => ('Rank 2', '2nd', _r2Fill),
      NuRankBadgeKind.three => ('Rank 3', '3rd', _r3Fill),
      NuRankBadgeKind.medal => ('Medal', '', const Color(0xFFEAF1FF)),
    };
    final height = width * 56 / 48;
    return Semantics(
      image: true,
      label: label,
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: fill,
                border:
                    Border.all(color: theme.outline, width: theme.outlineWidth),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.elliptical(width * 0.5, height * 0.6),
                  topRight: Radius.elliptical(width * 0.5, height * 0.6),
                  bottomLeft: Radius.elliptical(width * 0.14, height * 0.1),
                  bottomRight: Radius.elliptical(width * 0.14, height * 0.1),
                ),
              ),
              child: Text(
                text,
                style: theme.display.copyWith(
                  fontSize: width * 0.3,
                  color: theme.onSurface,
                ),
              ),
            ),
            if (kind == NuRankBadgeKind.one)
              Positioned(
                top: -width * 0.08,
                right: -width * 0.06,
                child: Icon(Icons.star, color: theme.gold, size: width * 0.28),
              ),
          ],
        ),
      ),
    );
  }

  /// Component board C20 ("Rankings") samples a glowing circular medal with
  /// a double-ribbon tail hanging below — not Teal Glow's winged shield, but
  /// the same bespoke pink/blue/green per-rank palette (`_rank1Palette` etc.
  /// — the board's medal colors match Teal Glow's exactly; only the glow
  /// treatment is Cosmic-specific). Replaces this widget's earlier "small
  /// planet" interpretation of signature motif 6, which the board doesn't
  /// actually show for this component.
  Widget _buildCosmic(NuTheme theme) {
    const viewBoxHeight = 100.0;
    final label = switch (kind) {
      NuRankBadgeKind.one => 'Rank 1',
      NuRankBadgeKind.two => 'Rank 2',
      NuRankBadgeKind.three => 'Rank 3',
      NuRankBadgeKind.medal => 'Medal',
    };
    return Semantics(
      image: true,
      label: label,
      child: RepaintBoundary(
        child: SizedBox(
          width: width,
          height: width * (viewBoxHeight / 100),
          child: CustomPaint(
            painter: _CosmicMedalBadgePainter(
              kind: kind,
              onSurface: theme.onSurface,
              fontFamily: theme.h1.fontFamily,
              glow: theme.glowPrimary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTealGlow(NuTheme theme) {
    final viewBoxHeight = kind == NuRankBadgeKind.one ? 92.0 : 84.0;
    final label = switch (kind) {
      NuRankBadgeKind.one => 'Rank 1',
      NuRankBadgeKind.two => 'Rank 2',
      NuRankBadgeKind.three => 'Rank 3',
      NuRankBadgeKind.medal => 'Medal',
    };
    return Semantics(
      image: true,
      label: label,
      child: RepaintBoundary(
        child: SizedBox(
          width: width,
          height: width * (viewBoxHeight / 100),
          child: CustomPaint(
              painter: _RankBadgePainter(
            kind: kind,
            onSurface: theme.onSurface,
            fontFamily: theme.h1.fontFamily,
            gold: theme.gold,
            glowTertiary: theme.glowTertiary,
          )),
        ),
      ),
    );
  }
}

class _RankBadgePainter extends CustomPainter {
  final NuRankBadgeKind kind;
  final Color onSurface;
  final String? fontFamily;
  final Color gold;
  final Color glowTertiary;
  _RankBadgePainter({
    required this.kind,
    required this.onSurface,
    this.fontFamily,
    required this.gold,
    required this.glowTertiary,
  });

  _RankPalette get _palette => switch (kind) {
        NuRankBadgeKind.one => _rank1Palette,
        NuRankBadgeKind.two => _rank2Palette,
        NuRankBadgeKind.three => _rank3Palette,
        NuRankBadgeKind.medal => _medalPalette,
      };

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s, s);

    // Rank 2/3/medal's wings/shield share one shape, positioned with their
    // first point at y=34; rank 1's identical shape sits 8 units lower
    // (y=42) to leave room for the crown above it.
    final dy = kind == NuRankBadgeKind.one ? 8.0 : 0.0;
    final palette = _palette;

    if (kind == NuRankBadgeKind.one) {
      final glowPaint = Paint()
        ..color = glowTertiary
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawPath(_leftWing(dy), glowPaint);
      canvas.drawPath(_rightWing(dy), glowPaint);
      canvas.drawPath(_shieldRank1(), glowPaint);
    }

    _paintWing(canvas, _leftWing(dy), palette);
    _paintWing(canvas, _rightWing(dy), palette);

    final shieldPath =
        kind == NuRankBadgeKind.one ? _shieldRank1() : _shieldSmall();
    final shieldPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [palette.shieldTop, palette.shieldBottom],
      ).createShader(shieldPath.getBounds());
    canvas.drawShadow(shieldPath, Colors.black, 3, false);
    canvas.drawPath(shieldPath, shieldPaint);
    canvas.drawPath(
      shieldPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = palette.stroke,
    );

    if (kind == NuRankBadgeKind.one) {
      canvas.drawPath(_crown(), Paint()..color = gold);
      canvas.drawPath(
        _crown(),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..strokeJoin = StrokeJoin.round
          ..color = _crownStroke,
      );
    }

    if (kind == NuRankBadgeKind.medal) {
      final glyphPaint = Paint()..color = _medalGlyphColor;
      canvas.drawPath(_medalCup(), glyphPaint);
      canvas.drawPath(_medalRibbon(), glyphPaint);
    } else {
      final text = switch (kind) {
        NuRankBadgeKind.one => '1',
        NuRankBadgeKind.two => '2',
        NuRankBadgeKind.three => '3',
        NuRankBadgeKind.medal => '',
      };
      final fontSize = kind == NuRankBadgeKind.one ? 24.0 : 22.0;
      final baselineY = kind == NuRankBadgeKind.one ? 60.0 : 52.0;
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w800,
            fontSize: fontSize,
            color: onSurface,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(50 - tp.width / 2, baselineY - tp.height * 0.72));
    }

    canvas.restore();
  }

  void _paintWing(Canvas canvas, Path wing, _RankPalette palette) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [palette.wingTop, palette.wingBottom],
      ).createShader(wing.getBounds());
    canvas.drawPath(wing, paint);
  }

  // `NuRankBadge.dc.html` rank 2/3/medal left/right wing `d` paths — rank
  // 1 reuses the exact same shape shifted down by [dy] (8 units) to clear
  // the crown.
  Path _leftWing(double dy) => Path()
    ..moveTo(34, 34 + dy)
    ..cubicTo(22, 26 + dy, 10, 26 + dy, 2, 20 + dy)
    ..cubicTo(4, 32 + dy, 12, 40 + dy, 24, 44 + dy)
    ..cubicTo(16, 45 + dy, 10, 44 + dy, 6, 42 + dy)
    ..cubicTo(11, 51 + dy, 21, 54 + dy, 32, 50 + dy)
    ..close();

  Path _rightWing(double dy) => Path()
    ..moveTo(66, 34 + dy)
    ..cubicTo(78, 26 + dy, 90, 26 + dy, 98, 20 + dy)
    ..cubicTo(96, 32 + dy, 88, 40 + dy, 76, 44 + dy)
    ..cubicTo(84, 45 + dy, 90, 44 + dy, 94, 42 + dy)
    ..cubicTo(89, 51 + dy, 79, 54 + dy, 68, 50 + dy)
    ..close();

  // Rank 2/3/medal shield: `M34 20h32v28c0 10-8 16-16 20-8-4-16-10-16-20z`.
  Path _shieldSmall() => Path()
    ..moveTo(34, 20)
    ..lineTo(66, 20)
    ..lineTo(66, 48)
    ..cubicTo(66, 58, 58, 64, 50, 68)
    ..cubicTo(42, 64, 34, 58, 34, 48)
    ..close();

  // Rank 1's own larger shield: `M33 24h34v30c0 11-9 17-17 22-8-5-17-11-17-22z`.
  Path _shieldRank1() => Path()
    ..moveTo(33, 24)
    ..lineTo(67, 24)
    ..lineTo(67, 54)
    ..cubicTo(67, 65, 58, 71, 50, 76)
    ..cubicTo(42, 71, 33, 65, 33, 54)
    ..close();

  // `M38 8l6 8 6-11 6 11 6-8 1 13H37z`.
  Path _crown() => Path()
    ..moveTo(38, 8)
    ..lineTo(44, 16)
    ..lineTo(50, 5)
    ..lineTo(56, 16)
    ..lineTo(62, 8)
    ..lineTo(63, 21)
    ..lineTo(37, 21)
    ..close();

  // Medal glyph cup: `M43 30h14v4.5a7 7 0 0 1-14 0z`.
  Path _medalCup() => Path()
    ..moveTo(43, 30)
    ..lineTo(57, 30)
    ..lineTo(57, 34.5)
    ..arcToPoint(const Offset(43, 34.5),
        radius: const Radius.circular(7), clockwise: true)
    ..close();

  // Medal glyph ribbon tail: `M48 41h4v5h3v3H45v-3h3z`.
  Path _medalRibbon() => Path()
    ..moveTo(48, 41)
    ..lineTo(52, 41)
    ..lineTo(52, 46)
    ..lineTo(55, 46)
    ..lineTo(55, 49)
    ..lineTo(45, 49)
    ..lineTo(45, 46)
    ..lineTo(48, 46)
    ..close();

  @override
  bool shouldRepaint(covariant _RankBadgePainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.onSurface != onSurface ||
      oldDelegate.fontFamily != fontFamily ||
      oldDelegate.gold != gold ||
      oldDelegate.glowTertiary != glowTertiary;
}

/// A glowing circular medal with a double-ribbon tail hanging below —
/// component board C20 ("Rankings"), not this widget's earlier "small
/// planet" guess at signature motif 6. Reuses the same bespoke
/// pink/blue/green per-rank palette Teal Glow's winged shield already uses
/// (the board's medal colors match it exactly); only the soft ambient glow
/// behind the disc is Cosmic-specific.
class _CosmicMedalBadgePainter extends CustomPainter {
  final NuRankBadgeKind kind;
  final Color onSurface;
  final String? fontFamily;
  final Color glow;

  _CosmicMedalBadgePainter({
    required this.kind,
    required this.onSurface,
    this.fontFamily,
    required this.glow,
  });

  _RankPalette get _palette => switch (kind) {
        NuRankBadgeKind.one => _rank1Palette,
        NuRankBadgeKind.two => _rank2Palette,
        NuRankBadgeKind.three => _rank3Palette,
        NuRankBadgeKind.medal => _medalPalette,
      };

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s, s);
    const centerY = 34.0;
    const centerX = 50.0;
    const discR = 22.0;
    const center = Offset(centerX, centerY);
    final palette = _palette;

    canvas.drawCircle(
      center,
      discR * 1.3,
      Paint()
        ..color = glow.withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    final ribbonTopY = centerY + discR * 0.85;
    final ribbonBottomY = ribbonTopY + discR * 1.55;
    final notchTipY = ribbonBottomY - discR * 0.35;
    final ribbonPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [palette.wingTop, palette.wingBottom],
      ).createShader(Rect.fromLTWH(
          centerX - discR, ribbonTopY, discR * 2, ribbonBottomY - ribbonTopY));
    canvas.drawPath(
        _ribbon(centerX, ribbonTopY, ribbonBottomY, notchTipY, discR,
            left: true),
        ribbonPaint);
    canvas.drawPath(
        _ribbon(centerX, ribbonTopY, ribbonBottomY, notchTipY, discR,
            left: false),
        ribbonPaint);

    canvas.drawShadow(
        Path()..addOval(Rect.fromCircle(center: center, radius: discR)),
        Colors.black,
        3,
        false);
    canvas.drawCircle(
      center,
      discR,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.shieldTop, palette.shieldBottom],
        ).createShader(Rect.fromCircle(center: center, radius: discR)),
    );
    canvas.drawCircle(
      center,
      discR * 0.82,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.withValues(alpha: 0.25),
    );
    canvas.drawCircle(
      center,
      discR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = palette.stroke,
    );

    if (kind == NuRankBadgeKind.medal) {
      final glyphPaint = Paint()..color = Colors.white.withValues(alpha: 0.9);
      canvas.drawPath(_medalCupAt(center, discR), glyphPaint);
      canvas.drawPath(_medalRibbonAt(center, discR), glyphPaint);
    } else {
      final text = switch (kind) {
        NuRankBadgeKind.one => '1',
        NuRankBadgeKind.two => '2',
        NuRankBadgeKind.three => '3',
        NuRankBadgeKind.medal => '',
      };
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
          canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
    }

    canvas.restore();
  }

  /// One ribbon tail, fanned slightly away from center and cut with a V
  /// notch at the bottom tip (`left` mirrors the shape across [cx]).
  Path _ribbon(
      double cx, double topY, double bottomY, double notchY, double discR,
      {required bool left}) {
    final dir = left ? -1.0 : 1.0;
    final innerX = cx;
    final outerTopX = cx + dir * discR * 0.22;
    final innerBottomX = cx + dir * discR * 0.18;
    final notchX = cx + dir * discR * 0.32;
    final outerBottomX = cx + dir * discR * 0.62;
    return Path()
      ..moveTo(innerX, topY)
      ..lineTo(outerTopX, topY)
      ..lineTo(outerBottomX, bottomY)
      ..lineTo(notchX, notchY)
      ..lineTo(innerBottomX, bottomY)
      ..close();
  }

  Path _medalCupAt(Offset c, double r) => Path()
    ..addOval(Rect.fromCenter(
        center: Offset(c.dx, c.dy - r * 0.15),
        width: r * 0.7,
        height: r * 0.5));

  Path _medalRibbonAt(Offset c, double r) => Path()
    ..addRect(Rect.fromCenter(
        center: Offset(c.dx, c.dy + r * 0.35),
        width: r * 0.35,
        height: r * 0.4));

  @override
  bool shouldRepaint(covariant _CosmicMedalBadgePainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.onSurface != onSurface ||
      oldDelegate.fontFamily != fontFamily ||
      oldDelegate.glow != glow;
}

/// Registry `.rank-badge`'s own per-rank crayon fills (`r1` highlighter
/// yellow is inlined at the call site via `theme.gold`'s literal hex;
/// `r2`/`r3` have no theme slot — one-off literals, same convention as the
/// Teal Glow/Cosmic SVG palettes above).
const _r2Fill = Color(0xFFDCE2EC);
const _r3Fill = Color(0xFFF3CBA1);

class _RankBadgePainterSvg extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // TODO: implement paint
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    // TODO: implement shouldRepaint
    throw UnimplementedError();
  }
}

/// C20 — one leaderboard row: rank badge, avatar initial, name, mode/date
/// subtext, score (component-spec §2 C20: "row: rank, name, mode chip,
/// date, score", "row h 58").
///
/// Ranks 1-3 use [NuRankBadge]; rank 4+ falls back to a plain numbered
/// square — that generic badge isn't part of `NuRankBadge.dc.html`'s own
/// spec (ranks 1/2/3/medal only), so it lives here instead.
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C20 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuRankRow extends StatelessWidget {
  final int rank;
  final String name;
  final String mode;
  final String score;
  final bool isYou;

  const NuRankRow({
    super.key,
    required this.rank,
    required this.name,
    required this.mode,
    required this.score,
    this.isYou = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.cosmic:
        return _buildCosmic(theme);
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(theme);
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuRankRow for ${theme.id} is not implemented yet.');
    }
  }

  /// C20 row — flat paper row with a dashed-ink bottom rule and a pale
  /// yellow wash when [isYou] (component-spec §3 Theme G), instead of
  /// [_buildTealGlow]/[_buildCosmic]'s glass/tint fills.
  Widget _buildDoodleNotebook(NuTheme theme) {
    final kind = switch (rank) {
      1 => NuRankBadgeKind.one,
      2 => NuRankBadgeKind.two,
      3 => NuRankBadgeKind.three,
      _ => null,
    };
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isYou ? theme.gold.withValues(alpha: 0.3) : null,
        border: Border(bottom: BorderSide(color: theme.outline, width: 2)),
      ),
      child: Row(
        children: [
          if (kind != null)
            NuRankBadge(kind: kind, width: 32)
          else
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: theme.surface,
                border: Border.all(color: theme.outline, width: 1.6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('$rank',
                  style: theme.display
                      .copyWith(fontSize: 16, color: theme.onSurface)),
            ),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 16,
            backgroundColor: theme.primaryContainer,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: theme.label.copyWith(fontSize: 13, color: theme.onSurface),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: theme.body.copyWith(fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(mode,
                    style: theme.caption, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            score,
            style: theme.display.copyWith(
              fontSize: 20,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(NuTheme theme) {
    final kind = switch (rank) {
      1 => NuRankBadgeKind.one,
      2 => NuRankBadgeKind.two,
      3 => NuRankBadgeKind.three,
      _ => null,
    };
    if (kind != null) return NuRankBadge(kind: kind, width: 40);
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text('$rank',
          style: TextStyle(
              fontFamily: theme.h1.fontFamily,
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: theme.onSurface)),
    );
  }

  /// Frosted-glass row (same dark-glass + accent-edge family as the Fix
  /// 1-3 glass conversions earlier this session) instead of Teal Glow's
  /// flat tinted fill — kept simple since the row's content (badge/avatar/
  /// text) is otherwise theme-agnostic layout.
  Widget _buildCosmic(NuTheme theme) {
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            theme.surfaceBright.withValues(alpha: isYou ? 0.6 : 0.45),
            theme.surfaceDim.withValues(alpha: isYou ? 0.65 : 0.5),
          ],
        ),
        border: Border.all(
          color: isYou
              ? theme.primary.withValues(alpha: 0.7)
              : theme.outlineVariant,
          width: isYou ? 1.5 : 1,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          _buildBadge(theme),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 16,
            backgroundColor: theme.primary.withValues(alpha: 0.25),
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: theme.label.copyWith(fontSize: 13),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: theme.body.copyWith(fontWeight: FontWeight.w800),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(mode,
                    style: theme.caption, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            score,
            style: theme.h2.copyWith(
              color: theme.primaryBright,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTealGlow(NuTheme theme) {
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isYou
            ? theme.primary.withValues(alpha: 0.12)
            : Colors.white.withValues(alpha: 0.05),
        border: isYou
            ? Border.all(
                color: theme.primary.withValues(alpha: 0.5), width: 1.5)
            : null,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          _buildBadge(theme),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 16,
            backgroundColor: theme.primary.withValues(alpha: 0.25),
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: theme.label.copyWith(fontSize: 13),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: theme.body.copyWith(fontWeight: FontWeight.w800),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(mode,
                    style: theme.caption, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            score,
            style: theme.h2.copyWith(
              color: theme.energy,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
