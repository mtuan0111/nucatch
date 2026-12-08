import 'package:flutter/material.dart';

import '../nu_motion.dart';
import '../nu_theme.dart';
import '../nu_theme_id.dart';

/// Theme D — Cosmic, "calm gravity"
/// (`design/nucatch-design-consistency-rules.md` §3 Theme D + §3b Theme D;
/// fonts from `design/nucatch-component-spec.md` §3 Theme D).
const _auroraTealth = Color(0xFF00D4D4);
const _violet = Color(0xFF9D4EDD);
const _softGold = Color(0xFFFFD60A);
const _textPrimary = Color(0xFFFFFFFF);
const _textMuted = Color(0xFFB0B0B0);

// Cosmic theme palette — deep space galaxy with aurora accents. The
// background gradient's own stops (bg-0/bg-1/bg-2) are inlined as literals
// directly on `background:` below — not these two — because the registry
// HTML's `.device-frame` recipe needs exact hex values, and no other field
// in this file uses the deep-navy/indigo shades standalone.
const _onAurora = Color(0xFF05201F);
const _auroraContainer = Color(0xFF1A4D47);
const _onAuroraContainer = Color(0xFF9FD9D5);
const _violetSecondary = Color(0xFF6B5B8E);
const _violetContainer = Color(0xFF3D2E5C);
const _onVioletContainer = Color(0xFFD4B5FF);
// Component board C18 ("Wrong" answer state) samples a true coral-red, not
// the pink/magenta this used to be — sampled ~(205,95,100) off the board.
const _error = Color(0xFFD9636B);
const _surfaceDim = Color(0xFF0A0817);
const _surface = Color(0xFF16213E);
const _surfaceBright = Color(0xFF1A1835);
const _containerLow = Color(0xFF0D1A28);
const _container = Color(0xFF141D33);
const _containerHigh = Color(0xFF1F2A3F);
const _onSurfaceVariant = Color(0xFFC9D4E8);
const _success = Color(0xFF5FB891);
const _auroraBright = Color(0xFF6FFFF2);
const _empty = Color(0xFF1B2540);
const _track = Color(0xFF0F1F3C);
const _vsHot = Color(0xFFE8A045);

const _info = Color(0xFF6A9FE8);
const _infoContainer = Color(0xFF2D4A74);
const _easy = Color(0xFF15D4B8);
const _medium = Color(0xFF00D4D4);
const _hard = Color(0xFFFF7043);
const _extreme = Color(0xFFB24BF3);
const _edgeAurora = Color(0xFF1A8B80);
const _edgeViolet = Color(0xFF4B3B6F);
const _edgeLink = Color(0xFF2D3B5C);
const _edgeKey = Color(0xFF0E3A42);
const _edgeSuccess = Color(0xFF0D4A1B);
const _edgeCombat = Color(0xFF7B2D5C);

// Frosted glass gradient (white with low alpha, top to bottom)
const _gradGlass = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0x1AFFFFFF), Color(0x05FFFFFF)],
);

// Difficulty & role gradients
const _gradPrimary = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF50ECEC), Color(0xFF00D4D4), Color(0xFF00A8A8)],
  stops: [0, 0.4, 1],
);
const _gradPrimaryPressed = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF008080), Color(0xFF006060)],
);
const _gradSecondary = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFB070FF), Color(0xFF9D4EDD), Color(0xFF7030B0)],
  stops: [0, 0.45, 1],
);
const _gradLink = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF5F6BA8), Color(0xFF475B92), Color(0xFF354B7C)],
  stops: [0, 0.45, 1],
);
const _gradKey = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF50E8E8), Color(0xFF00D4D4), Color(0xFF009090)],
  stops: [0, 0.35, 1],
);
const _gradKeyPressed = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF30D8D8), Color(0xFF00C0C0)],
);
const _gradKeyFn = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF50E0E0), Color(0xFF009080)],
);
const _gradSuccess = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF7FF5C8), Color(0xFF5FB891), Color(0xFF3F9070)],
  stops: [0, 0.4, 1],
);
const _gradCombat = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFD070FF), Color(0xFFB24BF3), Color(0xFF8020D0)],
  stops: [0, 0.45, 1],
);
const _gradEasy = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF50E8D8), Color(0xFF15D4B8), Color(0xFF00A088)],
  stops: [0, 0.5, 1],
);
const _gradMedium = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF50ECEC), Color(0xFF00D4D4), Color(0xFF00A8A8)],
  stops: [0, 0.5, 1],
);
const _gradHard = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFFF9966), Color(0xFFFF7043), Color(0xFFFF4020)],
  stops: [0, 0.5, 1],
);
const _gradExtreme = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFD070FF), Color(0xFFB24BF3), Color(0xFF8020D0)],
  stops: [0, 0.5, 1],
);

class CosmicTheme extends NuTheme {
  const CosmicTheme()
      : super(
          id: NuThemeId.cosmic,
          name: 'Cosmic',
          // `cosmic_registry.html`/`cosmic_screens_*.html` `.device-frame`
          // (the screen-content reference, not the page chrome): CSS
          // `linear-gradient(160deg, var(--bg-0) 0%, var(--bg-1) 45%,
          // var(--bg-2) 100%)` — 3 stops, no return to bg-0. Begin/end are
          // the unit-circle point for 160deg (CSS angle convention: 0deg
          // = up, clockwise; dir = (sin160, -cos160) = (0.342, 0.9397)).
          background: const LinearGradient(
            begin: Alignment(-0.342, -0.9397),
            end: Alignment(0.342, 0.9397),
            colors: [
              Color(0xFF0F1729),
              Color(0xFF1B1550),
              Color(0xFF2B1560),
            ],
            stops: [0, 0.45, 1],
          ),
          gradGlass: _gradGlass,
          primary: _auroraTealth,
          onPrimary: _onAurora,
          primaryContainer: _auroraContainer,
          onPrimaryContainer: _onAuroraContainer,
          secondary: _violetSecondary,
          secondaryContainer: _violetContainer,
          tertiary: _violet,
          tertiaryContainer: _violetContainer,
          onTertiaryContainer: _onVioletContainer,
          error: _error,
          surfaceDim: _surfaceDim,
          surface: _surface,
          surfaceBright: _surfaceBright,
          containerLow: _containerLow,
          container: _container,
          containerHigh: _containerHigh,
          onSurface: _textPrimary,
          onSurfaceVariant: _onSurfaceVariant,
          energy: _violet,
          gold: _softGold,
          success: _success,
          primaryBright: _auroraBright,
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
          edgePrimary: _edgeAurora,
          gradSecondary: _gradSecondary,
          edgeSecondary: _edgeViolet,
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
          glowPrimary: _auroraTealth,
          glowTertiary: _violet,
          glowGold: _softGold,
          outline: const Color(0x47FFFFFF),
          outlineVariant: const Color(0x24FFFFFF),
          shadowElevation: const Color(0x59000000),
          radarFillPrimary: const Color(0x4F5FB0A5),
          radarRingPrimary: const Color(0x736FFFEA),
          radarGlowPrimary: const Color(0x5F50D8B0),
          radarSweepPrimary: const Color(0x8C78FFC8),
          radarFillTertiary: const Color(0x339B7BFF),
          radarRingTertiary: const Color(0x619B7BFF),
          radarGlowTertiary: const Color(0x4D9B7BFF),
          radarSweepTertiary: const Color(0x739B7BFF),
          display: const TextStyle(
            fontFamily: 'Lexend',
            fontSize: 72,
            height: 80 / 72,
            fontWeight: FontWeight.w600,
            color: _textPrimary,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
          h1: const TextStyle(
            fontFamily: 'Lexend',
            fontSize: 28,
            height: 34 / 28,
            fontWeight: FontWeight.w600,
            color: _textPrimary,
          ),
          h2: const TextStyle(
            fontFamily: 'Lexend',
            fontSize: 20,
            height: 26 / 20,
            fontWeight: FontWeight.w600,
            color: _textPrimary,
          ),
          body: const TextStyle(
            fontFamily: 'Lexend',
            fontSize: 15,
            height: 22 / 15,
            fontWeight: FontWeight.w400,
            color: _textPrimary,
          ),
          label: const TextStyle(
            fontFamily: 'Lexend',
            fontSize: 16,
            height: 20 / 16,
            fontWeight: FontWeight.w500,
            color: _textPrimary,
            letterSpacing: 0.3,
          ),
          caption: const TextStyle(
            fontFamily: 'Lexend',
            fontSize: 14,
            height: 18 / 14,
            fontWeight: FontWeight.w400,
            color: _textMuted,
          ),
          labelUppercase: false,
          radiusButton: 999,
          radiusCard: 24,
          radiusKey: 18,
          edgeShadowDepth: 0,
          innerHighlightOpacity: 0,
          outlineWidth: 1.5,
          glowBlurMin: 8,
          glowBlurMax: 16,
        );
}

final NuTheme cosmicTheme = CosmicTheme();

class CosmicMotion extends NuMotion {
  const CosmicMotion()
      : super(
          enter: const Duration(milliseconds: 600),
          press: const Duration(milliseconds: 120),
          release: const Duration(milliseconds: 180),
          numberIn: const Duration(milliseconds: 400),
          feedback: const Duration(milliseconds: 600),
          reward: const Duration(milliseconds: 900),
          ctaPulse: const Duration(milliseconds: 6000),
          ambient: const Duration(seconds: 20),
          enterCurve: Curves.easeOutCubic,
          numberCurve: Curves.easeOutCubic,
          ambientParticles: 16,
        );
}

final NuMotion cosmicMotion = CosmicMotion();
