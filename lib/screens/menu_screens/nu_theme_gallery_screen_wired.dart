import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart' show BlocBuilder, ReadContext;

import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

/// Localized display name of a theme. An exhaustive `switch`, so adding a
/// [NuThemeId] without a name is a compile error rather than a silently
/// missing gallery card / Settings label.
String nuThemeLabel(AppLocalizations t, NuThemeId id) => switch (id) {
      NuThemeId.tealGlow => t.themeTealGlow,
      NuThemeId.neonArcade => t.themeNeonArcade,
      NuThemeId.clayToy => t.themeClayToy,
      NuThemeId.cosmic => t.themeCosmic,
      NuThemeId.retroPixel => t.themeRetroPixel,
      NuThemeId.boldSwiss => t.themeBoldSwiss,
      NuThemeId.doodleNotebook => t.themeDoodleNotebook,
      NuThemeId.holoHud => t.themeHoloHud,
      NuThemeId.christmasNewYear => t.themeChristmasNewYear,
      NuThemeId.lunarNewYear => t.themeLunarNewYear,
    };

/// Wires [NuThemeGalleryScreen] to the app's real [NuThemeCubit]: the
/// current theme comes from a [BlocBuilder], Apply calls
/// [NuThemeCubit.setTheme] (which also records/clears the per-season opt-out),
/// and the season banner/chip comes from [resolveSeasonalWindow] on [now].
///
/// Pushed as its own route from `NuSettingsScreenWired`'s Theme row.
/// [NuThemeCubit] is provided app-wide (`main.dart`'s `appBlocProviders`,
/// above every navigator), so it is in scope on the pushed route.
class NuThemeGalleryScreenWired extends StatelessWidget {
  /// The clock the season banner is computed from; tests pin it.
  final DateTime Function() now;

  const NuThemeGalleryScreenWired({super.key, this.now = DateTime.now});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final seasonal = nuSeasonalThemeIds;
    final implemented = NuThemeRegistry.implemented;
    final window = resolveSeasonalWindow(now());
    final activeWindow =
        window != null && implemented.contains(window.theme) ? window : null;

    return BlocBuilder<NuThemeCubit, NuThemeId>(
      builder: (context, currentTheme) => NuThemeGalleryScreen(
        currentThemeId: currentTheme,
        themeLabels: {for (final id in implemented) id: nuThemeLabel(t, id)},
        regularThemeIds: [
          for (final id in NuThemeId.values)
            if (implemented.contains(id) && !seasonal.contains(id)) id,
        ],
        seasonalThemeIds: [
          for (final id in seasonal)
            if (implemented.contains(id)) id,
        ],
        activeSeasonThemeId: activeWindow?.theme,
        activeSeasonEnd: activeWindow?.end,
        onBack: () => Navigator.of(context).maybePop(),
        onApply: (id) => context.read<NuThemeCubit>().setTheme(id),
      ),
    );
  }
}
