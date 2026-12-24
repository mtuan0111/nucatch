import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'nu_seasonal_theme.dart';
import 'nu_theme_id.dart';
import 'nu_theme_registry.dart';

/// Holds the active [NuThemeId]. [NuThemeScope] rebuilds the subtree's
/// [ThemeData] whenever this changes, restyling every `Nu*` widget with no
/// screen-code changes (spec "ARCHITECTURE RULES").
///
/// Theme selection persists to SharedPreferences via [initialize]/[setTheme].
///
/// **Seasonal themes and the per-season opt-out.** While a seasonal event
/// window is open (`resolveSeasonalWindow` — Christmas & New Year or Lunar
/// New Year), that season's theme wins at cold start over the saved
/// preference — unless the player explicitly picked a different theme
/// *during this same occurrence* of the season. [setTheme] records that as an
/// opt-out key (`<seasonalId>-<yyyy-MM-dd of the event date>`, see
/// [seasonalOptOutKey]); it matches only the occurrence it was written in,
/// so the next season (or next year's same season) auto-activates again.
/// Picking the active seasonal theme itself clears the opt-out; picks made
/// outside every window never touch it. The seasonal override itself never
/// writes the saved preference, so it always resumes once the season ends.
class NuThemeCubit extends Cubit<NuThemeId> {
  static const _storageKey = 'nu_theme_id';

  /// SharedPreferences key holding the per-season opt-out (see class doc).
  static const seasonalOptOutKey = 'nu_theme_seasonal_optout';

  late final SharedPreferences _prefs;

  /// The clock both [initialize] and [setTheme] evaluate the seasonal window
  /// against — replaced by [initialize]'s `now` (tests pin it there).
  DateTime Function() _now = DateTime.now;

  NuThemeCubit([super.initial = NuThemeId.tealGlow]);

  /// The opt-out value identifying one occurrence of a season.
  static String _occurrenceKey(NuSeasonWindow window) {
    final d = window.eventDate;
    String two(int v) => v.toString().padLeft(2, '0');
    return '${window.theme.name}-${d.year.toString().padLeft(4, '0')}-'
        '${two(d.month)}-${two(d.day)}';
  }

  /// Initialize persistence — call this once on app startup, before rendering.
  /// While a seasonal window is open, its theme wins over whatever is saved,
  /// unless the stored opt-out matches this exact occurrence of the season
  /// (the player picked another theme earlier in the same season). Otherwise
  /// — and outside every window — loads the last-selected theme from
  /// SharedPreferences, falling back to the construction default (`tealGlow`)
  /// if nothing was ever saved (or the saved value is invalid/unimplemented).
  ///
  /// [now] is injectable so tests can pin the seasonal check to a specific
  /// date; production call sites never pass it (defaults to the real clock).
  /// It is kept for [setTheme] too, so both agree on which season is open.
  Future<void> initialize(SharedPreferences prefs,
      {DateTime Function() now = DateTime.now}) async {
    _prefs = prefs;
    _now = now;

    final window = resolveSeasonalWindow(now());
    if (window != null && NuThemeRegistry.isImplemented(window.theme)) {
      final optOut = _prefs.getString(seasonalOptOutKey);
      if (optOut != _occurrenceKey(window)) {
        emit(window.theme);
        return;
      }
    }

    final saved = _prefs.getString(_storageKey);
    if (saved != null) {
      try {
        final id = NuThemeId.values.firstWhere((e) => e.name == saved);
        if (NuThemeRegistry.isImplemented(id)) {
          emit(id);
        }
      } catch (e) {
        // Saved value is invalid or unimplemented; keep the construction
        // default (tealGlow).
      }
    }
  }

  void setTheme(NuThemeId id) {
    if (id == state) return;
    if (!NuThemeRegistry.isImplemented(id)) {
      throw UnimplementedError('NuTheme for $id is not implemented yet.');
    }
    _prefs.setString(_storageKey, id.name);

    final window = resolveSeasonalWindow(_now());
    if (window != null) {
      if (id == window.theme) {
        _prefs.remove(seasonalOptOutKey);
      } else {
        _prefs.setString(seasonalOptOutKey, _occurrenceKey(window));
      }
    }
    emit(id);
  }
}
