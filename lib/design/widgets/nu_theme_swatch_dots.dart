import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/nu_theme_registry.dart';

/// A tiny strip of color dots summarising a theme's palette — the Settings
/// theme row's swatch (`.agents/specs/theme-gallery-ui-spec.md` §2.3).
///
/// The dot colors come from [themeId]'s own [NuTheme] (a catalog read via
/// [NuThemeRegistry], not app state) in a fixed order: `primary`,
/// `secondary`, `tertiary`, `surfaceBright`. Each dot's 1px ring uses the
/// **host** theme's (`Theme.of(context)`) `outlineVariant`, so a dark dot
/// stays visible on a dark panel. Theme-agnostic: no per-[NuThemeId] branch.
class NuThemeSwatchDots extends StatelessWidget {
  final NuThemeId themeId;
  final double dotSize;
  final int maxDots;

  const NuThemeSwatchDots({
    super.key,
    required this.themeId,
    this.dotSize = 14,
    this.maxDots = 4,
  });

  @override
  Widget build(BuildContext context) {
    final host = Theme.of(context).extension<NuTheme>()!;
    final swatch = NuThemeRegistry.of(themeId).theme;
    final colors = [
      swatch.primary,
      swatch.secondary,
      swatch.tertiary,
      swatch.surfaceBright,
    ].take(maxDots.clamp(0, 4)).toList();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < colors.length; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Container(
            width: dotSize,
            height: dotSize,
            decoration: BoxDecoration(
              color: colors[i],
              shape: BoxShape.circle,
              border: Border.all(color: host.outlineVariant, width: 1),
            ),
          ),
        ],
      ],
    );
  }
}
