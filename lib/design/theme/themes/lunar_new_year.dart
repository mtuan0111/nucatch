import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../nu_motion.dart';
import '../nu_theme.dart';
import '../nu_theme_id.dart';

/// Seasonal theme — Lunar New Year (Tết), "red & gold, auspicious glow".
/// Reference: `design/refs/tet_board.png` (component board) +
/// `design/refs/tet_screens_*.png` (full screen mockups). Deep red/maroon
/// surfaces, warm gold primary accents with a soft auspicious glow
/// (replacing Teal Glow's mint glow), small blossom-pink tertiary accents.
/// Structurally this theme shares Teal Glow's "glossy 3D edge + idle glow"
/// recipe (same pill buttons, rounded-square keys, circular countdown
/// ring in the reference mocks) — every `Nu*` widget bridges to its
/// existing token-driven Teal Glow build method here, recolored entirely
/// through these tokens; only a handful of widgets needed a genuinely new
/// case body (lantern/coin background motif, blossom corner/divider
/// accents, and the two widgets with teal-literal file-scope constants —
/// see each widget's own `_buildLunarNewYear` doc comment).
const _gold = Color(0xFFF5C44D);
const _blossomPink = Color(0xFFFF8FAE);
const _textPrimary = Color(0xFFFFF3DD);
const _textMuted = Color(0xFFB98C72);

const _onPrimary = Color(0xFF4A0F10);
const _primaryContainer = Color(0xFF5C1A1F);
const _onPrimaryContainer = Color(0xFFF5D48A);
const _secondary = Color(0xFF8A2432);
const _secondaryContainer = Color(0xFF6B1620);
const _tertiaryContainer = Color(0xFF4A1620);
const _onTertiaryContainer = Color(0xFFFFB8CB);
const _error = Color(0xFFFF6B4A);
const _surfaceDim = Color(0xFF140507);
const _surface = Color(0xFF2A0B10);
const _surfaceBright = Color(0xFF4A141C);
const _containerLow = Color(0xFF220910);
const _container = Color(0xFF341017);
const _containerHigh = Color(0xFF451620);
const _onSurfaceVariant = Color(0xFFE8C9A8);
const _success = Color(0xFF8FCB4E);
const _primaryBright = Color(0xFFFFDB8A);
const _empty = Color(0xFF3A1218);
const _track = Color(0xFF2A0C12);
const _vsHot = Color(0xFFFF5B3D);

const _info = Color(0xFF6FA0D8);
const _infoContainer = Color(0xFF2D4A74);
const _easy = Color(0xFFD9D96B);
const _medium = Color(0xFFF0B429);
const _hard = Color(0xFFF2772D);
const _extreme = Color(0xFFE63950);
const _edgePrimary = Color(0xFFA97418);
const _edgeSecondary = Color(0xFF4A0F18);
const _edgeLink = Color(0xFF330A10);
const _edgeKey = Color(0xFF4A0F18);
const _edgeSuccess = Color(0xFF466B1F);
const _edgeCombat = Color(0xFF7A1020);
// `--nu-elev-primary`/`--nu-elev-key-pressed` equivalent for this theme —
// the literal "auspicious gold glow" accent on primary buttons/keys/the
// countdown ring, replacing Teal Glow's mint glow
// (`design/refs/tet_board.png` C05/C16/C17).
const _glowPrimary = Color(0xFFFFD35C);

const _gradPrimary = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFFFE9A8), Color(0xFFF5C44D), Color(0xFFD89B2C)],
  stops: [0, 0.4, 1],
);
const _gradPrimaryPressed = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFD89B2C), Color(0xFFA97418)],
);
const _gradSecondary = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFA5323F), Color(0xFF8A2432), Color(0xFF6B1620)],
  stops: [0, 0.45, 1],
);
const _gradLink = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF8A2432), Color(0xFF6B1620), Color(0xFF4A0F18)],
  stops: [0, 0.45, 1],
);
const _gradKey = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFC25A63), Color(0xFF96303B), Color(0xFF6B1620)],
  stops: [0, 0.35, 1],
);
const _gradKeyPressed = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFA5323F), Color(0xFF7A1E28)],
);
const _gradKeyFn = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF8A4A3D), Color(0xFF6B3326)],
);
const _gradSuccess = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFBEEA8B), Color(0xFF8FCB4E), Color(0xFF679B2E)],
  stops: [0, 0.4, 1],
);
const _gradCombat = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFFF7A54), Color(0xFFC81E3A)],
);
const _gradEasy = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFECEB9E), Color(0xFFD9D96B), Color(0xFFB7B746)],
  stops: [0, 0.5, 1],
);
const _gradMedium = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFFFE08A), Color(0xFFF0B429), Color(0xFFC98E1A)],
  stops: [0, 0.5, 1],
);
const _gradHard = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFFFAD72), Color(0xFFF2772D), Color(0xFFCC591B)],
  stops: [0, 0.5, 1],
);
const _gradExtreme = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFFF7A96), Color(0xFFE63950), Color(0xFFB81F38)],
  stops: [0, 0.5, 1],
);
const _gradGlass = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0x21FFFFFF), Color(0x0DFFFFFF)],
);

class LunarNewYearTheme extends NuTheme {
  const LunarNewYearTheme()
      : super(
          id: NuThemeId.lunarNewYear,
          name: 'Lunar New Year',
          // `design/refs/tet_board.png` C01 + `tet_screens_ipad13_en.png`:
          // a deep red radial glow fading to near-black at the edges — the
          // same radial recipe Teal Glow uses, recolored red/maroon.
          background: const RadialGradient(
            center: Alignment.topCenter,
            radius: 1.2,
            colors: [Color(0xFF6B1620), Color(0xFF2A0B10), Color(0xFF130406)],
          ),
          gradGlass: _gradGlass,
          primary: _gold,
          onPrimary: _onPrimary,
          primaryContainer: _primaryContainer,
          onPrimaryContainer: _onPrimaryContainer,
          secondary: _secondary,
          secondaryContainer: _secondaryContainer,
          tertiary: _blossomPink,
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
          energy: const Color(0xFFFF7A3D),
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
          glowTertiary: const Color(0x73FF8FAE),
          glowGold: const Color(0x8CFFD35C),
          outline: const Color(0x47F5C44D),
          outlineVariant: const Color(0x24F5C44D),
          // `NuRadar`'s background flourish (combat room-code screens) —
          // gold tone for `primary`, blossom-pink tone for `tertiary`,
          // matching the glow/accent palette above (`nu_radar.dart`'s
          // shared Teal-Glow build reads these fields directly).
          radarFillPrimary: const Color(0x59D89B2C),
          radarRingPrimary: const Color(0x73F5C44D),
          radarGlowPrimary: const Color(0x59FFD35C),
          radarSweepPrimary: const Color(0x8CFFE9A8),
          radarFillTertiary: const Color(0x33FF8FAE),
          radarRingTertiary: const Color(0x61FF8FAE),
          radarGlowTertiary: const Color(0x4DFF8FAE),
          radarSweepTertiary: const Color(0x73FF8FAE),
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

final NuTheme lunarNewYearTheme = LunarNewYearTheme();

class LunarNewYearMotion extends NuMotion {
  const LunarNewYearMotion()
      : super(
          enter: const Duration(milliseconds: 450),
          press: const Duration(milliseconds: 80),
          release: const Duration(milliseconds: 120),
          numberIn: const Duration(milliseconds: 400),
          feedback: const Duration(milliseconds: 450),
          reward: const Duration(milliseconds: 600),
          ctaPulse: const Duration(milliseconds: 2000),
          ambient: const Duration(seconds: 16),
          enterCurve: Curves.easeOutBack,
          numberCurve: Curves.elasticOut,
          ambientParticles: 20,
        );
}

final NuMotion lunarNewYearMotion = LunarNewYearMotion();

/// Shared helper (same convention as `retro_pixel.dart`'s `PixelChrome` /
/// `holo_hud.dart`'s `holoChamfer`) — a tiny 5-petal apricot/peach-blossom
/// sprig glyph, used as a small decorative accent on divider lines and
/// card corners (`design/refs/tet_board.png`'s blossom motif).
class BlossomSprigPainter extends CustomPainter {
  final Color petalColor;
  final Color centerColor;

  const BlossomSprigPainter({
    required this.petalColor,
    required this.centerColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final petalRadius = size.shortestSide * 0.42;
    final petalPaint = Paint()..color = petalColor.withValues(alpha: 0.75);
    for (var i = 0; i < 5; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / 5;
      final petalCenter = center +
          Offset(math.cos(angle), math.sin(angle)) * petalRadius * 0.55;
      canvas.drawCircle(petalCenter, petalRadius * 0.5, petalPaint);
    }
    canvas.drawCircle(
      center,
      petalRadius * 0.32,
      Paint()..color = centerColor,
    );
  }

  @override
  bool shouldRepaint(covariant BlossomSprigPainter oldDelegate) =>
      oldDelegate.petalColor != petalColor ||
      oldDelegate.centerColor != centerColor;
}
