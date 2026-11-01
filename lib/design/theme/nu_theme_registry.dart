import 'package:flutter/material.dart';

import 'nu_motion.dart';
import 'nu_theme.dart';
import 'nu_theme_id.dart';
import 'themes/neon_arcade.dart';
import 'themes/teal_glow.dart';

/// A theme's [NuTheme] + [NuMotion] pair, bundled into the [ThemeData] that
/// `Nu*` widgets read tokens from.
@immutable
class NuThemeBundle {
  final NuTheme theme;
  final NuMotion motion;

  const NuThemeBundle(this.theme, this.motion);

  ThemeData toThemeData() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.transparent,
      extensions: [theme, motion],
    );
  }
}

/// Looks up the [NuThemeBundle] for a [NuThemeId].
///
/// Only the ids in [NuThemeRegistry.implemented] have a bundle so far; the
/// others are reserved by [NuThemeId] for the themes not yet built.
class NuThemeRegistry {
  NuThemeRegistry._();

  static final Map<NuThemeId, NuThemeBundle> _bundles = {
    NuThemeId.tealGlow: NuThemeBundle(tealGlowTheme, tealGlowMotion),
    NuThemeId.neonArcade: NuThemeBundle(neonArcadeTheme, neonArcadeMotion),
  };

  static NuThemeBundle of(NuThemeId id) {
    final bundle = _bundles[id];
    if (bundle == null) {
      throw UnimplementedError('NuTheme for $id is not implemented yet.');
    }
    return bundle;
  }

  static bool isImplemented(NuThemeId id) => _bundles.containsKey(id);

  static List<NuThemeId> get implemented => List.unmodifiable(_bundles.keys);
}
