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
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(theme);
      default:
        throw UnimplementedError(
            'NuStars for ${theme.id} is not implemented yet.');
    }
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
}
