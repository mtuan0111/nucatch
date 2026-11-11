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

      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuStars for ${theme.id} is not implemented yet.');
    }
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
