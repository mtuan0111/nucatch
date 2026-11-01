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
/// "magenta neon frames"), so [NuTheme.danger] == [NuTheme.accent] here.
const _cyan = Color(0xFF22F0FF);
const _magenta = Color(0xFFFF2BD6);
const _gold = Color(0xFFFFD447);
const _textPrimary = Color(0xFFF4ECFF);
const _textMuted = Color(0xFFB9A6E0);

final NuTheme neonArcadeTheme = NuTheme(
  id: NuThemeId.neonArcade,
  name: 'Neon Arcade',
  background: const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1A0638), Color(0xFF0B0420)],
  ),
  surface: Colors.transparent,
  surfaceBorder: _textMuted.withValues(alpha: 0.40),
  primary: _cyan,
  accent: _magenta,
  gold: _gold,
  danger: _magenta,
  textPrimary: _textPrimary,
  textMuted: _textMuted,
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
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w600,
    color: _textMuted,
  ),
  labelUppercase: true,
  radiusButton: 14,
  radiusCard: 14,
  radiusKey: 12,
  edgeShadowDepth: 0,
  innerHighlightOpacity: 0,
  outlineWidth: 2,
  glowBlurMin: 12,
  glowBlurMax: 24,
);

final NuMotion neonArcadeMotion = NuMotion(
  enter: const Duration(milliseconds: 500),
  press: const Duration(milliseconds: 90),
  release: const Duration(milliseconds: 200),
  numberIn: const Duration(milliseconds: 250),
  feedback: const Duration(milliseconds: 300),
  reward: const Duration(milliseconds: 800),
  screen: const Duration(milliseconds: 350),
  ctaPulse: const Duration(milliseconds: 1600),
  ambient: const Duration(seconds: 2), // O1 "grid 2s loop linear"
  enterCurve: Curves.easeOut,
  pressCurve: Curves.easeOut,
  numberCurve: Curves.easeOut,
  screenCurve: Curves.easeInOut,
  ctaPulseCurve: Curves.easeInOut,
  stepped: false,
  ambientParticles: 0,
);
