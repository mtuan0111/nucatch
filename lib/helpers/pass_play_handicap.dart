import 'package:shared_preferences/shared_preferences.dart';

/// Pass & Play handicap (idea 2026-12-24-07): extra seconds on one player's
/// own turn timer, remembered per player slot so a rematch keeps it.
class PassPlayHandicap {
  PassPlayHandicap._();

  /// The choices offered, in seconds. 0 is "None".
  static const options = [0, 5, 10];

  static String _key(int player) => 'pass_play_handicap_p$player';

  /// Saved bonus for [player] (1 or 2); anything unknown reads as 0.
  static Future<int> load(int player, [SharedPreferences? prefs]) async {
    try {
      final p = prefs ?? await SharedPreferences.getInstance();
      final v = p.getInt(_key(player));
      return options.contains(v) ? v! : 0;
    } catch (_) {
      return 0;
    }
  }

  static Future<void> save(int player, int seconds,
      [SharedPreferences? prefs]) async {
    try {
      final p = prefs ?? await SharedPreferences.getInstance();
      await p.setInt(_key(player), seconds);
    } catch (_) {
      // Best effort; the choice still applies to this match.
    }
  }
}
