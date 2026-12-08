import 'package:flutter/material.dart';

import '../nu_motion.dart';
import '../nu_theme.dart';
import '../nu_theme_id.dart';

/// Theme C — Clay Toy, "squishy and bouncy"
/// (`design/nucatch-design-consistency-rules.md` §3 Theme C + §3b Theme C;
/// `design/nucatch-component-spec.md` §3 Theme C; exact hex/radius/shadow
/// numbers transcribed verbatim from `design/refs/html/clay_registry.html`'s
/// `:root` token block and per-component CSS rules — the registry is the
/// coded, pixel-precise recreation of the written spec, so it wins over the
/// hand-drawn mockups for discrete values).
///
/// Unlike Cosmic (starfield/Saturn-ring/comet custom painters) Clay Toy's
/// look is almost entirely the *same* generic "glossy 3D edge" recipe Teal
/// Glow already uses (`NuTheme.edgeShadowDepth` / `innerHighlightOpacity` /
/// `outlineWidth`) — just with different numbers (flat fill instead of a
/// 3-stop gradient, a soft *blurred* drop shadow instead of a hard offset
/// box, a 2px rim border, and a radial corner highlight instead of a 2px top
/// strip). Every `Nu*` widget still needs its own `case NuThemeId.clayToy:`
/// arm (the catalog has no default/fallback render path), but none of them
/// need a bespoke `CustomPainter` shape — see each widget's clay branch.
const _bg = Color(0xFFFFF6E6);
const _bgDeep = Color(0xFFFFF0D8);
const _clay = Color(0xFFFFEFD6);
const _clayDeep = Color(0xFFFFE6C2);
const _text = Color(0xFF3B2F2A);
const _muted = Color(0xFF8A7A70);

const _mint = Color(0xFF6ED7A4);
const _mintRim = Color(0xFF4FB487);
const _mintLight = Color(0xFFBFEFD8);
const _coral = Color(0xFFFF8A73);
const _coralRim = Color(0xFFDD6A52);
const _butter = Color(0xFFFFD66B);
const _butterRim = Color(0xFFE0A83A);
const _lilac = Color(0xFFB9A3FF);
const _peach = Color(0xFFFFC1A1);
const _sky = Color(0xFF9AD7FF);

// `--md-sys-color-*` roles + nu-extensions, derived from the registry's
// component CSS (chip tone-mint text `#215A3F`, opponent panel `#FFD9CC`,
// crown/star fill `--butter-rim`, countdown/display gradient top stop
// `#8BFFC9`, `.stars`/`.hearts` empty-slot `rgba(59,47,42,.15)`).
const _onPrimaryContainer = Color(0xFF215A3F);
const _tertiaryContainer = Color(0xFFFFD9CC);
const _primaryBright = Color(0xFF8BFFC9);
const _empty = Color(0x263B2F2A);
const _infoContainer = Color(0xFFE3F4FF);
const _glowTertiary = Color(0x73FF8A73);
const _glowGold = Color(0x8CFFD66B);
const _outline = Color(0x1A3B2F2A); // rgba(59,47,42,.1)
const _outlineVariant = Color(0x123B2F2A); // rgba(59,47,42,.07)
const _shadowElevation = Color(0x593B2F2A);

// Flat 2-stop "gradients" (same color twice): every raised Clay component
// is a FLAT pastel fill in the registry CSS (`.btn-primary{background:var
// (--mint)}`, no linear gradient) — the puffy highlight is a separate radial
// overlay layer each widget branch paints itself (`innerHighlightOpacity`),
// not baked into the fill gradient like Teal Glow's 3-stop candy recipe.
const _gradPrimary = LinearGradient(colors: [_mint, _mint]);
const _gradSecondary = LinearGradient(colors: [_coral, _coral]);
const _gradLink = LinearGradient(colors: [_clay, _clay]);
const _gradKey = LinearGradient(colors: [_mintLight, _mintLight]);
// O5 "slight color darken" on press — a touch darker than `_mintLight`.
const _gradKeyPressed =
    LinearGradient(colors: [Color(0xFFA8E0C0), Color(0xFFA8E0C0)]);
const _gradKeyFn = LinearGradient(colors: [_peach, _peach]);
const _gradSuccess = LinearGradient(colors: [_mint, _mint]);
const _gradCombat = LinearGradient(colors: [_coral, _coral]);
const _gradEasy = LinearGradient(colors: [_mint, _mint]);
const _gradMedium = LinearGradient(colors: [_butter, _butter]);
const _gradHard = LinearGradient(colors: [_coral, _coral]);
const _gradExtreme = LinearGradient(colors: [_lilac, _lilac]);
// Clay has no frosted-glass look; kept warm/neutral for the rare generic
// fallback a shared widget might still read (`NuTheme.gradGlass` is
// required) — `NuGlassPanel`'s own clay branch bypasses this with a solid
// clay slab instead (component-spec C09).
const _gradGlass = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0x26FFFFFF), Color(0x0FFFFFFF)],
);

class ClayToyTheme extends NuTheme {
  const ClayToyTheme()
      : super(
          id: NuThemeId.clayToy,
          name: 'Clay Toy',
          background: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_bg, _bgDeep],
          ),
          gradGlass: _gradGlass,
          primary: _mint,
          onPrimary: Colors.white,
          primaryContainer: _mintLight,
          onPrimaryContainer: _onPrimaryContainer,
          secondary: _coral,
          secondaryContainer: _peach,
          tertiary: _coral,
          tertiaryContainer: _tertiaryContainer,
          onTertiaryContainer: _text,
          error: _coralRim,
          surfaceDim: _bgDeep,
          surface: _bg,
          surfaceBright: _clay,
          containerLow: _bgDeep,
          container: _clay,
          containerHigh: _clayDeep,
          onSurface: _text,
          onSurfaceVariant: _muted,
          energy: _butter,
          gold: _butterRim,
          success: _mintRim,
          primaryBright: _primaryBright,
          muted: _muted,
          empty: _empty,
          track: _bgDeep,
          vsHot: _butterRim,
          info: _sky,
          infoContainer: _infoContainer,
          easy: _mint,
          medium: _butter,
          hard: _coral,
          extreme: _lilac,
          gradEasy: _gradEasy,
          gradMedium: _gradMedium,
          gradHard: _gradHard,
          gradExtreme: _gradExtreme,
          gradPrimary: _gradPrimary,
          gradPrimaryPressed: _gradPrimary,
          edgePrimary: _mintRim,
          gradSecondary: _gradSecondary,
          edgeSecondary: _coralRim,
          gradLink: _gradLink,
          edgeLink: _clayDeep,
          gradKey: _gradKey,
          gradKeyPressed: _gradKeyPressed,
          gradKeyFn: _gradKeyFn,
          edgeKey: _mintRim,
          gradSuccess: _gradSuccess,
          edgeSuccess: _mintRim,
          gradCombat: _gradCombat,
          edgeCombat: _coralRim,
          glowPrimary: _primaryBright,
          glowTertiary: _glowTertiary,
          glowGold: _glowGold,
          outline: _outline,
          outlineVariant: _outlineVariant,
          shadowElevation: _shadowElevation,
          radarFillPrimary: const Color(0x596ED7A4),
          radarRingPrimary: const Color(0x734FB487),
          radarGlowPrimary: const Color(0x596ED7A4),
          radarSweepPrimary: const Color(0x8C6ED7A4),
          radarFillTertiary: const Color(0x33FF8A73),
          radarRingTertiary: const Color(0x61DD6A52),
          radarGlowTertiary: const Color(0x4DFF8A73),
          radarSweepTertiary: const Color(0x73FF8A73),
          display: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 72,
            height: 80 / 72,
            fontWeight: FontWeight.w700,
            color: _text,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
          h1: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 28,
            height: 34 / 28,
            fontWeight: FontWeight.w700,
            color: _text,
          ),
          h2: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 20,
            height: 26 / 20,
            fontWeight: FontWeight.w600,
            color: _text,
          ),
          body: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 15,
            height: 22 / 15,
            fontWeight: FontWeight.w500,
            color: _text,
          ),
          label: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 16,
            height: 20 / 16,
            fontWeight: FontWeight.w600,
            color: _text,
          ),
          caption: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 14,
            height: 18 / 14,
            fontWeight: FontWeight.w500,
            color: _muted,
          ),
          labelUppercase: false,
          radiusButton: 32,
          radiusCard: 28,
          radiusKey: 22,
          // Component-spec §3 Theme C C05: "soft drop shadow (0,8) blur 16
          // ... inner top-left highlight (radial white 45%)" — exact match
          // to Teal Glow's generic recipe fields, just different numbers
          // (Teal: 8 / 0.35) and a 2px rim border via `outlineWidth` (Teal
          // has no border at all).
          edgeShadowDepth: 8,
          innerHighlightOpacity: 0.45,
          outlineWidth: 2,
        );
}

final NuTheme clayToyTheme = ClayToyTheme();

class ClayToyMotion extends NuMotion {
  const ClayToyMotion()
      : super(
          // O4 "Cards pop in with bounce | scale(curve: elasticOut) | 500ms,
          // 80ms stagger".
          enter: const Duration(milliseconds: 500),
          // O3 "press 90ms; release spring" + O5 "Key squishes down and
          // springs back ... spring ~250ms" (press 90 + release 160 = 250).
          press: const Duration(milliseconds: 90),
          release: const Duration(milliseconds: 160),
          // O6 "Number drops from above with a bounce ... drop 500ms".
          numberIn: const Duration(milliseconds: 500),
          // O7 "Correct: number puffs up ... Wrong: rotational wobble | 400ms".
          feedback: const Duration(milliseconds: 400),
          // O13 "Clay trophy bounces in ... | 700ms; confetti 2.5s".
          reward: const Duration(milliseconds: 700),
          // No explicit idle-loop override in rules §3b Theme C's O3 row
          // (only press/release are given numbers) — kept at the shared
          // baseline (rules §2) rather than invented.
          ctaPulse: const Duration(milliseconds: 2000),
          // O1 "Pastel blobs slowly morph; tiny stars bob | 8s loop easeInOut".
          ambient: const Duration(seconds: 8),
          enterCurve: Curves.elasticOut,
          numberCurve: Curves.bounceOut,
          ambientParticles: 14,
        );
}

final NuMotion clayToyMotion = ClayToyMotion();
