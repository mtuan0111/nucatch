import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// `.nu-glass` — the translucent surface every glass card sits on (Game
/// Over's score/player panels, toasts, rank rows): [NuTheme.gradGlass] fill,
/// a soft white outline, the theme's large corner radius, and a simple drop
/// shadow (`design/canvas/nu.css` `.nu-glass`).
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their own row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuGlassPanel extends StatelessWidget {
  final EdgeInsetsGeometry padding;
  final Widget child;

  const NuGlassPanel({
    super.key,
    this.padding = const EdgeInsets.all(16),
    required this.child,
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
            'NuGlassPanel for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(NuTheme theme) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: theme.gradGlass,
        border: Border.all(color: theme.outline),
        borderRadius: BorderRadius.circular(theme.radiusCard),
        boxShadow: [
          BoxShadow(
            color: theme.shadowElevation,
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }

  /// Same C09-family "dark 70% fill, 1px muted 40% border" recipe
  /// [NuPanel]'s own Neon Arcade build uses — no glass/blur for this theme.
  Widget _buildNeonArcade(NuTheme theme) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: theme.surfaceDim.withValues(alpha: 0.7),
        border: Border.all(color: theme.muted.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(theme.radiusCard),
      ),
      child: child,
    );
  }

  /// C09 — "Frosted glass panel radius 24, 1px white 12% border" (plain
  /// white border, no aurora sweep — unlike C08's card, which does call for
  /// one; `design/nucatch-component-spec.md` Theme D — Cosmic).
  Widget _buildCosmic(NuTheme theme) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(theme.radiusCard),
        boxShadow: [
          BoxShadow(
            color: theme.shadowElevation,
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(theme.radiusCard),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              gradient: theme.gradGlass,
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              borderRadius: BorderRadius.circular(theme.radiusCard),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
