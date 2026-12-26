import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Not Just Color (idea 2026-12-25-06): Settings > "Colour-blind friendly
/// colours". `true` swaps every theme's right/wrong tokens for the
/// colour-blind-safe pair ([NuTheme.colourSafeSuccess] /
/// [NuTheme.colourSafeError]).
///
/// A cubit rather than a plain `ValueNotifier` (unlike `NuReduceMotion`)
/// because `main.dart`'s `themeBuilder` only re-runs on
/// `context.watch` of a provided bloc — that is where the swap is applied,
/// once, via `NuThemeBundle.toThemeData(colourSafe:)`. No widget reads it.
class NuColourSafeCubit extends Cubit<bool> {
  /// SharedPreferences key for the switch.
  static const storageKey = 'nu_colour_safe';

  SharedPreferences? _prefs;

  NuColourSafeCubit([super.initial = false]);

  /// Loads the saved switch (default off) — call once on app startup, same
  /// shape as `NuThemeCubit.initialize`.
  Future<void> initialize(SharedPreferences prefs) async {
    _prefs = prefs;
    final saved = prefs.getBool(storageKey);
    if (saved != null && saved != state) emit(saved);
  }

  /// Sets and persists the switch.
  Future<void> set(bool value) async {
    if (value != state) emit(value);
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.setBool(storageKey, value);
  }
}
