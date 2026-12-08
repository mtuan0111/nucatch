import 'package:flutter/material.dart';

import '../nu_motion.dart';
import '../nu_theme.dart';
import '../nu_theme_id.dart';

/// Theme B — Neon Arcade, "synthwave power-on"
/// (`design/nucatch-design-consistency-rules.md` §3 Theme B + §3b Theme B;
/// fonts from `design/nucatch-component-spec.md` §3 Theme B).
///
/// Rules §3 gives no separate "danger/combat" color for this theme (unlike
/// Teal Glow); combat screens reuse the magenta accent (signature motif 7 —
/// "magenta neon frames"), so [NuTheme.tertiary] == [NuTheme.energy] here.
const _cyan = Color(0xFF22F0FF);
const _magenta = Color(0xFFFF2BD6);
const _gold = Color(0xFFFFD447);
const _textPrimary = Color(0xFFF4ECFF);
const _textMuted = Color(0xFFB9A6E0);
const _bgDark = Color(0xFF0B0420);
const _bgLight = Color(0xFF1A0638);

// Material 3 roles Neon Arcade has no widget consumer for yet (no
// `case NuThemeId.neonArcade:` branch reads them today) — derived from the
// theme's own cyan/magenta/gold palette, never copied from another theme's
// token sheet. Precision matters less here than for Teal Glow since nothing
// renders them; revisit if/when a widget actually needs one.
const _successGreen = Color(0xFF39FF88); // component-spec §3 Theme B "easy"
const _orange = Color(0xFFFFA22B); // component-spec §3 Theme B "medium"

// `info` + the `grad*`/`edge*` tokens `NuTheme` gained for Teal Glow's exact
// `design/canvas/nu.css` pass (`design/HANDOFF_teal_glow.md` step 1) have no
// Neon Arcade canvas of their own yet, so these are placeholders in the same
// spirit as `_successGreen`/`_orange` above: derived from this theme's own
// cyan/magenta/gold palette (never copied from Teal Glow's token sheet),
// revisit once Neon Arcade gets a canvas/handoff and a widget reads them.
const _info = Color(0xFF4AA7CC);
const _hardGold = Color(0xFFFFD447); // = _gold, named for the difficulty role
const _extremeMagenta = Color(0xFFFF2BD6); // = _magenta

class NeonArcadeTheme extends NuTheme {
  NeonArcadeTheme()
      : super(
          id: NuThemeId.neonArcade,
          name: 'Neon Arcade',
          background: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_bgLight, _bgDark],
          ),
          gradGlass: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _cyan.withValues(alpha: 0.13),
              _cyan.withValues(alpha: 0.05)
            ],
          ),
          primary: _cyan,
          onPrimary: _bgDark,
          primaryContainer: Color.lerp(_cyan, Colors.black, 0.6)!,
          onPrimaryContainer: Color.lerp(_cyan, Colors.white, 0.3)!,
          secondary: Color.lerp(_cyan, _magenta, 0.5)!,
          secondaryContainer:
              Color.lerp(_cyan, _magenta, 0.5)!.withValues(alpha: 0.4),
          tertiary: _magenta,
          tertiaryContainer: Color.lerp(_magenta, Colors.black, 0.6)!,
          onTertiaryContainer: Color.lerp(_magenta, Colors.white, 0.4)!,
          error: Color.lerp(_magenta, Colors.red, 0.4)!,
          surfaceDim: _bgDark,
          surface: Color.lerp(_bgDark, _bgLight, 0.5)!,
          surfaceBright: _bgLight,
          containerLow: Color.lerp(_bgDark, _bgLight, 0.25)!,
          container: Color.lerp(_bgDark, _bgLight, 0.5)!,
          containerHigh: Color.lerp(_bgDark, _bgLight, 0.75)!,
          onSurface: _textPrimary,
          onSurfaceVariant: _textMuted,
          energy: _magenta,
          gold: _gold,
          success: _successGreen,
          primaryBright: Color.lerp(_cyan, Colors.white, 0.3)!,
          muted: _textMuted,
          empty: _bgLight,
          track: _bgDark,
          vsHot: _orange,
          info: _info,
          infoContainer: Color.lerp(_info, Colors.black, 0.4)!,
          easy: _successGreen,
          medium: _orange,
          hard: _hardGold,
          extreme: _extremeMagenta,
          gradEasy: LinearGradient(
            colors: [
              Color.lerp(_successGreen, Colors.white, 0.3)!,
              _successGreen
            ],
          ),
          gradMedium: LinearGradient(
            colors: [Color.lerp(_orange, Colors.white, 0.3)!, _orange],
          ),
          gradHard: LinearGradient(
            colors: [Color.lerp(_hardGold, Colors.white, 0.3)!, _hardGold],
          ),
          gradExtreme: LinearGradient(
            colors: [
              Color.lerp(_extremeMagenta, Colors.white, 0.3)!,
              _extremeMagenta
            ],
          ),
          gradPrimary: LinearGradient(
            colors: [Color.lerp(_cyan, Colors.white, 0.3)!, _cyan],
          ),
          gradPrimaryPressed: LinearGradient(
            colors: [_cyan, Color.lerp(_cyan, Colors.black, 0.3)!],
          ),
          edgePrimary: Color.lerp(_cyan, Colors.black, 0.5)!,
          gradSecondary: LinearGradient(
            colors: [
              Color.lerp(_cyan, _magenta, 0.5)!.withValues(alpha: 0.9),
              Color.lerp(_cyan, _magenta, 0.5)!,
            ],
          ),
          edgeSecondary:
              Color.lerp(_cyan, _magenta, 0.5)!.withValues(alpha: 0.6),
          gradLink: LinearGradient(
            colors: [
              Color.lerp(_cyan, Colors.white, 0.1)!,
              Color.lerp(_cyan, Colors.black, 0.2)!,
            ],
          ),
          edgeLink: Color.lerp(_cyan, Colors.black, 0.5)!,
          gradKey: LinearGradient(
            colors: [Color.lerp(_cyan, Colors.white, 0.2)!, _cyan],
          ),
          gradKeyPressed: LinearGradient(
            colors: [_cyan, Color.lerp(_cyan, Colors.black, 0.2)!],
          ),
          gradKeyFn: LinearGradient(
            colors: [Color.lerp(_magenta, Colors.white, 0.2)!, _magenta],
          ),
          edgeKey: Color.lerp(_cyan, Colors.black, 0.5)!,
          gradSuccess: LinearGradient(
            colors: [
              Color.lerp(_successGreen, Colors.white, 0.2)!,
              _successGreen
            ],
          ),
          edgeSuccess: Color.lerp(_successGreen, Colors.black, 0.5)!,
          gradCombat: LinearGradient(
            colors: [Color.lerp(_magenta, Colors.white, 0.2)!, _magenta],
          ),
          edgeCombat: Color.lerp(_magenta, Colors.black, 0.5)!,
          glowPrimary: _cyan,
          // `NuRadar`'s shared `_buildShared` (Teal Glow + Cosmic) reads
          // these radar*/glowTertiary/glowGold fields directly — audit found
          // Neon Arcade fell through to their generic Teal-tinted defaults
          // (`nu_theme.dart`'s `??` fallbacks) since nothing here overrode
          // them. Recolored cyan/magenta to match rules §3 Theme B's "neon
          // radar arcs (cyan)" + magenta combat tone (no HTML registry cell
          // of its own — `NuRadar` is a decorative background flourish, not
          // the smaller cataloged C24 `NuScanIndicator`).
          glowTertiary: _magenta.withValues(alpha: 0.45),
          glowGold: _gold.withValues(alpha: 0.55),
          radarFillPrimary: _cyan.withValues(alpha: 0.2),
          radarRingPrimary: _cyan.withValues(alpha: 0.5),
          radarGlowPrimary: _cyan.withValues(alpha: 0.45),
          radarSweepPrimary: _cyan.withValues(alpha: 0.8),
          radarFillTertiary: _magenta.withValues(alpha: 0.2),
          radarRingTertiary: _magenta.withValues(alpha: 0.5),
          radarGlowTertiary: _magenta.withValues(alpha: 0.45),
          radarSweepTertiary: _magenta.withValues(alpha: 0.8),
          display: const TextStyle(
            fontFamily: 'Audiowide',
            fontSize: 72,
            height: 80 / 72,
            fontWeight: FontWeight.w400,
            color: _textPrimary,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
          h1: const TextStyle(
            fontFamily: 'Audiowide',
            fontSize: 28,
            height: 34 / 28,
            fontWeight: FontWeight.w400,
            color: _textPrimary,
          ),
          h2: const TextStyle(
            fontFamily: 'Audiowide',
            fontSize: 20,
            height: 26 / 20,
            fontWeight: FontWeight.w400,
            color: _textPrimary,
          ),
          body: const TextStyle(
            fontFamily: 'Exo 2',
            fontSize: 15,
            height: 22 / 15,
            fontWeight: FontWeight.w600,
            color: _textPrimary,
          ),
          label: const TextStyle(
            fontFamily: 'Exo 2',
            fontSize: 16,
            height: 20 / 16,
            fontWeight: FontWeight.w700,
            color: _textPrimary,
            letterSpacing: 1.5,
          ),
          caption: const TextStyle(
            fontFamily: 'Exo 2',
            fontSize: 14,
            height: 18 / 14,
            fontWeight: FontWeight.w600,
            color: _textMuted,
          ),
          radiusButton: 14,
          radiusCard: 14,
          radiusKey: 12,
          outlineWidth: 2,
          glowBlurMin: 12,
          glowBlurMax: 24,
        );
}

final NuTheme neonArcadeTheme = NeonArcadeTheme();

class NeonArcadeMotion extends NuMotion {
  const NeonArcadeMotion()
      : super(
          enter: const Duration(milliseconds: 500),
          press: const Duration(milliseconds: 90),
          release: const Duration(milliseconds: 200),
          numberIn: const Duration(milliseconds: 250),
          feedback: const Duration(milliseconds: 300),
          reward: const Duration(milliseconds: 800),
          ctaPulse: const Duration(milliseconds: 1600),
          ambient: const Duration(seconds: 2),
          enterCurve: Curves.easeOut,
          numberCurve: Curves.easeOut,
        );
}

final NuMotion neonArcadeMotion = NeonArcadeMotion();
