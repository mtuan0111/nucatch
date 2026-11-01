import 'package:flutter/material.dart';

import '../nu_motion.dart';
import '../nu_theme.dart';
import '../nu_theme_id.dart';

/// Theme A — Teal Glow, "glossy candy energy"
/// (`design/nucatch-design-consistency-rules.md` §3 Theme A + §3b Theme A;
/// fonts from `design/nucatch-component-spec.md` §3 Theme A).
const _mint = Color(0xFF3DF5A8);
const _lime = Color(0xFFC6FF3D);
const _gold = Color(0xFFFFC83D);
const _pink = Color(0xFFFF4D8D);
const _textPrimary = Color(0xFFEFFFF8);
const _textMuted = Color(0xFF9CC7BC);

final NuTheme tealGlowTheme = NuTheme(
  id: NuThemeId.tealGlow,
  name: 'Teal Glow',
  background: const RadialGradient(
    center: Alignment.topCenter,
    radius: 1.2,
    colors: [Color(0xFF0C4A42), Color(0xFF062A2A), Color(0xFF031B1C)],
  ),
  surface: Colors.white.withValues(alpha: 0.06),
  surfaceBorder: _mint.withValues(alpha: 0.18),
  primary: _mint,
  accent: _lime,
  gold: _gold,
  danger: _pink,
  textPrimary: _textPrimary,
  textMuted: _textMuted,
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
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w700,
    color: _textMuted,
  ),
  labelUppercase: true,
  radiusButton: 24,
  radiusCard: 28,
  radiusKey: 22,
  edgeShadowDepth: 8,
  innerHighlightOpacity: 0.35,
  outlineWidth: 1,
  glowBlurMin: 0,
  glowBlurMax: 0,
);

final NuMotion tealGlowMotion = NuMotion(
  enter: const Duration(milliseconds: 450),
  press: const Duration(milliseconds: 80),
  release: const Duration(milliseconds: 120),
  numberIn: const Duration(milliseconds: 400),
  feedback: const Duration(milliseconds: 450),
  reward: const Duration(milliseconds: 600),
  screen: const Duration(milliseconds: 350),
  ctaPulse: const Duration(milliseconds: 2000),
  ambient: const Duration(seconds: 14), // O1 "10-18s loops", midpoint
  enterCurve: Curves.easeOutBack,
  pressCurve: Curves.easeOut,
  numberCurve: Curves.elasticOut,
  screenCurve: Curves.easeInOut,
  ctaPulseCurve: Curves.easeInOut,
  stepped: false,
  ambientParticles: 24,
);
