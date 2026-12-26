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

  // Palette — Material 3 color roles (`--md-sys-color-*` in the design
  // system's own token sheet) plus nu-extensions (`--nu-color-*`). `Nu*`
  // widgets read only these; never a literal hex (rule R13).
  final Gradient background;

  // Material 3 roles.
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color secondaryContainer;
  final Color tertiary;
  final Color tertiaryContainer;
  final Color onTertiaryContainer;
  final Color error;
  final Color surfaceDim;
  final Color surface;
  final Color surfaceBright;
  final Color containerLow;
  final Color container;
  final Color containerHigh;
  final Color onSurface;
  final Color onSurfaceVariant;

  /// `--nu-grad-glass` — the translucent surface wash every `.nu-glass`
  /// panel uses (score/player cards, toasts, rank rows): white top-to-bottom,
  /// alpha 0.13 → 0.05. The matching outline/shadow are one-off literals
  /// (see `NuGlassPanel`), not reusable enough yet for their own slot here.
  final Gradient gradGlass;

  // nu-extensions: theme accents the Material 3 role set has no slot for.
  final Color energy;
  final Color gold;
  final Color success;
  final Color primaryBright;
  final Color muted;
  final Color empty;
  final Color track;
  final Color vsHot;
  final Color info;
  final Color infoContainer;

  // Difficulty tiles (`--nu-color-easy/medium/hard/extreme` +
  // `--nu-grad-easy/medium/hard/extreme`): solid candy colors for text/icons,
  // the matching 3-stop gradient for the tile fill itself.
  final Color easy;
  final Color medium;
  final Color hard;
  final Color extreme;
  final Gradient gradEasy;
  final Gradient gradMedium;
  final Gradient gradHard;
  final Gradient gradExtreme;

  // Raised-component gradients (`--nu-grad-*`) + their bottom "candy edge"
  // shadow color (`--nu-edge-*`) — see [edgeShadowDepth] for the depth these
  // edges are drawn at.
  final Gradient gradPrimary;
  final Gradient gradPrimaryPressed;
  final Color edgePrimary;
  final Gradient gradSecondary;
  final Color edgeSecondary;
  final Gradient gradLink;
  final Color edgeLink;
  final Gradient gradKey;
  final Gradient gradKeyPressed;
  final Gradient gradKeyFn;
  final Color edgeKey;
  final Gradient gradSuccess;
  final Color edgeSuccess;
  final Gradient gradCombat;
  final Color edgeCombat;

  /// The literal glow color `design/canvas/nu.css` bakes into
  /// `--nu-elev-primary`/`--nu-elev-key-pressed` (`rgba(61, 245, 168, *)`,
  /// i.e. `#3DF5A8`) — nu.css treats it as an elevation-recipe constant, not
  /// an alias of [primary] (`#4DF8A9`); the two are close but distinct.
  final Color glowPrimary;

  /// The literal glow color for tertiary/pink accent (used in rank badges,
  /// choice cards, player panels). Like [glowPrimary], not derived from
  /// [tertiary] but a distinct nu.css constant.
  final Color glowTertiary;

  /// The literal glow color for gold accents (e.g., gold blips in [NuRadar]).
  /// Like [glowPrimary], a distinct nu.css constant, not derived from [gold].
  final Color glowGold;

  /// Outline color — `--md-sys-color-outline` (`rgba(255,255,255,.28)`).
  /// Used in glass panels and glass-derived components.
  final Color outline;

  /// Outline variant color — `--md-sys-color-outline-variant`
  /// (`rgba(255,255,255,.14)`). Used in chips and outlines.
  final Color outlineVariant;

  /// Generic elevation shadow color (`rgba(0,0,0,.35)`). Used across
  /// glass panels, choice cards, and tab shadows.
  final Color shadowElevation;

  // Radar tone colors: primary vs tertiary rings/glows for the [NuRadar]
  // background decoration. Each tone has 4 values (fill, ring, glow, sweep).
  /// NuRadar primary tone (mint) — background fill.
  final Color radarFillPrimary;

  /// NuRadar primary tone (mint) — ring outline.
  final Color radarRingPrimary;

  /// NuRadar primary tone (mint) — outer glow shadow.
  final Color radarGlowPrimary;

  /// NuRadar primary tone (mint) — rotating sweep gradient.
  final Color radarSweepPrimary;

  /// NuRadar tertiary tone (pink) — background fill.
  final Color radarFillTertiary;

  /// NuRadar tertiary tone (pink) — ring outline.
  final Color radarRingTertiary;

  /// NuRadar tertiary tone (pink) — outer glow shadow.
  final Color radarGlowTertiary;

  /// NuRadar tertiary tone (pink) — rotating sweep gradient.
  final Color radarSweepTertiary;

  /// Not Just Color (idea 2026-12-25-06) — the colour-blind-safe stand-in
  /// for [success] (blue) that [withColourSafePalette] swaps in when the
  /// player turns on Settings > Colour-blind friendly colours. Defaults to
  /// a lightened Okabe-Ito sky blue (legible on every dark surface); a
  /// theme may override it.
  final Color colourSafeSuccess;

  /// The colour-blind-safe stand-in for [error] (Okabe-Ito orange) — see
  /// [colourSafeSuccess].
  final Color colourSafeError;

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
    required this.gradGlass,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.secondaryContainer,
    required this.tertiary,
    required this.tertiaryContainer,
    required this.onTertiaryContainer,
    required this.error,
    required this.surfaceDim,
    required this.surface,
    required this.surfaceBright,
    required this.containerLow,
    required this.container,
    required this.containerHigh,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.energy,
    required this.gold,
    required this.success,
    required this.primaryBright,
    required this.muted,
    required this.empty,
    required this.track,
    required this.vsHot,
    required this.info,
    required this.infoContainer,
    required this.easy,
    required this.medium,
    required this.hard,
    required this.extreme,
    required this.gradEasy,
    required this.gradMedium,
    required this.gradHard,
    required this.gradExtreme,
    required this.gradPrimary,
    required this.gradPrimaryPressed,
    required this.edgePrimary,
    required this.gradSecondary,
    required this.edgeSecondary,
    required this.gradLink,
    required this.edgeLink,
    required this.gradKey,
    required this.gradKeyPressed,
    required this.gradKeyFn,
    required this.edgeKey,
    required this.gradSuccess,
    required this.edgeSuccess,
    required this.gradCombat,
    required this.edgeCombat,
    required this.glowPrimary,
    Color? glowTertiary,
    Color? glowGold,
    Color? outline,
    Color? outlineVariant,
    Color? shadowElevation,
    Color? radarFillPrimary,
    Color? radarRingPrimary,
    Color? radarGlowPrimary,
    Color? radarSweepPrimary,
    Color? radarFillTertiary,
    Color? radarRingTertiary,
    Color? radarGlowTertiary,
    Color? radarSweepTertiary,
    Color? colourSafeSuccess,
    Color? colourSafeError,
    required this.display,
    required this.h1,
    required this.h2,
    required this.body,
    required this.label,
    required this.caption,
    this.labelUppercase = true,
    required this.radiusButton,
    required this.radiusCard,
    required this.radiusKey,
    this.edgeShadowDepth = 0,
    this.innerHighlightOpacity = 0,
    this.outlineWidth = 1,
    this.glowBlurMin = 0,
    this.glowBlurMax = 0,
  })  : glowTertiary = glowTertiary ?? const Color(0x73FF4D8D),
        glowGold = glowGold ?? const Color(0x8CFFC83D),
        outline = outline ?? const Color(0x47FFFFFF),
        outlineVariant = outlineVariant ?? const Color(0x24FFFFFF),
        shadowElevation = shadowElevation ?? const Color(0x59000000),
        radarFillPrimary = radarFillPrimary ?? const Color(0x5956A091),
        radarRingPrimary = radarRingPrimary ?? const Color(0x736EDC96),
        radarGlowPrimary = radarGlowPrimary ?? const Color(0x5950C878),
        radarSweepPrimary = radarSweepPrimary ?? const Color(0x8C78FFA0),
        radarFillTertiary = radarFillTertiary ?? const Color(0x33FF4D8D),
        radarRingTertiary = radarRingTertiary ?? const Color(0x61FF4D8D),
        radarGlowTertiary = radarGlowTertiary ?? const Color(0x4DFF4D8D),
        radarSweepTertiary = radarSweepTertiary ?? const Color(0x73FF4D8D),
        // Okabe-Ito "sky blue" / "orange" — the pair the Okabe-Ito
        // colour-universal palette recommends for deuteranopia/protanopia/
        // tritanopia; both read on every theme's dark (and paper) surfaces.
        colourSafeSuccess = colourSafeSuccess ?? const Color(0xFF56B4E9),
        colourSafeError = colourSafeError ?? const Color(0xFFE69F00);

  @override
  NuTheme copyWith({
    NuThemeId? id,
    String? name,
    Gradient? background,
    Gradient? gradGlass,
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? secondary,
    Color? secondaryContainer,
    Color? tertiary,
    Color? tertiaryContainer,
    Color? onTertiaryContainer,
    Color? error,
    Color? surfaceDim,
    Color? surface,
    Color? surfaceBright,
    Color? containerLow,
    Color? container,
    Color? containerHigh,
    Color? onSurface,
    Color? onSurfaceVariant,
    Color? energy,
    Color? gold,
    Color? success,
    Color? primaryBright,
    Color? muted,
    Color? empty,
    Color? track,
    Color? vsHot,
    Color? info,
    Color? infoContainer,
    Color? easy,
    Color? medium,
    Color? hard,
    Color? extreme,
    Gradient? gradEasy,
    Gradient? gradMedium,
    Gradient? gradHard,
    Gradient? gradExtreme,
    Gradient? gradPrimary,
    Gradient? gradPrimaryPressed,
    Color? edgePrimary,
    Gradient? gradSecondary,
    Color? edgeSecondary,
    Gradient? gradLink,
    Color? edgeLink,
    Gradient? gradKey,
    Gradient? gradKeyPressed,
    Gradient? gradKeyFn,
    Color? edgeKey,
    Gradient? gradSuccess,
    Color? edgeSuccess,
    Gradient? gradCombat,
    Color? edgeCombat,
    Color? glowPrimary,
    Color? glowTertiary,
    Color? glowGold,
    Color? outline,
    Color? outlineVariant,
    Color? shadowElevation,
    Color? radarFillPrimary,
    Color? radarRingPrimary,
    Color? radarGlowPrimary,
    Color? radarSweepPrimary,
    Color? radarFillTertiary,
    Color? radarRingTertiary,
    Color? radarGlowTertiary,
    Color? radarSweepTertiary,
    Color? colourSafeSuccess,
    Color? colourSafeError,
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
      gradGlass: gradGlass ?? this.gradGlass,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      secondary: secondary ?? this.secondary,
      secondaryContainer: secondaryContainer ?? this.secondaryContainer,
      tertiary: tertiary ?? this.tertiary,
      tertiaryContainer: tertiaryContainer ?? this.tertiaryContainer,
      onTertiaryContainer: onTertiaryContainer ?? this.onTertiaryContainer,
      error: error ?? this.error,
      surfaceDim: surfaceDim ?? this.surfaceDim,
      surface: surface ?? this.surface,
      surfaceBright: surfaceBright ?? this.surfaceBright,
      containerLow: containerLow ?? this.containerLow,
      container: container ?? this.container,
      containerHigh: containerHigh ?? this.containerHigh,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
      energy: energy ?? this.energy,
      gold: gold ?? this.gold,
      success: success ?? this.success,
      primaryBright: primaryBright ?? this.primaryBright,
      muted: muted ?? this.muted,
      empty: empty ?? this.empty,
      track: track ?? this.track,
      vsHot: vsHot ?? this.vsHot,
      info: info ?? this.info,
      infoContainer: infoContainer ?? this.infoContainer,
      easy: easy ?? this.easy,
      medium: medium ?? this.medium,
      hard: hard ?? this.hard,
      extreme: extreme ?? this.extreme,
      gradEasy: gradEasy ?? this.gradEasy,
      gradMedium: gradMedium ?? this.gradMedium,
      gradHard: gradHard ?? this.gradHard,
      gradExtreme: gradExtreme ?? this.gradExtreme,
      gradPrimary: gradPrimary ?? this.gradPrimary,
      gradPrimaryPressed: gradPrimaryPressed ?? this.gradPrimaryPressed,
      edgePrimary: edgePrimary ?? this.edgePrimary,
      gradSecondary: gradSecondary ?? this.gradSecondary,
      edgeSecondary: edgeSecondary ?? this.edgeSecondary,
      gradLink: gradLink ?? this.gradLink,
      edgeLink: edgeLink ?? this.edgeLink,
      gradKey: gradKey ?? this.gradKey,
      gradKeyPressed: gradKeyPressed ?? this.gradKeyPressed,
      gradKeyFn: gradKeyFn ?? this.gradKeyFn,
      edgeKey: edgeKey ?? this.edgeKey,
      gradSuccess: gradSuccess ?? this.gradSuccess,
      edgeSuccess: edgeSuccess ?? this.edgeSuccess,
      gradCombat: gradCombat ?? this.gradCombat,
      edgeCombat: edgeCombat ?? this.edgeCombat,
      glowPrimary: glowPrimary ?? this.glowPrimary,
      glowTertiary: glowTertiary ?? this.glowTertiary,
      glowGold: glowGold ?? this.glowGold,
      outline: outline ?? this.outline,
      outlineVariant: outlineVariant ?? this.outlineVariant,
      shadowElevation: shadowElevation ?? this.shadowElevation,
      radarFillPrimary: radarFillPrimary ?? this.radarFillPrimary,
      radarRingPrimary: radarRingPrimary ?? this.radarRingPrimary,
      radarGlowPrimary: radarGlowPrimary ?? this.radarGlowPrimary,
      radarSweepPrimary: radarSweepPrimary ?? this.radarSweepPrimary,
      radarFillTertiary: radarFillTertiary ?? this.radarFillTertiary,
      radarRingTertiary: radarRingTertiary ?? this.radarRingTertiary,
      radarGlowTertiary: radarGlowTertiary ?? this.radarGlowTertiary,
      radarSweepTertiary: radarSweepTertiary ?? this.radarSweepTertiary,
      colourSafeSuccess: colourSafeSuccess ?? this.colourSafeSuccess,
      colourSafeError: colourSafeError ?? this.colourSafeError,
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
      gradGlass: Gradient.lerp(gradGlass, other.gradGlass, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryContainer:
          Color.lerp(primaryContainer, other.primaryContainer, t)!,
      onPrimaryContainer:
          Color.lerp(onPrimaryContainer, other.onPrimaryContainer, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondaryContainer:
          Color.lerp(secondaryContainer, other.secondaryContainer, t)!,
      tertiary: Color.lerp(tertiary, other.tertiary, t)!,
      tertiaryContainer:
          Color.lerp(tertiaryContainer, other.tertiaryContainer, t)!,
      onTertiaryContainer:
          Color.lerp(onTertiaryContainer, other.onTertiaryContainer, t)!,
      error: Color.lerp(error, other.error, t)!,
      surfaceDim: Color.lerp(surfaceDim, other.surfaceDim, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceBright: Color.lerp(surfaceBright, other.surfaceBright, t)!,
      containerLow: Color.lerp(containerLow, other.containerLow, t)!,
      container: Color.lerp(container, other.container, t)!,
      containerHigh: Color.lerp(containerHigh, other.containerHigh, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      onSurfaceVariant:
          Color.lerp(onSurfaceVariant, other.onSurfaceVariant, t)!,
      energy: Color.lerp(energy, other.energy, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      success: Color.lerp(success, other.success, t)!,
      primaryBright: Color.lerp(primaryBright, other.primaryBright, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      empty: Color.lerp(empty, other.empty, t)!,
      track: Color.lerp(track, other.track, t)!,
      vsHot: Color.lerp(vsHot, other.vsHot, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      easy: Color.lerp(easy, other.easy, t)!,
      medium: Color.lerp(medium, other.medium, t)!,
      hard: Color.lerp(hard, other.hard, t)!,
      extreme: Color.lerp(extreme, other.extreme, t)!,
      gradEasy: Gradient.lerp(gradEasy, other.gradEasy, t)!,
      gradMedium: Gradient.lerp(gradMedium, other.gradMedium, t)!,
      gradHard: Gradient.lerp(gradHard, other.gradHard, t)!,
      gradExtreme: Gradient.lerp(gradExtreme, other.gradExtreme, t)!,
      gradPrimary: Gradient.lerp(gradPrimary, other.gradPrimary, t)!,
      gradPrimaryPressed:
          Gradient.lerp(gradPrimaryPressed, other.gradPrimaryPressed, t)!,
      edgePrimary: Color.lerp(edgePrimary, other.edgePrimary, t)!,
      gradSecondary: Gradient.lerp(gradSecondary, other.gradSecondary, t)!,
      edgeSecondary: Color.lerp(edgeSecondary, other.edgeSecondary, t)!,
      gradLink: Gradient.lerp(gradLink, other.gradLink, t)!,
      edgeLink: Color.lerp(edgeLink, other.edgeLink, t)!,
      gradKey: Gradient.lerp(gradKey, other.gradKey, t)!,
      gradKeyPressed: Gradient.lerp(gradKeyPressed, other.gradKeyPressed, t)!,
      gradKeyFn: Gradient.lerp(gradKeyFn, other.gradKeyFn, t)!,
      edgeKey: Color.lerp(edgeKey, other.edgeKey, t)!,
      gradSuccess: Gradient.lerp(gradSuccess, other.gradSuccess, t)!,
      edgeSuccess: Color.lerp(edgeSuccess, other.edgeSuccess, t)!,
      gradCombat: Gradient.lerp(gradCombat, other.gradCombat, t)!,
      edgeCombat: Color.lerp(edgeCombat, other.edgeCombat, t)!,
      glowPrimary: Color.lerp(glowPrimary, other.glowPrimary, t)!,
      glowTertiary: Color.lerp(glowTertiary, other.glowTertiary, t)!,
      glowGold: Color.lerp(glowGold, other.glowGold, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      outlineVariant: Color.lerp(outlineVariant, other.outlineVariant, t)!,
      shadowElevation: Color.lerp(shadowElevation, other.shadowElevation, t)!,
      radarFillPrimary:
          Color.lerp(radarFillPrimary, other.radarFillPrimary, t)!,
      radarRingPrimary:
          Color.lerp(radarRingPrimary, other.radarRingPrimary, t)!,
      radarGlowPrimary:
          Color.lerp(radarGlowPrimary, other.radarGlowPrimary, t)!,
      radarSweepPrimary:
          Color.lerp(radarSweepPrimary, other.radarSweepPrimary, t)!,
      radarFillTertiary:
          Color.lerp(radarFillTertiary, other.radarFillTertiary, t)!,
      radarRingTertiary:
          Color.lerp(radarRingTertiary, other.radarRingTertiary, t)!,
      radarGlowTertiary:
          Color.lerp(radarGlowTertiary, other.radarGlowTertiary, t)!,
      radarSweepTertiary:
          Color.lerp(radarSweepTertiary, other.radarSweepTertiary, t)!,
      colourSafeSuccess:
          Color.lerp(colourSafeSuccess, other.colourSafeSuccess, t)!,
      colourSafeError: Color.lerp(colourSafeError, other.colourSafeError, t)!,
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

  /// Not Just Color (idea 2026-12-25-06): this theme with its right/wrong
  /// feedback tokens swapped for the colour-blind-safe pair —
  /// [success] -> [colourSafeSuccess], [error] -> [colourSafeError], and
  /// [gradSuccess]/[edgeSuccess] re-derived from [colourSafeSuccess].
  ///
  /// Applied once, in `main.dart`'s `themeBuilder`, while the Settings
  /// switch is on; no widget reads the switch itself. Every other token is
  /// untouched. The companions keep this theme's own shape: each gradient
  /// stop / the edge keeps its lightness offset from [success] (so a flat
  /// fill stays flat and a light-to-dark ramp stays a ramp) and its own
  /// alpha, with [colourSafeSuccess]'s hue and saturation — no per-theme
  /// literal.
  NuTheme withColourSafePalette() {
    return copyWith(
      success: colourSafeSuccess,
      error: colourSafeError,
      gradSuccess: _colourSafeGradient(gradSuccess),
      edgeSuccess: _colourSafeShade(edgeSuccess),
    );
  }

  /// [source] re-expressed around [colourSafeSuccess]: same lightness
  /// offset from [success], same alpha (see [withColourSafePalette]).
  Color _colourSafeShade(Color source) {
    final base = HSLColor.fromColor(colourSafeSuccess);
    final offset = HSLColor.fromColor(source).lightness -
        HSLColor.fromColor(success).lightness;
    return base
        .withLightness((base.lightness + offset).clamp(0.0, 1.0))
        .toColor()
        .withValues(alpha: source.a);
  }

  Gradient _colourSafeGradient(Gradient source) {
    final colors = [for (final c in source.colors) _colourSafeShade(c)];
    if (source is LinearGradient) {
      return LinearGradient(
        begin: source.begin,
        end: source.end,
        colors: colors,
        stops: source.stops,
        tileMode: source.tileMode,
        transform: source.transform,
      );
    }
    if (source is RadialGradient) {
      return RadialGradient(
        center: source.center,
        radius: source.radius,
        colors: colors,
        stops: source.stops,
        tileMode: source.tileMode,
        focal: source.focal,
        focalRadius: source.focalRadius,
        transform: source.transform,
      );
    }
    if (source is SweepGradient) {
      return SweepGradient(
        center: source.center,
        startAngle: source.startAngle,
        endAngle: source.endAngle,
        colors: colors,
        stops: source.stops,
        tileMode: source.tileMode,
        transform: source.transform,
      );
    }
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: colors.length >= 2 ? colors : [colors.first, colors.first],
    );
  }
}
