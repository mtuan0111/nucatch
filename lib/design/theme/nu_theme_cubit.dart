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
  /// Loads the last-selected theme from SharedPreferences; if nothing was
  /// ever saved (or the saved value is invalid/unimplemented), falls back to
  /// today's seasonal theme (`resolveSeasonalTheme` — Christmas & New Year or
  /// Lunar New Year windows) and finally to the construction default
  /// (`tealGlow`) outside both windows. A saved preference always wins over
  /// the season.
  ///
  /// [now] is injectable so tests can pin the seasonal fallback to a
  /// specific date; production call sites never pass it (defaults to the
  /// real clock).
  Future<void> initialize(SharedPreferences prefs,
      {DateTime Function() now = DateTime.now}) async {
    _prefs = prefs;
    final saved = _prefs.getString(_storageKey);
    if (saved != null) {
      try {
        final id = NuThemeId.values.firstWhere((e) => e.name == saved);
        if (NuThemeRegistry.isImplemented(id)) {
          emit(id);
          return;
        }
      } catch (e) {
        // Saved value is invalid or unimplemented; fall through to the
        // seasonal default below.
      }
    }
    final seasonal = resolveSeasonalTheme(now());
    if (seasonal != null && NuThemeRegistry.isImplemented(seasonal)) {
      emit(seasonal);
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
