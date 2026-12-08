import 'package:flutter/material.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';

import '../theme/nu_glass_styles.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';
import '../theme/themes/holo_hud.dart';

/// C09 — a section container: optional header row (icon + label) + child
/// (component-spec §2/§3 C09, e.g. Settings sections, About, the Game Over
/// score card).
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C09 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuPanel extends StatelessWidget {
  final IconData? icon;
  final String? label;
  final Widget child;

  const NuPanel({super.key, this.icon, this.label, required this.child});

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
            'NuPanel for ${theme.id} is not implemented yet.');
    }
  }

  /// C09 — "Dark pixel panel #132619, 2px lime outline"
  /// (`design/nucatch-component-spec.md` Theme E C09). Flat, no glass/blur
  /// — Theme Lock E forbids gradients/glows, so this skips the
  /// [LiquidGlassLens] wrapper the other two themes use.
  Widget _buildRetroPixel(NuTheme theme) {
    return PixelChrome(
      fill: theme.container,
      outline: theme.primary,
      outlineWidth: theme.outlineWidth,
      notch: 0,
      shadowDepth: 0,
      bevel: false,
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (label != null) ...[
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: theme.primary),
                    const SizedBox(width: 8),
                  ],
                  Text(label!, style: theme.label),
                ],
              ),
              const SizedBox(height: 12),
            ],
            child,
          ],
        ),
      ),
    );
  }

  /// C09 — "Flat block with 1px rule top and bottom, no fill change"
  /// (component-spec §3 Theme F).
  Widget _buildBoldSwiss(NuTheme theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.symmetric(
          horizontal:
              BorderSide(color: theme.onSurface.withValues(alpha: 0.15)),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (label != null) ...[
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: theme.primary),
                    const SizedBox(width: 8),
                  ],
                  Text(label!, style: theme.label),
                ],
              ),
              const SizedBox(height: 12),
            ],
            child,
          ],
        ),
      ),
    );
  }

  /// C09 — "Cream clay slab radius 28, soft shadow, no border"
  /// (`design/nucatch-component-spec.md` Theme C — Clay Toy); registry CSS
  /// `.panel-demo` — a flat matte fill, deliberately NOT the
  /// [LiquidGlassLens]/frosted-glass recipe Teal Glow and Cosmic both use
  /// (Clay Toy has no glass surface anywhere, per the theme lock), so this
  /// skips it entirely in favor of a plain `Container`.
  Widget _buildClayToy(NuTheme theme) {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (label != null) ...[
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: theme.error),
                    const SizedBox(width: 8),
                  ],
                  Text(label!, style: theme.label.copyWith(color: theme.error)),
                ],
              ),
              const SizedBox(height: 12),
            ],
            child,
          ],
        ),
      ),
    );
  }

  /// C09 — "Hand-drawn box, paper fill, header with highlighter underline"
  /// (component-spec §3 Theme G). No [LiquidGlassLens] (no blur/glass in
  /// this theme) — a flat ink-outlined paper card; the header label sits
  /// over a yellow highlighter-marker bar instead of an icon tint.
  Widget _buildDoodleNotebook(NuTheme theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.surface,
        border: Border.all(color: theme.outline, width: theme.outlineWidth),
        borderRadius: BorderRadius.circular(theme.radiusCard),
        boxShadow: [
          BoxShadow(
            offset: Offset(theme.edgeShadowDepth, theme.edgeShadowDepth),
            color: theme.outline,
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (label != null) ...[
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: theme.primary),
                    const SizedBox(width: 8),
                  ],
                  Stack(
                    children: [
                      Positioned(
                        left: -2,
                        right: -2,
                        bottom: 1,
                        child: Container(
                            height: 6,
                            color: theme.gold.withValues(alpha: 0.8)),
                      ),
                      Text(label!, style: theme.label),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            child,
          ],
        ),
      ),
    );
  }

  /// C09 — "Dark 70% fill, 1px violet #B9A6E0 40% border, radius 14"
  /// (component-spec §3 Theme B C09) — flat panel, no frosted-glass lens
  /// (Neon Arcade's surfaces are transparent dark fills, not glass).
  Widget _buildNeonArcade(NuTheme theme) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.surfaceDim.withValues(alpha: 0.7),
        border: Border.all(color: theme.muted.withValues(alpha: 0.4), width: 1),
        borderRadius: BorderRadius.circular(theme.radiusCard),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (label != null) ...[
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 16, color: theme.muted),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label!.toUpperCase(),
                    style: theme.label.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: theme.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
            child,
          ],
        ),
      ),
    );
  }

  /// C09 — "Frosted glass panel radius 24, 1px white 12% border"
  /// (`design/nucatch-component-spec.md` Theme D — Cosmic) — same
  /// [LiquidGlassLens]/[NuGlassStyles.panel] mechanism Teal Glow already
  /// uses in this file (already theme-parameterized via `theme.radiusCard`),
  /// just the plain white border the spec calls for instead of Teal Glow's
  /// mint-tinted one.
  Widget _buildCosmic(NuTheme theme) {
    return LiquidGlassLens(
      opacity: 1,
      style: NuGlassStyles.panel(theme: theme),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.12),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(theme.radiusCard),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (label != null) ...[
                Row(
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 18, color: theme.primary),
                      const SizedBox(width: 8),
                    ],
                    Text(label!, style: theme.label),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              child,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTealGlow(NuTheme theme) {
    return LiquidGlassLens(
      // style: const LiquidGlassStyle(liteGlass: true),
      // shape: const LiquidGlassShape(cornerRadius: 22),
      // specular: const LiquidGlassLight.specular(thickness: 8),
      // glow: const LiquidGlassLight.glow(intensity: 0.8),
      // blur: 3,
      // color: const Color(0x33FFFFFF),
      opacity: 1,
      style: NuGlassStyles.panel(theme: theme),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          border: Border.all(
            color: theme.primary.withValues(alpha: 0.18),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(theme.radiusCard),
        ),
        // Shrink-wraps to content when the ambient height is unbounded (every
        // existing caller) and falls back to scrolling instead of overflowing
        // when a caller gives it a bounded height too tight for its content
        // (e.g. `TourCard` in the little height phone landscape leaves).
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (label != null) ...[
                Row(
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 18, color: theme.primary),
                      const SizedBox(width: 8),
                    ],
                    Text(label!, style: theme.label),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              child,
            ],
          ),
        ),
      ),
    );
  }

  /// C09 — "Chamfered panel, 1px cyan 30% border, header strip with
  /// micro-labels" (`design/nucatch-component-spec.md` Theme H). Registry
  /// `.panel-demo{background:rgba(255,255,255,.02); border:1px
  /// cyan-faint}.chamf` — a flat transparent panel, no frosted blur (unlike
  /// Teal Glow/Cosmic's [LiquidGlassLens]).
  Widget _buildHoloHud(NuTheme theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: ShapeDecoration(
        color: Colors.white.withValues(alpha: 0.02),
        shape: holoChamfer(theme.radiusCard,
            color: theme.outlineVariant, width: theme.outlineWidth),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (label != null) ...[
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 16, color: theme.muted),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label!.toUpperCase(),
                    style: theme.caption.copyWith(
                        fontSize: 11, letterSpacing: 1.5, color: theme.muted),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
            child,
          ],
        ),
      ),
    );
  }
}
