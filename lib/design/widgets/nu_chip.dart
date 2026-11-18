import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// `design/canvas/NuChip.dc.html` `tone` prop.
enum NuChipTone { neutral, primary, success, tertiary, info, gold, timer }

/// C10 — a small pill of optional icon + label + bold value, in one of 7
/// tones (component-spec §2/§3 C10, e.g. "Best 980", "Level 3-1", "5s",
/// "Your turn"); `design/HANDOFF_teal_glow.md` step 3 /
/// `design/canvas/NuChip.dc.html` for the exact Teal Glow look.
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C10 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuChip extends StatelessWidget {
  final String? label;
  final String? value;
  final NuChipTone tone;
  final IconData? icon;

  /// `design/canvas/NuChip.dc.html` `iconColor` prop — overrides the tone's
  /// own icon color (e.g. Home's "Best" chip uses a gold star regardless of
  /// its tertiary tone).
  final Color? iconColor;

  const NuChip({
    super.key,
    this.label,
    this.value,
    this.tone = NuChipTone.neutral,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.cosmic:
        return _buildCosmic(context, theme);
      case NuThemeId.tealGlow:
        return _buildTealGlow(context, theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(context, theme);
      default:
        throw UnimplementedError(
            'NuChip for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTimerCircle(NuTheme theme, double size, double fontSize) {
    // `.nu-chip--timer`: a filled circle, no separate label/value split.
    // Shared by both themes — the spec doesn't call for a distinct Cosmic
    // treatment here (C19's HUD countdown is a separate component).
    final text = value ?? label ?? '';
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.2, -0.4),
          colors: [Color(0xFFFFF0B0), Color(0xFFE3A92C)],
        ),
        boxShadow: [
          BoxShadow(color: theme.gold.withValues(alpha: 0.55), blurRadius: 14),
        ],
      ),
      child: icon != null
          ? Icon(icon, size: fontSize, color: const Color(0xFF3A2500))
          : Text(
              text,
              style: theme.label.copyWith(
                fontSize: fontSize,
                color: const Color(0xFF3A2500),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
    );
  }

  /// C10 — "Glass pill + tiny star icon; tone tints: gold, teal, violet"
  /// (`design/nucatch-component-spec.md` Theme D — Cosmic). Reuses the same
  /// per-tone [_styleFor] semantics (text/value/glow colors) Teal Glow uses
  /// — only the pill's own surface becomes real frosted glass, and a small
  /// star glyph is added when the caller didn't already pass an [icon].
  Widget _buildCosmic(BuildContext context, NuTheme theme) {
    final size = NuSizes.resolve(context).chip;
    final fontSize = size * 0.53;
    if (tone == NuChipTone.timer)
      return _buildTimerCircle(theme, size, fontSize);

    final style = _styleFor(theme);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          height: size,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            border: style.borderColor != null
                ? Border.all(
                    color: style.borderColor!, width: style.borderWidth)
                : null,
            borderRadius: BorderRadius.circular(999),
            boxShadow: style.glow != null ? [style.glow!] : null,
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon ?? Icons.auto_awesome,
                      size: fontSize * 0.85,
                      color: iconColor ?? style.textColor),
                  const SizedBox(width: 6),
                  if (label != null)
                    Text(
                      style.uppercase ? label!.toUpperCase() : label!,
                      style: theme.label.copyWith(
                        fontSize: fontSize,
                        fontWeight: FontWeight.normal,
                        color: style.textColor,
                      ),
                    ),
                  if (label != null && value != null) const SizedBox(width: 4),
                  if (value != null)
                    Text(
                      value!,
                      style: theme.label.copyWith(
                        fontSize: fontSize,
                        fontWeight: FontWeight.w800,
                        color: style.valueColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTealGlow(BuildContext context, NuTheme theme) {
    final size = NuSizes.resolve(context).chip;
    final fontSize = size * 0.53; // nu.css: calc(chip * 0.53)

    if (tone == NuChipTone.timer)
      return _buildTimerCircle(theme, size, fontSize);

    final style = _styleFor(theme);

    return Container(
      height: size,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: style.background,
        gradient: style.gradient,
        border: style.borderColor != null
            ? Border.all(color: style.borderColor!, width: style.borderWidth)
            : null,
        borderRadius: BorderRadius.circular(999),
        boxShadow: style.glow != null ? [style.glow!] : null,
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: fontSize, color: iconColor ?? style.textColor),
                const SizedBox(width: 6),
              ],
              if (label != null)
                Text(
                  style.uppercase ? label!.toUpperCase() : label!,
                  style: theme.label.copyWith(
                    fontSize: fontSize,
                    fontWeight: FontWeight.normal,
                    color: style.textColor,
                  ),
                ),
              if (label != null && value != null) const SizedBox(width: 4),
              if (value != null)
                Text(
                  value!,
                  style: theme.label.copyWith(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w800,
                    color: style.valueColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// C10 — "Small chamfered tag, tone border + tone text"
  /// (`design/nucatch-component-spec.md` Theme H). Registry markup
  /// (`.chip` — no `.chamf` class, no `border-radius`) contradicts "chamfered"
  /// here: the rendered board shows a plain sharp-cornered rectangle, which
  /// wins per R1 (rendered board over recipe prose).
  ///
  /// Tone→color: the registry's C10 samples are neutral/primary/gold/
  /// "danger" (red), but [NuChipTone] has no `danger` value — the real
  /// `NuPlayerPanel` "Your turn" chip (the only non-catalog caller of a
  /// non-neutral/primary/gold tone) passes [NuChipTone.success]. Mapped to
  /// red here to match what the registry actually renders for that chip,
  /// not the tone name's literal "success" connotation.
  Widget _buildHoloHud(BuildContext context, NuTheme theme) {
    final size = NuSizes.resolve(context).chip;
    final fontSize = size * 0.53;
    if (tone == NuChipTone.timer)
      return _buildTimerCircle(theme, size, fontSize);

    final style = _holoStyleFor(theme);
    return Container(
      height: size,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(
        color: theme.container,
        border:
            Border.all(color: style.borderColor!, width: theme.outlineWidth),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: fontSize, color: iconColor ?? style.textColor),
                const SizedBox(width: 6),
              ],
              if (label != null)
                Text(
                  label!.toUpperCase(),
                  style: theme.label.copyWith(
                    fontSize: fontSize,
                    letterSpacing: 0.5,
                    color: style.textColor,
                  ),
                ),
              if (label != null && value != null) const SizedBox(width: 4),
              if (value != null)
                Text(
                  value!,
                  style: theme.label.copyWith(
                    fontSize: fontSize,
                    letterSpacing: 0.5,
                    color: style.valueColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  _NuChipStyle _holoStyleFor(NuTheme theme) {
    switch (tone) {
      case NuChipTone.neutral:
        return _NuChipStyle(
          borderColor: theme.outlineVariant,
          textColor: theme.onSurface,
          valueColor: theme.onSurface,
        );
      case NuChipTone.primary:
      case NuChipTone.info:
        return _NuChipStyle(
          borderColor: theme.outline,
          textColor: theme.primary,
          valueColor: theme.primary,
        );
      case NuChipTone.gold:
        return _NuChipStyle(
          borderColor: theme.gold,
          textColor: theme.gold,
          valueColor: theme.gold,
        );
      case NuChipTone.tertiary:
        return _NuChipStyle(
          borderColor: theme.tertiary,
          textColor: theme.tertiary,
          valueColor: theme.tertiary,
        );
      case NuChipTone.success:
        // See doc comment on `_buildHoloHud` — mapped to red to match the
        // registry's "Your turn" sample, not a literal success-green.
        return _NuChipStyle(
          borderColor: theme.error,
          textColor: theme.error,
          valueColor: theme.error,
        );
      case NuChipTone.timer:
        throw StateError('handled above');
    }
  }

  _NuChipStyle _styleFor(NuTheme theme) {
    // Base `.nu-chip`: surface-container fill, a generic white-wash outline
    // (`--md-sys-color-outline-variant`), inverse-surface text,
    // primary-bold value.
    switch (tone) {
      case NuChipTone.neutral:
        return _NuChipStyle(
          background: theme.container,
          borderColor: theme.outlineVariant,
          textColor: theme.onSurface,
          valueColor: theme.primary,
        );
      case NuChipTone.primary:
        return _NuChipStyle(
          background: theme.container,
          // nu.css: `rgba(61, 245, 168, 0.35)` — `glowPrimary` at this alpha.
          borderColor: theme.glowPrimary.withValues(alpha: 0.35),
          textColor: theme.primaryBright,
          valueColor: theme.primary,
        );
      case NuChipTone.success:
        return _NuChipStyle(
          gradient: theme.gradSuccess,
          // Dark text for a vivid gradient fill, same pairing
          // `NuPrimaryButton`/`NuChoiceCard`'s solo variant use for
          // `theme.gradPrimary` — `theme.onSurface` (white) read poorly
          // against this green.
          textColor: theme.onPrimary,
          valueColor: theme.primary,
          glow: BoxShadow(
            color: theme.success.withValues(alpha: 0.45),
            blurRadius: 10,
          ),
        );
      case NuChipTone.tertiary:
        return _NuChipStyle(
          background: theme.tertiary.withValues(alpha: 0.18),
          // nu.css literal `#FF6FA2` — close to but distinct from
          // `theme.tertiary` (`#FA5B93`); no reusable token for it yet.
          borderColor: const Color(0xFFFF6FA2),
          borderWidth: 1.5,
          textColor: theme.onTertiaryContainer,
          valueColor: theme.onSurface,
          glow: BoxShadow(
            color: theme.glowTertiary,
            blurRadius: 20,
          ),
        );
      case NuChipTone.info:
        return _NuChipStyle(
          background: theme.infoContainer,
          // nu.css literal `rgba(120, 160, 230, 0.6)` — a lighter blue wash
          // than `theme.info`, no reusable token for it yet.
          borderColor: const Color(0x99789DE6),
          textColor: theme.onSurface,
          valueColor: theme.primary,
          uppercase: true,
        );
      case NuChipTone.gold:
        return _NuChipStyle(
          background: theme.gold.withValues(alpha: 0.16),
          borderColor: theme.gold.withValues(alpha: 0.7),
          borderWidth: 1.5,
          textColor: theme.gold,
          valueColor: theme.primary,
          // nu.css `--nu-glow-gold`: `rgba(255, 200, 61, 0.55)` == `theme.gold`.
          glow: BoxShadow(
              color: theme.gold.withValues(alpha: 0.55), blurRadius: 14),
        );
      case NuChipTone.timer:
        throw StateError('handled above');
    }
  }
}

class _NuChipStyle {
  final Color? background;
  final Gradient? gradient;
  final Color? borderColor;
  final double borderWidth;
  final Color textColor;
  final Color valueColor;
  final BoxShadow? glow;
  final bool uppercase;

  _NuChipStyle({
    this.background,
    this.gradient,
    this.borderColor,
    this.borderWidth = 1,
    required this.textColor,
    required this.valueColor,
    this.glow,
    this.uppercase = false,
  });
}
