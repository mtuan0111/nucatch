import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// `design/canvas/NuStars.dc.html` `shape` prop.
enum NuStarsShape { star, heart }

/// A row of filled/empty star or heart icons (`design/canvas/NuStars.dc.html`,
/// e.g. [NuHud]'s level-progress row, a life counter).
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuStars extends StatelessWidget {
  final int count;
  final int total;
  final NuStarsShape shape;
  final double size;

  /// Overrides the filled icon's color (default: `theme.gold`).
  final Color? color;

  const NuStars({
    super.key,
    required this.count,
    this.total = 3,
    this.shape = NuStarsShape.star,
    this.size = 28,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.cosmic:
        return _buildCosmic(theme);
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(theme);
      case NuThemeId.lunarNewYear: // bridges to Teal Glow's token-driven build
      case NuThemeId.tealGlow:
      case NuThemeId.christmasNewYear:
        return _buildTealGlow(theme);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(theme);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(theme);
      case NuThemeId.clayToy:
        return _buildClayToy(theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(theme);
      default:
        throw UnimplementedError(
            'NuStars for ${theme.id} is not implemented yet.');
    }
  }

  /// C19 — "stars = pixel stars; hearts = pixel hearts (8×8 scaled x4)"
  /// (`design/nucatch-component-spec.md` Theme E C19) — a flat 8×8 bitmap
  /// glyph ([_PixelGlyphPainter]) instead of Material's smooth
  /// `Icons.star`/`Icons.favorite`, matching Theme Lock E's "no smooth
  /// gradients or glows".
  Widget _buildRetroPixel(NuTheme theme) {
    final filledColor = color ?? theme.gold;
    final gap = (size / 7).roundToDouble();
    final label =
        '$count of $total ${shape == NuStarsShape.heart ? "lives" : "stars"}';

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0) SizedBox(width: gap),
              SizedBox(
                width: size,
                height: size,
                child: CustomPaint(
                  painter: _PixelGlyphPainter(
                    heart: shape == NuStarsShape.heart,
                    color: i < count ? filledColor : theme.empty,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// C19 — "stars = filled squares ■■□; hearts = solid circles"
  /// (`design/nucatch-component-spec.md` Theme F — Bold Swiss; this exact
  /// geometric-shape note was already resolved once against an earlier
  /// AI-generated board image that showed literal star/heart icons — the
  /// written spec wins, and the current `swiss_registry.html` C19 cell
  /// confirms it: "squares = stars, circles = hearts"). Flat fills, no
  /// gradient/glow — unfilled slots are a hollow outline at [NuTheme.empty].
  Widget _buildBoldSwiss(NuTheme theme) {
    final filledColor = color ?? theme.gold;
    final gap = (size / 7).roundToDouble();
    final label =
        '$count of $total ${shape == NuStarsShape.heart ? "lives" : "stars"}';

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0) SizedBox(width: gap),
              Container(
                width: size * 0.62,
                height: size * 0.62,
                decoration: BoxDecoration(
                  shape: shape == NuStarsShape.heart
                      ? BoxShape.circle
                      : BoxShape.rectangle,
                  color: i < count ? filledColor : Colors.transparent,
                  border: i < count
                      ? null
                      : Border.all(color: theme.empty, width: 1.5),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// C19 — "stars = clay stars; hearts = coral clay hearts"
  /// (`design/nucatch-component-spec.md` Theme C — Clay Toy); registry CSS
  /// `.stars .ico`/`.hearts .ico` — filled stars use `theme.gold` (bound to
  /// `--butter-rim`), filled hearts use `theme.secondary` (`--coral`), both
  /// flat (no glow), empty slots use `theme.empty` (already the registry's
  /// exact `rgba(59,47,42,.15)`).
  Widget _buildClayToy(NuTheme theme) {
    final filledColor =
        color ?? (shape == NuStarsShape.heart ? theme.secondary : theme.gold);
    final icon = shape == NuStarsShape.heart ? Icons.favorite : Icons.star;
    final gap = (size / 7).roundToDouble();
    final label =
        '$count of $total ${shape == NuStarsShape.heart ? "lives" : "stars"}';

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0) SizedBox(width: gap),
              Icon(
                icon,
                size: size,
                color: i < count ? filledColor : theme.empty,
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// C19 — "stars = doodled stars filled yellow; hearts = doodled red
  /// hearts (crossed out when lost)" (component-spec §3 Theme G). Outline
  /// icons for the empty state (`Icons.star_border`/`favorite_border`)
  /// instead of a dimmed filled icon; an empty heart additionally gets a
  /// diagonal ink strike (registry `.hearts .ico.empty{text-decoration:
  /// line-through}` — approximated with a drawn line since `Icon` has no
  /// text-decoration of its own).
  Widget _buildDoodleNotebook(NuTheme theme) {
    final filledColor = color ?? theme.gold;
    final gap = (size / 7).roundToDouble();
    final label =
        '$count of $total ${shape == NuStarsShape.heart ? "lives" : "stars"}';

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0) SizedBox(width: gap),
              if (shape == NuStarsShape.heart)
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      i < count ? Icons.favorite : Icons.favorite_border,
                      size: size,
                      color: i < count ? theme.tertiary : theme.muted,
                    ),
                    if (i >= count)
                      CustomPaint(
                        size: Size(size, size),
                        painter: _DoodleStrikePainter(color: theme.muted),
                      ),
                  ],
                )
              else
                Icon(
                  i < count ? Icons.star : Icons.star_border,
                  size: size,
                  color: i < count ? filledColor : theme.muted,
                ),
            ],
          ],
        ),
      ),
    );
  }

  /// C19 — HTML `.stars .ico{color:cyan}` / `.hearts .ico{color:magenta;
  /// fill:currentColor}`, empty = outline-only `rgba(255,255,255,.18)`/
  /// `.3` stroke — an outline icon, not a dimmed filled one.
  Widget _buildNeonArcade(NuTheme theme) {
    final filledColor =
        color ?? (shape == NuStarsShape.heart ? theme.energy : theme.primary);
    final icon = shape == NuStarsShape.heart ? Icons.favorite : Icons.star;
    final emptyIcon =
        shape == NuStarsShape.heart ? Icons.favorite_border : Icons.star_border;
    final gap = (size / 7).roundToDouble();
    final label =
        '$count of $total ${shape == NuStarsShape.heart ? "lives" : "stars"}';

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0) SizedBox(width: gap),
              Icon(
                i < count ? icon : emptyIcon,
                size: size,
                color: i < count
                    ? filledColor
                    : Colors.white.withValues(alpha: 0.18),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// C19 — "stars = 4-point sparkles; hearts = violet glowing orbs"
  /// (`design/nucatch-component-spec.md` Theme D — Cosmic) — a genuinely
  /// different shape per icon kind, not just a palette swap: the star glyph
  /// becomes a sparkle, and the heart becomes a glowing orb rather than
  /// Material's `Icons.favorite`.
  Widget _buildCosmic(NuTheme theme) {
    final filledColor = color ?? theme.gold;
    final gap = (size / 7).roundToDouble();
    final label =
        '$count of $total ${shape == NuStarsShape.heart ? "lives" : "stars"}';

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0) SizedBox(width: gap),
              if (shape == NuStarsShape.heart)
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: i < count
                          ? [
                              theme.tertiary,
                              theme.tertiary.withValues(alpha: 0.4)
                            ]
                          : [theme.empty, theme.empty.withValues(alpha: 0.3)],
                    ),
                    boxShadow: i < count
                        ? [
                            BoxShadow(
                                color: theme.tertiary.withValues(alpha: 0.6),
                                blurRadius: size * 0.3),
                          ]
                        : null,
                  ),
                )
              else
                Icon(
                  Icons.auto_awesome,
                  size: size,
                  color: i < count ? filledColor : theme.empty,
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTealGlow(NuTheme theme) {
    final filledColor = color ?? theme.gold;
    final icon = shape == NuStarsShape.heart ? Icons.favorite : Icons.star;
    // nu.css `renderVals()`: `gap: Math.round(size / 7)`.
    final gap = (size / 7).roundToDouble();
    final label =
        '$count of $total ${shape == NuStarsShape.heart ? "lives" : "stars"}';

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0) SizedBox(width: gap),
              Icon(
                icon,
                size: size,
                color: i < count ? filledColor : theme.empty,
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// C19 — "stars = HUD pips; hearts = shield pips (cyan, red when lost)"
  /// (`design/nucatch-component-spec.md` Theme H). Registry `.pips .ico`
  /// (star, filled) is cyan; `.pips.shield .ico` (shield, filled) is red;
  /// both empty states are the same muted gray (`rgba(255,255,255,.15)`).
  Widget _buildHoloHud(NuTheme theme) {
    final icon = shape == NuStarsShape.heart ? Icons.shield : Icons.star;
    final filledColor =
        color ?? (shape == NuStarsShape.heart ? theme.error : theme.primary);
    final gap = (size / 7).roundToDouble();
    final label =
        '$count of $total ${shape == NuStarsShape.heart ? "lives" : "stars"}';

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0) SizedBox(width: gap),
              Icon(
                icon,
                size: size,
                color: i < count
                    ? filledColor
                    : Colors.white.withValues(alpha: 0.15),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A flat 8×8 bitmap star/heart for [NuStars]'s Retro Pixel row — `1` cells
/// painted [color], `0` cells left transparent.
class _PixelGlyphPainter extends CustomPainter {
  final bool heart;
  final Color color;

  const _PixelGlyphPainter({required this.heart, required this.color});

  static const _star = [
    [0, 0, 0, 1, 1, 0, 0, 0],
    [0, 0, 0, 1, 1, 0, 0, 0],
    [0, 0, 1, 1, 1, 1, 0, 0],
    [1, 1, 1, 1, 1, 1, 1, 1],
    [0, 1, 1, 1, 1, 1, 1, 0],
    [0, 1, 1, 0, 0, 1, 1, 0],
    [1, 1, 0, 0, 0, 0, 1, 1],
    [0, 0, 0, 0, 0, 0, 0, 0],
  ];

  static const _heart = [
    [0, 1, 1, 0, 0, 1, 1, 0],
    [1, 1, 1, 1, 1, 1, 1, 1],
    [1, 1, 1, 1, 1, 1, 1, 1],
    [1, 1, 1, 1, 1, 1, 1, 1],
    [0, 1, 1, 1, 1, 1, 1, 0],
    [0, 0, 1, 1, 1, 1, 0, 0],
    [0, 0, 0, 1, 1, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final grid = heart ? _heart : _star;
    final cell = size.width / grid.length;
    final paint = Paint()..color = color;
    for (var row = 0; row < grid.length; row++) {
      for (var col = 0; col < grid[row].length; col++) {
        if (grid[row][col] == 0) continue;
        canvas.drawRect(
          Rect.fromLTWH(col * cell, row * cell, cell, cell),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PixelGlyphPainter oldDelegate) =>
      oldDelegate.heart != heart || oldDelegate.color != color;
}

/// A single diagonal ink line across the icon's bounds — stands in for
/// `text-decoration: line-through` on a lost-life heart glyph.
class _DoodleStrikePainter extends CustomPainter {
  final Color color;
  const _DoodleStrikePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawLine(
      Offset(size.width * 0.14, size.height * 0.5),
      Offset(size.width * 0.86, size.height * 0.5),
      Paint()
        ..color = color
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _DoodleStrikePainter oldDelegate) =>
      oldDelegate.color != color;
}
