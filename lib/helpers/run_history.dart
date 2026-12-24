import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty;

/// One finished Solo run, kept on this device only.
class RunEntry {
  final int point;
  final Difficulty difficulty;
  final DateTime at;

  const RunEntry({
    required this.point,
    required this.difficulty,
    required this.at,
  });

  Map<String, dynamic> toJson() => {
        'p': point,
        'd': difficulty.index,
        't': at.millisecondsSinceEpoch,
      };

  /// Null for a malformed entry or a difficulty index this build lacks.
  static RunEntry? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final p = json['p'], d = json['d'], t = json['t'];
    if (p is! int || d is! int || t is! int) return null;
    if (d < 0 || d >= Difficulty.values.length) return null;
    return RunEntry(
      point: p,
      difficulty: Difficulty.values[d],
      at: DateTime.fromMillisecondsSinceEpoch(t),
    );
  }
}

/// The player's own recent Solo runs, oldest first, capped at [cap].
///
/// The leaderboard list (`TurnRecordedListBloc`) is a top-N by points, not a
/// chronological history, so "your trend" and "ready for the next level"
/// need their own small record. Local only: never sent to Firestore, so the
/// leaderboard record format is untouched. It starts empty on update (no
/// backfill) and fills one entry per scored, non-tutorial Solo run.
class RunHistory {
  RunHistory._();

  static const storageKey = 'run_history_v1';
  static const cap = 100;

  static Future<List<RunEntry>> load([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    final raw = p.getString(storageKey);
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final e in decoded)
          if (RunEntry.tryFromJson(e) case final entry?) entry,
      ];
    } catch (_) {
      return const [];
    }
  }

  static Future<void> add(RunEntry entry, [SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    final all = [...await load(p), entry];
    final kept = all.length > cap ? all.sublist(all.length - cap) : all;
    await p.setString(
        storageKey, jsonEncode([for (final e in kept) e.toJson()]));
  }

  /// The most recent [count] runs at [difficulty], oldest first.
  static List<RunEntry> lastAt(
    List<RunEntry> runs,
    Difficulty difficulty,
    int count,
  ) {
    final at = [
      for (final r in runs)
        if (r.difficulty == difficulty) r
    ];
    return at.length > count ? at.sublist(at.length - count) : at;
  }
}
