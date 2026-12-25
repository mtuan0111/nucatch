import 'package:flutter/material.dart';

import 'nu_motion.dart';
import 'nu_theme.dart';
import 'nu_theme_id.dart';
import 'themes/bold_swiss.dart';
import 'themes/christmas_new_year.dart';
import 'themes/clay_toy.dart';
import 'themes/cosmic.dart';
import 'themes/doodle_notebook.dart';
import 'themes/holo_hud.dart';
import 'themes/lunar_new_year.dart';
import 'themes/neon_arcade.dart';
import 'themes/retro_pixel.dart';
import 'themes/teal_glow.dart';

/// A theme's [NuTheme] + [NuMotion] pair, bundled into the [ThemeData] that
/// `Nu*` widgets read tokens from.
@immutable
class NuThemeBundle {
  final NuTheme theme;
  final NuMotion motion;

  const NuThemeBundle(this.theme, this.motion);

  /// [colourSafe] (Not Just Color, idea 2026-12-25-06) swaps the theme's
  /// right/wrong tokens for its colour-blind-safe pair
  /// ([NuTheme.withColourSafePalette]) — the one place that switch is
  /// applied; `Nu*` widgets just read the resulting [NuTheme].
  ThemeData toThemeData({bool colourSafe = false}) {
    final theme = colourSafe ? this.theme.withColourSafePalette() : this.theme;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.transparent,
      // Lets stock Material widgets (Switch, Slider, Dialog, SnackBar) that
      // `Nu*` screens embed inherit the theme instead of Flutter's default
      // dark scheme (`design/HANDOFF_teal_glow.md` step 1 §3). Roles this
      // theme doesn't carry a field for (e.g. `onSecondary`, `outline`) fall
      // back to `ColorScheme.dark`'s own defaults.
      colorScheme: ColorScheme.dark(
        primary: theme.primary,
        onPrimary: theme.onPrimary,
        primaryContainer: theme.primaryContainer,
        onPrimaryContainer: theme.onPrimaryContainer,
        secondary: theme.secondary,
        secondaryContainer: theme.secondaryContainer,
        tertiary: theme.tertiary,
        tertiaryContainer: theme.tertiaryContainer,
        error: theme.error,
        surface: theme.surface,
        onSurface: theme.onSurface,
        onSurfaceVariant: theme.onSurfaceVariant,
      ),
      extensions: [theme, motion],
    );
  }
}

/// Looks up the [NuThemeBundle] for a [NuThemeId].
///
/// All [NuThemeId] values have a bundle; [of] only throws if a future
/// theme is added to the enum before its bundle is registered here.
class NuThemeRegistry {
  NuThemeRegistry._();

  static final Map<NuThemeId, NuThemeBundle> _bundles = {
    NuThemeId.tealGlow: NuThemeBundle(tealGlowTheme, tealGlowMotion),
    NuThemeId.neonArcade: NuThemeBundle(neonArcadeTheme, neonArcadeMotion),
    NuThemeId.cosmic: NuThemeBundle(cosmicTheme, cosmicMotion),
    NuThemeId.retroPixel: NuThemeBundle(retroPixelTheme, retroPixelMotion),
    NuThemeId.boldSwiss: NuThemeBundle(boldSwissTheme, boldSwissMotion),
    NuThemeId.clayToy: NuThemeBundle(clayToyTheme, clayToyMotion),
    NuThemeId.doodleNotebook:
        NuThemeBundle(doodleNotebookTheme, doodleNotebookMotion),
    NuThemeId.holoHud: NuThemeBundle(holoHudTheme, holoHudMotion),
    NuThemeId.christmasNewYear:
        NuThemeBundle(christmasNewYearTheme, christmasNewYearMotion),
    NuThemeId.lunarNewYear:
        NuThemeBundle(lunarNewYearTheme, lunarNewYearMotion),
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
