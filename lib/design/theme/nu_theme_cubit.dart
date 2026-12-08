import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'nu_seasonal_theme.dart';
import 'nu_theme_id.dart';
import 'nu_theme_registry.dart';

/// Holds the active [NuThemeId]. [NuThemeScope] rebuilds the subtree's
/// [ThemeData] whenever this changes, restyling every `Nu*` widget with no
/// screen-code changes (spec "ARCHITECTURE RULES").
///
/// Theme selection persists to SharedPreferences via [initialize].
class NuThemeCubit extends Cubit<NuThemeId> {
  static const _storageKey = 'nu_theme_id';

  late final SharedPreferences _prefs;

  NuThemeCubit([super.initial = NuThemeId.tealGlow]);

  /// Initialize persistence — call this once on app startup, before rendering.
  /// Today's seasonal theme (`resolveSeasonalTheme` — Christmas & New Year or
  /// Lunar New Year windows) always wins while its window is active,
  /// overriding whatever is saved. Outside every window, loads the
  /// last-selected theme from SharedPreferences, falling back to the
  /// construction default (`tealGlow`) if nothing was ever saved (or the
  /// saved value is invalid/unimplemented). The seasonal override never
  /// touches SharedPreferences itself, so a saved preference always resumes
  /// automatically once its displacing season ends — `setTheme` keeps
  /// working normally in the meantime, it just won't survive the next cold
  /// start while a season is active.
  ///
  /// [now] is injectable so tests can pin the seasonal check to a specific
  /// date; production call sites never pass it (defaults to the real clock).
  Future<void> initialize(SharedPreferences prefs,
      {DateTime Function() now = DateTime.now}) async {
    _prefs = prefs;

    final seasonal = resolveSeasonalTheme(now());
    if (seasonal != null && NuThemeRegistry.isImplemented(seasonal)) {
      emit(seasonal);
      return;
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
    emit(id);
  }
}
