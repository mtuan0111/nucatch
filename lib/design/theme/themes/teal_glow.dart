import 'package:flutter/material.dart';

import '../nu_motion.dart';
import '../nu_theme.dart';
import '../nu_theme_id.dart';

/// Theme A — Teal Glow, "glossy candy energy"
/// (`design/nucatch-design-consistency-rules.md` §3 Theme A + §3b Theme A;
/// fonts from `design/nucatch-component-spec.md` §3 Theme A).
const _mint = Color(0xFF4DF8A9);
const _lime = Color(0xFFC6FF3D);
const _gold = Color(0xFFFFC83D);
const _pink = Color(0xFFFA5B93);
// `design/refs/html/teal_registry.html` `:root{--on-surface:#EFFFF8}` — a
// hair off pure white (nu.css's own `--md-sys-color-on-surface` is
// `#FFFFFF`; the registry built for this audit resolves it slightly
// mint-tinted instead). The registry is this pass's authoritative visual
// reference, so this follows it exactly rather than nu.css.
const _textPrimary = Color(0xFFEFFFF8);
const _textMuted = Color(0xFF9CC7BC);

// Material 3 roles + nu-extensions, transcribed verbatim from
// `design/canvas/nu.css` :root (`design/HANDOFF_teal_glow.md` step 1 —
// the design canvas's own exported token sheet, not an AI-generated image).
// This superseded an earlier approximate pass read off a live artifact
// Code panel; several roles (`primary`, `primaryContainer`, `secondary`,
// `tertiary`, `error`, `surfaceDim`, `onSurface`, `empty`) were corrected
// here to match `nu.css` exactly — e.g. `primary` had been set to
// `--nu-color-digit` (`#3DF5A8`) rather than the real
// `--md-sys-color-primary` (`#4DF8A9`).
const _onPrimary = Color(0xFF05302A);
const _primaryContainer = Color(0xFF1A5541);
const _onPrimaryContainer = Color(0xFF9FEAD0);
const _secondary = Color(0xFF248A8E);
const _secondaryContainer = Color(0xFF1F6468);
const _tertiaryContainer = Color(0xFF461326);
const _onTertiaryContainer = Color(0xFFFF8FB4);
const _error = Color(0xFFFF6B4A);
const _surfaceDim = Color(0xFF011111);
const _surface = Color(0xFF062A2A);
const _surfaceBright = Color(0xFF0C4A42);
const _containerLow = Color(0xFF0D2E30);
const _container = Color(0xFF0F3A3B);
const _containerHigh = Color(0xFF1E3A3C);
const _onSurfaceVariant = Color(0xFFC9E6DE);
const _success = Color(0xFF4BC257);
const _primaryBright = Color(0xFF5FE8B5);
const _empty = Color(0xFF1F3B3E);
const _track = Color(0xFF123537);
const _vsHot = Color(0xFFF0601E);

// New in this pass — `design/canvas/nu.css` :root values this theme had no
// slot for before (handoff step 1 "Fields NuTheme is missing today").
const _info = Color(0xFF4A77CC);
// `design/HANDOFF_teal_glow.md` step 3 — found while matching NuChip exactly.
const _infoContainer = Color(0xFF2D4A74);
const _easy = Color(0xFF90F358);
const _medium = Color(0xFF40E5D7);
const _hard = Color(0xFFEDB23E);
const _extreme = Color(0xFFFA5B93);
const _edgePrimary = Color(0xFF1A9775);
const _edgeSecondary = Color(0xFF164756);
const _edgeLink = Color(0xFF123E42);
const _edgeKey = Color(0xFF0E4A3E);
const _edgeSuccess = Color(0xFF0D4008);
const _edgeCombat = Color(0xFF8A1240);
// `design/HANDOFF_teal_glow.md` step 2 — found while matching
// NuPrimaryButton/NuKey exactly: nu.css bakes this glow color into
// `--nu-elev-primary`/`--nu-elev-key-pressed` as a literal, not as an alias
// of `--md-sys-color-primary`.
const _glowPrimary = Color(0xFF3DF5A8);

// 3-stop candy gradients (`--nu-grad-*`), top→bottom (CSS `180deg`).
const _gradPrimary = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF8BFFC9), Color(0xFF64F8AE), Color(0xFF43E79E)],
  stops: [0, 0.4, 1],
);
const _gradPrimaryPressed = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF3FC98C), Color(0xFF2BA977)],
);
const _gradSecondary = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF34A2A7), Color(0xFF248A8E), Color(0xFF226D73)],
  stops: [0, 0.45, 1],
);
const _gradLink = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF3A9AA0), Color(0xFF2C858C), Color(0xFF1F6468)],
  stops: [0, 0.45, 1],
);
const _gradKey = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF4FA290), Color(0xFF429083), Color(0xFF227F6D)],
  stops: [0, 0.35, 1],
);
const _gradKeyPressed = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF6BC2A6), Color(0xFF509B86)],
);
const _gradKeyFn = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF4C9C8C), Color(0xFF3B8676)],
);
// `design/refs/html/teal_registry.html` `.key.k-submit{background:
// linear-gradient(180deg,#C6FF3D,#7FD61A)}` — lime, matching
// `design/nucatch-component-spec.md` §3 Theme A C16 ("Submit key lime
// #C6FF3D→#7FD61A"). nu.css's own `--nu-grad-success` is a green 3-stop
// recipe instead; the registry (this pass's authoritative reference) and
// the written spec agree with each other over nu.css here.
const _gradSuccess = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFC6FF3D), Color(0xFF7FD61A)],
);
// `design/refs/html/teal_registry.html` `.choice-card.c-combat{background:
// linear-gradient(135deg,#FF7AA8,#C81E5B)}` — a 2-stop diagonal gradient;
// nu.css's `--nu-grad-combat` is a 3-stop 180deg recipe with different
// colors instead (same registry-over-nu.css precedent as `_gradSuccess`).
const _gradCombat = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFFF7AA8), Color(0xFFC81E5B)],
);
const _gradEasy = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFB5FF85), Color(0xFF90F358), Color(0xFF6CD236)],
  stops: [0, 0.5, 1],
);
const _gradMedium = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF7AF5EA), Color(0xFF40E5D7), Color(0xFF22BFB2)],
  stops: [0, 0.5, 1],
);
const _gradHard = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFFFCF6E), Color(0xFFEDB23E), Color(0xFFCF8E1E)],
  stops: [0, 0.5, 1],
);
const _gradExtreme = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFFF8DB5), Color(0xFFFA5B93), Color(0xFFD93A73)],
  stops: [0, 0.5, 1],
);
// `--nu-grad-glass` — handoff step 5, found while matching NuGlassPanel.
const _gradGlass = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0x21FFFFFF), Color(0x0DFFFFFF)],
);

class TealGlowTheme extends NuTheme {
  const TealGlowTheme()
      : super(
          id: NuThemeId.tealGlow,
          name: 'Teal Glow',
          background: const RadialGradient(
            center: Alignment.topCenter,
            radius: 1.2,
            colors: [Color(0xFF0C4A42), Color(0xFF062A2A), Color(0xFF031B1C)],
          ),
          gradGlass: _gradGlass,
          primary: _mint,
          onPrimary: _onPrimary,
          primaryContainer: _primaryContainer,
          onPrimaryContainer: _onPrimaryContainer,
          secondary: _secondary,
          secondaryContainer: _secondaryContainer,
          tertiary: _pink,
          tertiaryContainer: _tertiaryContainer,
          onTertiaryContainer: _onTertiaryContainer,
          error: _error,
          surfaceDim: _surfaceDim,
          surface: _surface,
          surfaceBright: _surfaceBright,
          containerLow: _containerLow,
          container: _container,
          containerHigh: _containerHigh,
          onSurface: _textPrimary,
          onSurfaceVariant: _onSurfaceVariant,
          energy: _lime,
          gold: _gold,
          success: _success,
          primaryBright: _primaryBright,
          muted: _textMuted,
          empty: _empty,
          track: _track,
          vsHot: _vsHot,
          info: _info,
          infoContainer: _infoContainer,
          easy: _easy,
          medium: _medium,
          hard: _hard,
          extreme: _extreme,
          gradEasy: _gradEasy,
          gradMedium: _gradMedium,
          gradHard: _gradHard,
          gradExtreme: _gradExtreme,
          gradPrimary: _gradPrimary,
          gradPrimaryPressed: _gradPrimaryPressed,
          edgePrimary: _edgePrimary,
          gradSecondary: _gradSecondary,
          edgeSecondary: _edgeSecondary,
          gradLink: _gradLink,
          edgeLink: _edgeLink,
          gradKey: _gradKey,
          gradKeyPressed: _gradKeyPressed,
          gradKeyFn: _gradKeyFn,
          edgeKey: _edgeKey,
          gradSuccess: _gradSuccess,
          edgeSuccess: _edgeSuccess,
          gradCombat: _gradCombat,
          edgeCombat: _edgeCombat,
          glowPrimary: _glowPrimary,
          display: const TextStyle(
            fontFamily: 'Baloo 2',
            fontSize: 72,
            height: 80 / 72,
            fontWeight: FontWeight.w800,
            color: _textPrimary,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
          h1: const TextStyle(
            fontFamily: 'Baloo 2',
            fontSize: 28,
            height: 34 / 28,
            fontWeight: FontWeight.w800,
            color: _textPrimary,
          ),
          h2: const TextStyle(
            fontFamily: 'Baloo 2',
            fontSize: 20,
            height: 26 / 20,
            fontWeight: FontWeight.w800,
            color: _textPrimary,
          ),
          body: const TextStyle(
            fontFamily: 'Nunito',
            fontSize: 15,
            height: 22 / 15,
            fontWeight: FontWeight.w700,
            color: _textPrimary,
          ),
          label: const TextStyle(
            fontFamily: 'Nunito',
            fontSize: 16,
            height: 20 / 16,
            fontWeight: FontWeight.w800,
            color: _textPrimary,
            letterSpacing: 1,
          ),
          caption: const TextStyle(
            fontFamily: 'Nunito',
            fontSize: 14,
            height: 18 / 14,
            fontWeight: FontWeight.w700,
            color: _textMuted,
          ),
          radiusButton: 24,
          radiusCard: 28,
          radiusKey: 22,
          edgeShadowDepth: 8,
          innerHighlightOpacity: 0.35,
        );
}

final NuTheme tealGlowTheme = TealGlowTheme();

class TealGlowMotion extends NuMotion {
  const TealGlowMotion()
      : super(
          enter: const Duration(milliseconds: 450),
          press: const Duration(milliseconds: 80),
          release: const Duration(milliseconds: 120),
          numberIn: const Duration(milliseconds: 400),
          feedback: const Duration(milliseconds: 450),
          reward: const Duration(milliseconds: 600),
          ctaPulse: const Duration(milliseconds: 2000),
          ambient: const Duration(seconds: 14),
          enterCurve: Curves.easeOutBack,
          numberCurve: Curves.elasticOut,
          ambientParticles: 24,
        );
}

final NuMotion tealGlowMotion = TealGlowMotion();
