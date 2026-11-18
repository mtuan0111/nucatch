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
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuStars for ${theme.id} is not implemented yet.');
    }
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
