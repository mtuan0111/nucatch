import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  /// Loads the last-selected theme from SharedPreferences.
  Future<void> initialize(SharedPreferences prefs) async {
    _prefs = prefs;
    final saved = _prefs.getString(_storageKey);
    if (saved != null) {
      try {
        final id = NuThemeId.values.firstWhere((e) => e.name == saved);
        if (NuThemeRegistry.isImplemented(id)) {
          emit(id);
        }
      } catch (e) {
        // Saved value is invalid or unimplemented; stick with default.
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
