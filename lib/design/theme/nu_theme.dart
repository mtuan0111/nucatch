import 'package:flutter/material.dart';

import 'nu_theme_id.dart';

/// Per-theme design tokens (`design/nucatch-design-consistency-rules.md` §3
/// and `design/nucatch-component-spec.md` §1/§3).
///
/// One instance per theme, read via `Theme.of(context).extension<NuTheme>()`.
/// `Nu*` catalog widgets build their look from these fields plus [NuMotion]
/// — never from literal colors, fonts, radii or durations (rule R13 / spec
/// "ARCHITECTURE RULES").
@immutable
class NuTheme extends ThemeExtension<NuTheme> {
  final NuThemeId id;
  final String name;

  // Palette (rules §3 token table).
  final Gradient background;
  final Color surface;
  final Color surfaceBorder;
  final Color primary;
  final Color accent;
  final Color gold;
  final Color danger;
  final Color textPrimary;
  final Color textMuted;

  // Typography (component-spec §1 type scale). Numeric styles already carry
  // `FontFeature.tabularFigures()` where the spec requires it.
  final TextStyle display;
  final TextStyle h1;
  final TextStyle h2;
  final TextStyle body;
  final TextStyle label;
  final TextStyle caption;

  /// Whether `label`-styled text is rendered UPPERCASE in this theme (rules
  /// §3, e.g. Teal Glow/Neon/Pixel/Holo are UPPERCASE; Clay/Cosmic/Doodle are
  /// sentence case). Widgets apply this, never the caller.
  final bool labelUppercase;

  // Shape (rules §3 "radius" row).
  final double radiusButton;
  final double radiusCard;
  final double radiusKey;

  // "Glossy 3D edge" shadow recipe (rules §3 "shadow" row, e.g. Teal Glow):
  // every raised component (buttons, cards, keys) drops a bottom edge this
  // many px deep, shaded darker from its own fill color, plus an inner top
  // highlight at this opacity. The shade color itself is per-component (not
  // a single theme-wide color), so it isn't stored here. Themes that don't
  // use this recipe (e.g. Neon Arcade's bloom glow below) leave both at 0.
  final double edgeShadowDepth;
  final double innerHighlightOpacity;

  // Generic outline + "neon bloom" glow recipe (rules §3 "surface"/"shadow"
  // rows, e.g. Neon Arcade, Holo HUD): border thickness, and the min/max
  // blur radius its glow breathes between (O3 motion row). Themes that
  // don't use a glow (e.g. Teal Glow) leave the blur range at 0.
  final double outlineWidth;
  final double glowBlurMin;
  final double glowBlurMax;

  const NuTheme({
    required this.id,
    required this.name,
    required this.background,
    required this.surface,
    required this.surfaceBorder,
    required this.primary,
    required this.accent,
    required this.gold,
    required this.danger,
    required this.textPrimary,
    required this.textMuted,
    required this.display,
    required this.h1,
    required this.h2,
    required this.body,
    required this.label,
    required this.caption,
    required this.labelUppercase,
    required this.radiusButton,
    required this.radiusCard,
    required this.radiusKey,
    required this.edgeShadowDepth,
    required this.innerHighlightOpacity,
    required this.outlineWidth,
    required this.glowBlurMin,
    required this.glowBlurMax,
  });

  @override
  NuTheme copyWith({
    NuThemeId? id,
    String? name,
    Gradient? background,
    Color? surface,
    Color? surfaceBorder,
    Color? primary,
    Color? accent,
    Color? gold,
    Color? danger,
    Color? textPrimary,
    Color? textMuted,
    TextStyle? display,
    TextStyle? h1,
    TextStyle? h2,
    TextStyle? body,
    TextStyle? label,
    TextStyle? caption,
    bool? labelUppercase,
    double? radiusButton,
    double? radiusCard,
    double? radiusKey,
    double? edgeShadowDepth,
    double? innerHighlightOpacity,
    double? outlineWidth,
    double? glowBlurMin,
    double? glowBlurMax,
  }) {
    return NuTheme(
      id: id ?? this.id,
      name: name ?? this.name,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceBorder: surfaceBorder ?? this.surfaceBorder,
      primary: primary ?? this.primary,
      accent: accent ?? this.accent,
      gold: gold ?? this.gold,
      danger: danger ?? this.danger,
      textPrimary: textPrimary ?? this.textPrimary,
      textMuted: textMuted ?? this.textMuted,
      display: display ?? this.display,
      h1: h1 ?? this.h1,
      h2: h2 ?? this.h2,
      body: body ?? this.body,
      label: label ?? this.label,
      caption: caption ?? this.caption,
      labelUppercase: labelUppercase ?? this.labelUppercase,
      radiusButton: radiusButton ?? this.radiusButton,
      radiusCard: radiusCard ?? this.radiusCard,
      radiusKey: radiusKey ?? this.radiusKey,
      edgeShadowDepth: edgeShadowDepth ?? this.edgeShadowDepth,
      innerHighlightOpacity:
          innerHighlightOpacity ?? this.innerHighlightOpacity,
      outlineWidth: outlineWidth ?? this.outlineWidth,
      glowBlurMin: glowBlurMin ?? this.glowBlurMin,
      glowBlurMax: glowBlurMax ?? this.glowBlurMax,
    );
  }

  @override
  NuTheme lerp(ThemeExtension<NuTheme>? other, double t) {
    if (other is! NuTheme) return this;
    final snapToOther = t > 0.5;
    return NuTheme(
      id: snapToOther ? other.id : id,
      name: snapToOther ? other.name : name,
      background: Gradient.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceBorder: Color.lerp(surfaceBorder, other.surfaceBorder, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      display: TextStyle.lerp(display, other.display, t)!,
      h1: TextStyle.lerp(h1, other.h1, t)!,
      h2: TextStyle.lerp(h2, other.h2, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      label: TextStyle.lerp(label, other.label, t)!,
      caption: TextStyle.lerp(caption, other.caption, t)!,
      labelUppercase: snapToOther ? other.labelUppercase : labelUppercase,
      radiusButton: lerpDouble(radiusButton, other.radiusButton, t),
      radiusCard: lerpDouble(radiusCard, other.radiusCard, t),
      radiusKey: lerpDouble(radiusKey, other.radiusKey, t),
      edgeShadowDepth: lerpDouble(edgeShadowDepth, other.edgeShadowDepth, t),
      innerHighlightOpacity:
          lerpDouble(innerHighlightOpacity, other.innerHighlightOpacity, t),
      outlineWidth: lerpDouble(outlineWidth, other.outlineWidth, t),
      glowBlurMin: lerpDouble(glowBlurMin, other.glowBlurMin, t),
      glowBlurMax: lerpDouble(glowBlurMax, other.glowBlurMax, t),
    );
  }

  static double lerpDouble(double a, double b, double t) => a + (b - a) * t;
}
