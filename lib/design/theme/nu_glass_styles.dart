import 'dart:io';

import 'package:flutter/material.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';

import 'nu_theme.dart';

/// Glass effect builder for design system components. Centralizes platform-aware
/// glass effect styling (blur/magnification disabled on Android for performance,
/// lite-glass mode on Android).
abstract final class NuGlassStyles {
  /// Leader row glass: platform-adaptive blur/magnification with rank-based
  /// corner radius (rounded for ranks 1–3, pill-shaped for rank 4+).
  static LiquidGlassStyle leaderRow({
    required int rank,
    required NuTheme theme,
  }) =>
      LiquidGlassStyle(
        color: Colors.black38,
        blur: Platform.isAndroid ? 0 : 10,
        magnification: Platform.isAndroid ? 1 : 1.2,
        shape: LiquidGlassShape(
          cornerRadius: rank <= 3 ? theme.radiusCard : 999,
        ),
        liteGlass: Platform.isAndroid,
      );

  /// Panel glass: subtle fixed blur with consistent corner radius.
  static LiquidGlassStyle panel({required NuTheme theme}) => LiquidGlassStyle(
        color: Colors.black38,
        blur: 1,
        magnification: 1.2,
        shape: LiquidGlassShape(
          cornerRadius: theme.radiusCard,
        ),
        liteGlass: Platform.isAndroid,
      );
}
