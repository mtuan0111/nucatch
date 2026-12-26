// ignore_for_file: non_constant_identifier_names, constant_identifier_names

// Re-export common keys from skeleton_core
export 'package:skeleton_core/skeleton_core.dart' show PreferencesKey;

/// Game-specific preference keys for nuCatch.
/// Common keys (USERNAME, FIREBASE_USER_ID, VOL, IS_VIBRATE, etc.)
/// are available via [PreferencesKey] from skeleton_core.
class NucatchPreferencesKey {
  static const TURN_ID = "turn_id";
  static const LIST_TURN_RECORDED = "list_turn_recorded";
  static const PLAYED_USERNAME = "played_username";
  static const POINT = "point";
  static const RECORDED_TIME = "recorded_time";
  static const DIFFICULTY = "difficulty";
  static const LAST_USED_DIFFICULTY = "last_used_difficulty";
  static const FIREBASE_USERID = "firebase_user_id";

  /// The local-only 60-Second Sprint best (`TurnBloc.sprintBestKey`). Kept
  /// here so helpers can read it without importing the bloc.
  static const SPRINT_BEST = "sprint_best_v1";

  /// Player Badge (`PlayerBadgeCubit`) — LOCAL ONLY. The nickname (trimmed,
  /// at most 12 characters) and the glyph index (0..11). Deliberately
  /// separate from `PreferencesKey.USERNAME`, which feeds the online
  /// leaderboard: the badge is never written there, nor into any record,
  /// BLE or room payload.
  static const PLAYER_BADGE_NAME = "player_badge_name_v1";
  static const PLAYER_BADGE_GLYPH = "player_badge_glyph_v1";

  /// Music Switch (Settings > Music): bool, missing = ON. Only the looping
  /// menu track; sound effects and the volume are unaffected
  /// (`NuMusicPref`).
  static const MUSIC_ON = "nu_music_on";
}
