import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nucatch/blocs/objects/player_badge/player_badge_state.dart';
import 'package:nucatch/helpers/preferences_key.dart';

export 'package:nucatch/blocs/objects/player_badge/player_badge_state.dart';

/// Player Badge (idea 2026-12-25-08): a nickname + one of 12 glyphs shown on
/// Home, in Settings and on the player's own Combat panel.
///
/// **Local only.** Stored under its own SharedPreferences keys
/// ([NucatchPreferencesKey.PLAYER_BADGE_NAME] /
/// [NucatchPreferencesKey.PLAYER_BADGE_GLYPH]). It never reads or writes
/// `PreferencesKey.USERNAME` (the leaderboard name), and nothing here
/// reaches `TurnRecordedModel`, Firestore, SQLite, BLE or room payloads —
/// other players never see it.
///
/// No `BuildContext`, no UI: the Settings editor calls [save]/[clear] and
/// closes itself; screens rebuild from the emitted state.
class PlayerBadgeCubit extends Cubit<PlayerBadgeState> {
  /// Longest nickname, in user-perceived characters.
  static const int maxNameLength = 12;

  final SharedPreferences? _injectedPrefs;

  PlayerBadgeCubit({SharedPreferences? prefs})
      : _injectedPrefs = prefs,
        super(const PlayerBadgeState());

  Future<SharedPreferences> _prefs() async =>
      _injectedPrefs ?? await SharedPreferences.getInstance();

  /// Trims [raw] and keeps at most [maxNameLength] characters.
  static String normalizeName(String raw) {
    final trimmed = raw.trim();
    final chars = trimmed.characters;
    if (chars.length <= maxNameLength) return trimmed;
    return chars.take(maxNameLength).toString().trimRight();
  }

  /// Reads the saved badge. A stored name that is empty after normalizing
  /// counts as no badge.
  Future<void> load() async {
    try {
      final prefs = await _prefs();
      final storedName =
          prefs.getString(NucatchPreferencesKey.PLAYER_BADGE_NAME);
      final storedGlyph =
          prefs.getInt(NucatchPreferencesKey.PLAYER_BADGE_GLYPH);
      final name = storedName == null ? '' : normalizeName(storedName);
      if (isClosed) return;
      if (name.isEmpty) {
        emit(state.copyWith(clear: true, loaded: true));
      } else {
        emit(PlayerBadgeState(
          name: name,
          glyph: PlayerBadgeGlyphs.clamp(storedGlyph ?? 0),
          loaded: true,
        ));
      }
    } catch (_) {
      if (!isClosed) emit(state.copyWith(clear: true, loaded: true));
    }
  }

  /// Saves a badge. The name is trimmed and capped at [maxNameLength]; the
  /// glyph is clamped into range. An empty name after trimming clears the
  /// badge instead.
  Future<void> save(String name, int glyph) async {
    final normalized = normalizeName(name);
    if (normalized.isEmpty) return clear();
    final safeGlyph = PlayerBadgeGlyphs.clamp(glyph);
    final prefs = await _prefs();
    await prefs.setString(NucatchPreferencesKey.PLAYER_BADGE_NAME, normalized);
    await prefs.setInt(NucatchPreferencesKey.PLAYER_BADGE_GLYPH, safeGlyph);
    if (isClosed) return;
    emit(PlayerBadgeState(name: normalized, glyph: safeGlyph, loaded: true));
  }

  /// Removes the badge (both keys) — every screen goes back to how it looked
  /// without one.
  Future<void> clear() async {
    final prefs = await _prefs();
    await prefs.remove(NucatchPreferencesKey.PLAYER_BADGE_NAME);
    await prefs.remove(NucatchPreferencesKey.PLAYER_BADGE_GLYPH);
    if (isClosed) return;
    emit(state.copyWith(clear: true, loaded: true));
  }
}
