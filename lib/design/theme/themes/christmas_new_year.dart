import 'package:flutter/material.dart';

import '../nu_motion.dart';
import '../nu_theme.dart';
import '../nu_theme_id.dart';

/// Seasonal theme — Christmas & New Year, "pine, cranberry & gold glow"
/// (`.plans/seasonal-holiday-themes/PLAN.md`). Built against the approved
/// reference images `design/refs/xmas_board.png` +
/// `design/refs/xmas_screens_{phone,tablet10,ipad13,iphone69}_en.png`:
/// deep pine green + cranberry red over a dark UI base, warm gold/amber glow
/// on primary buttons and the countdown ring (replacing Teal Glow's mint
/// glow), soft warm string-light bokeh in the background, small holly-leaf/
/// pine-sprig accents at the screen's top corners. Explicitly "styled on top
/// of Teal Glow's layout" per the plan — same glossy-3D-edge shape language
/// (radii, edge-shadow recipe, Baloo 2 / Nunito type) as `teal_glow.dart`,
/// just recolored.
const _gold = Color(0xFFF2B544);
const _onGold = Color(0xFF3B1710);
const _goldBright = Color(0xFFFFE08A);
const _champagneGold = Color(0xFFFFD873);
const _cranberry = Color(0xFFA13347);
const _crimson = Color(0xFFE2435B);
const _textPrimary = Color(0xFFFFF4E3);
const _textMuted = Color(0xFFC9BBA8);

const _primaryContainer = Color(0xFF4A3213);
const _onPrimaryContainer = Color(0xFFFFDE99);
const _secondaryContainer = Color(0xFF5C1526);
const _tertiaryContainer = Color(0xFF4A1620);
const _onTertiaryContainer = Color(0xFFFFC2CF);
const _error = Color(0xFFFF5C4D);
const _surfaceDim = Color(0xFF081A12);
const _surface = Color(0xFF10301F);
const _surfaceBright = Color(0xFF184028);
const _containerLow = Color(0xFF0D2419);
const _container = Color(0xFF15351F);
const _containerHigh = Color(0xFF1E4529);
const _onSurfaceVariant = Color(0xFFD8C9A8);
const _success = Color(0xFF5CB85C);
const _energy = Color(0xFFFFE066);
const _empty = Color(0xFF1C3526);
const _track = Color(0xFF12281B);
const _vsHot = Color(0xFFE8601E);
const _info = Color(0xFF6FA8DC);
const _infoContainer = Color(0xFF24415C);

const _easy = Color(0xFF6FCB6F);
const _medium = Color(0xFFF2C94C);
const _hard = Color(0xFFE8833D);
const _extreme = Color(0xFFE2435B);

const _edgePrimary = Color(0xFFB9791A);
const _edgeSecondary = Color(0xFF6B1B2C);
const _edgeLink = Color(0xFF551D29);
const _edgeKey = Color(0xFF0F2A1B);
const _edgeSuccess = Color(0xFF245C2C);
const _edgeCombat = Color(0xFF6B1030);

/// `--nu-elev-primary`'s own glow literal, Teal Glow's analogous mint
/// (`#3DF5A8`) replaced one-for-one with a warm amber (the countdown
/// ring/CTA glow the reference images show) — same "distinct from
/// `primary`" convention `teal_glow.dart` documents for this field.
const _glowPrimary = Color(0xFFFFCB5C);
const _glowTertiary = Color(0x73FF6F91);
const _glowGold = Color(0x8CFFD873);

// 3-stop candy gradients, top->bottom — same stop shape as Teal Glow's
// `_gradPrimary`/`_gradSecondary`/etc., recolored.
const _gradPrimary = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFFFE28A), Color(0xFFF5C04A), Color(0xFFD9972A)],
  stops: [0, 0.4, 1],
);
const _gradPrimaryPressed = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFD9972A), Color(0xFFB97A1A)],
);
const _gradSecondary = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFD1495F), Color(0xFFA33349), Color(0xFF7E2638)],
  stops: [0, 0.45, 1],
);
const _gradLink = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFB93E52), Color(0xFF922F40), Color(0xFF6E2432)],
  stops: [0, 0.45, 1],
);
const _gradKey = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF2B5B3E), Color(0xFF1D4830), Color(0xFF123622)],
  stops: [0, 0.35, 1],
);
const _gradKeyPressed = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF376E4C), Color(0xFF224A32)],
);
const _gradKeyFn = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF2E5B45), Color(0xFF1F4433)],
);
const _gradSuccess = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF8CE28B), Color(0xFF5CB85C), Color(0xFF3C8F42)],
);
const _gradCombat = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFEB5C73), Color(0xFFC23A55), Color(0xFF8E2238)],
);
const _gradEasy = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFA8E6A1), Color(0xFF6FCB6F), Color(0xFF4E9F50)],
  stops: [0, 0.5, 1],
);
const _gradMedium = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFFFE493), Color(0xFFF2C94C), Color(0xFFD1A52C)],
  stops: [0, 0.5, 1],
);
const _gradHard = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFFFB37A), Color(0xFFE8833D), Color(0xFFC4661F)],
  stops: [0, 0.5, 1],
);
const _gradExtreme = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFF28098), Color(0xFFE2435B), Color(0xFFB92C44)],
  stops: [0, 0.5, 1],
);
// Generic translucent glass wash — same neutral white recipe every theme
// uses for `.nu-glass` panels (teal_glow.dart's `_gradGlass`); nothing
// about it is hue-specific.
const _gradGlass = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0x21FFFFFF), Color(0x0DFFFFFF)],
);

class ChristmasNewYearTheme extends NuTheme {
  const ChristmasNewYearTheme()
      : super(
          id: NuThemeId.christmasNewYear,
          name: 'Christmas & New Year',
          // Top-to-bottom pine green -> cranberry red, mirroring every
          // reference screen's green-top/red-bottom wash
          // (`design/refs/xmas_screens_phone_en.png`).
          background: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1B4D34), Color(0xFF0E2B1F), Color(0xFF5C1526)],
            stops: [0, 0.55, 1],
          ),
          gradGlass: _gradGlass,
          primary: _gold,
          onPrimary: _onGold,
          primaryContainer: _primaryContainer,
          onPrimaryContainer: _onPrimaryContainer,
          secondary: _cranberry,
          secondaryContainer: _secondaryContainer,
          tertiary: _crimson,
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
          energy: _energy,
          gold: _champagneGold,
          success: _success,
          primaryBright: _goldBright,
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
          glowTertiary: _glowTertiary,
          glowGold: _glowGold,
          // Radar tones (NuRadar's background flourish): pine-green primary
          // tone, cranberry tertiary tone — same low-alpha recipe shape as
          // Teal Glow's own defaults, just recolored off this theme's
          // primary/tertiary instead of mint/pink.
          radarFillPrimary: const Color(0x59B9941F),
          radarRingPrimary: const Color(0x73F2B544),
          radarGlowPrimary: const Color(0x59F2B544),
          radarSweepPrimary: const Color(0x8CFFD873),
          radarFillTertiary: const Color(0x33E2435B),
          radarRingTertiary: const Color(0x61E2435B),
          radarGlowTertiary: const Color(0x4DE2435B),
          radarSweepTertiary: const Color(0x73E2435B),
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

final NuTheme christmasNewYearTheme = ChristmasNewYearTheme();

class ChristmasNewYearMotion extends NuMotion {
  const ChristmasNewYearMotion()
      : super(
          enter: const Duration(milliseconds: 450),
          press: const Duration(milliseconds: 80),
          release: const Duration(milliseconds: 120),
          numberIn: const Duration(milliseconds: 400),
          feedback: const Duration(milliseconds: 450),
          reward: const Duration(milliseconds: 600),
          ctaPulse: const Duration(milliseconds: 2000),
          // String-light bokeh drift loop (background).
          ambient: const Duration(seconds: 16),
          enterCurve: Curves.easeOutBack,
          numberCurve: Curves.elasticOut,
          ambientParticles: 20,
        );
}

final NuMotion christmasNewYearMotion = ChristmasNewYearMotion();
