import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nucatch/helpers/preferences_key.dart';

/// Music Switch (Settings > Music): whether the looping background track
/// plays. Sound effects, the volume slider and the in-game Sound toggle are
/// not affected.
///
/// A process-wide notifier, same pattern as `NuReduceMotion.inApp` /
/// `NuKeypadPrefs`: Settings writes it, and `NuHomeScreenWired` (which stays
/// mounted under Settings) listens and sends `StopMusic` / `PlayMusic` to
/// its own `AudioBloc`. This helper never touches an `AudioBloc` itself.
class NuMusicPref {
  NuMusicPref._();

  static const storageKey = NucatchPreferencesKey.MUSIC_ON;

  /// Default on, so nothing changes for a player who never touches it.
  static final ValueNotifier<bool> on = ValueNotifier<bool>(true);

  /// Loads the saved switch into [on] and returns it. A missing key is on.
  static Future<bool> load([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    on.value = p.getBool(storageKey) ?? true;
    return on.value;
  }

  /// Sets and persists the switch.
  static Future<void> set(bool value, [SharedPreferences? prefs]) async {
    on.value = value;
    final p = prefs ?? await SharedPreferences.getInstance();
    await p.setBool(storageKey, value);
  }
}
