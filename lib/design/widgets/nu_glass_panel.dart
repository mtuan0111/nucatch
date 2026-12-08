import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';
import '../theme/themes/holo_hud.dart';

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
            'NuGlassPanel for ${theme.id} is not implemented yet.');
    }
  }

  /// Same flat dark-panel-with-lime-outline chrome as [NuPanel]'s C09 row
  /// — Theme E has no "glass" surface, so this doesn't add its own blur.
  Widget _buildRetroPixel(NuTheme theme) {
    return PixelChrome(
      fill: theme.container,
      outline: theme.primary,
      outlineWidth: theme.outlineWidth,
      notch: 0,
      shadowDepth: 0,
      bevel: false,
      padding: padding,
      child: child,
    );
  }

  /// No glass surfaces in Bold Swiss (Theme Lock F: "no gradients, no
  /// glows") — mirrors C09's "flat block with 1px rule top and bottom, no
  /// fill change" (component-spec §3 Theme F) rather than a translucent fill.
  Widget _buildBoldSwiss(NuTheme theme) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        border: Border.symmetric(
          horizontal:
              BorderSide(color: theme.onSurface.withValues(alpha: 0.15)),
        ),
      ),
      child: child,
    );
  }

  /// C09 — "Cream clay slab radius 28, soft shadow, no border"
  /// (`design/nucatch-component-spec.md` Theme C — Clay Toy). Bypasses
  /// [NuTheme.gradGlass] entirely (per `clay_toy.dart`'s own doc comment on
  /// that field) in favor of a flat matte clay fill — Clay Toy's theme
  /// lock has no glass surface anywhere.
  Widget _buildClayToy(NuTheme theme) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: theme.container,
        borderRadius: BorderRadius.circular(theme.radiusCard),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 6),
            blurRadius: 14,
            spreadRadius: -5,
            color: theme.onSurface.withValues(alpha: 0.22),
          ),
        ],
      ),
      child: child,
    );
  }

  /// No blur/glass anywhere in this theme (Theme Lock: "no gradients") —
  /// a flat paper-card panel with a hard ink offset shadow instead of
  /// [NuTheme.gradGlass]'s frosted look.
  Widget _buildDoodleNotebook(NuTheme theme) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: theme.gradGlass,
        border: Border.all(color: theme.outline, width: theme.outlineWidth),
        borderRadius: BorderRadius.circular(theme.radiusCard),
        boxShadow: [
          BoxShadow(
            offset: Offset(theme.edgeShadowDepth, theme.edgeShadowDepth),
            color: theme.outline,
          ),
        ],
      ),
      child: child,
    );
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

  /// No dedicated registry row — reuses the Holo HUD chamfered-panel recipe
  /// ([NuPanel]'s `_buildHoloHud`) for score/player cards, toasts, rank rows
  /// so they don't throw.
  Widget _buildHoloHud(NuTheme theme) {
    return Container(
      padding: padding,
      decoration: ShapeDecoration(
        color: Colors.white.withValues(alpha: 0.02),
        shape: holoChamfer(theme.radiusCard,
            color: theme.outlineVariant, width: theme.outlineWidth),
      ),
      child: child,
    );
  }
}
