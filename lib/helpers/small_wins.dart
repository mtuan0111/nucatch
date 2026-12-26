import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty;
import 'package:nucatch/helpers/pace_history.dart';
import 'package:nucatch/helpers/preferences_key.dart';
import 'package:nucatch/helpers/run_history.dart';

/// Small Wins (idea 2026-12-25-11) — the one-time "firsts" a Solo Game Over
/// can celebrate with a single toast. Enum order is the priority order: when
/// a run qualifies for several, the earliest unearned one is shown and the
/// rest stay pending.
enum SmallWin {
  /// Any finished, non-tutorial Solo run (any mode, any score).
  firstRun,

  /// A run at [Difficulty.medium].
  firstMedium,

  /// A run at [Difficulty.hard].
  firstHard,

  /// A run at [Difficulty.extreme].
  firstExtreme,

  /// A finished 60-Second Sprint ([Difficulty.sprint]).
  firstSprint,

  /// A run whose best combo reached [SmallWins.kComboThreshold].
  firstCombo5,
}

/// What a finished run's Game Over should do with its Small Wins.
@immutable
class SmallWinDecision {
  /// The one first to toast, or null for none.
  final SmallWin? show;

  /// Firsts this run qualified for that the loaded records prove were
  /// already reached before (lazy seeding) — marked earned silently.
  final Set<SmallWin> alsoEarn;

  const SmallWinDecision({this.show, this.alsoEarn = const {}});

  /// Everything to mark earned now: [alsoEarn] plus [show].
  Set<SmallWin> get toMark => {...alsoEarn, if (show != null) show!};
}

/// The earned Small Wins, one bool per first in SharedPreferences
/// (`small_win_<SmallWin.name>`), plus a one-off veteran seeding marker
/// (`small_wins_seeded_v1`). Local only: never on `TurnRecordedModel`,
/// Firestore or the leaderboard.
///
/// A first is marked earned only when its toast is actually shown (or when
/// local records prove it was reached before), so a skipped one shows on
/// the next Game Over where it qualifies again — every toast stays true
/// about the run it appears on.
class SmallWins {
  SmallWins._();

  /// Best combo a run needs for [SmallWin.firstCombo5].
  static const int kComboThreshold = 5;

  /// Set once [seedIfNeeded] has run (whatever it found).
  static const String seededKey = 'small_wins_seeded_v1';

  static String keyFor(SmallWin w) => 'small_win_${w.name}';

  /// The difficulty-specific first for [d], or null for Easy / Pick Right.
  static SmallWin? firstFor(Difficulty d) => switch (d) {
        Difficulty.medium => SmallWin.firstMedium,
        Difficulty.hard => SmallWin.firstHard,
        Difficulty.extreme => SmallWin.firstExtreme,
        Difficulty.sprint => SmallWin.firstSprint,
        _ => null,
      };

  static Future<Set<SmallWin>> loadEarned([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    return {
      for (final w in SmallWin.values)
        if (p.getBool(keyFor(w)) ?? false) w,
    };
  }

  static Future<void> markEarned(Iterable<SmallWin> wins,
      [SharedPreferences? prefs]) async {
    if (wins.isEmpty) return;
    final p = prefs ?? await SharedPreferences.getInstance();
    for (final w in wins) {
      await p.setBool(keyFor(w), true);
    }
  }

  /// Once per install: marks the firsts that local records of EARLIER runs
  /// already prove (so players updating from an older version aren't
  /// flooded), then sets [seededKey]. Evidence: [RunHistory] entries, a
  /// saved Sprint best, and Personal Pace history per difficulty. Any
  /// evidence earns [SmallWin.firstRun] plus each difficulty first seen;
  /// [SmallWin.firstCombo5] is never seeded (no record of it exists).
  ///
  /// `TurnBloc` calls this before the finishing run writes any of that
  /// evidence. Never throws: a prefs failure just leaves seeding for later.
  static Future<void> seedIfNeeded([SharedPreferences? prefs]) async {
    try {
      final p = prefs ?? await SharedPreferences.getInstance();
      if (p.getBool(seededKey) ?? false) return;
      final seen = <Difficulty>{
        for (final r in await RunHistory.load(p)) r.difficulty,
        if ((p.getInt(NucatchPreferencesKey.SPRINT_BEST) ?? 0) > 0)
          Difficulty.sprint,
      };
      for (final d in Difficulty.values) {
        if ((await PaceHistory.load(d, p)).isNotEmpty) seen.add(d);
      }
      if (seen.isNotEmpty) {
        await markEarned({
          SmallWin.firstRun,
          for (final d in seen)
            if (firstFor(d) case final w?) w,
        }, p);
      }
      await p.setBool(seededKey, true);
    } catch (e) {
      debugPrint('Small Wins seeding failed: $e');
    }
  }

  /// Pure: which first (if any) this run's Game Over shows. Walks
  /// [SmallWin] in priority order over the firsts this run qualifies for
  /// and hasn't [earned]. One the loaded records disprove — [hasPriorRun]
  /// for [SmallWin.firstRun], [priorDifficulties] for a difficulty first —
  /// goes into [SmallWinDecision.alsoEarn] and the walk continues; the
  /// first undisproved one is [SmallWinDecision.show].
  static SmallWinDecision decide({
    required Difficulty difficulty,
    required int bestCombo,
    required Set<SmallWin> earned,
    Set<Difficulty> priorDifficulties = const {},
    bool hasPriorRun = false,
  }) {
    final alsoEarn = <SmallWin>{};
    for (final w in SmallWin.values) {
      if (earned.contains(w)) continue;
      final bool qualifies;
      final bool disproved;
      switch (w) {
        case SmallWin.firstRun:
          qualifies = true;
          disproved = hasPriorRun;
        case SmallWin.firstCombo5:
          qualifies = bestCombo >= kComboThreshold;
          disproved = false;
        case SmallWin.firstMedium ||
              SmallWin.firstHard ||
              SmallWin.firstExtreme ||
              SmallWin.firstSprint:
          qualifies = firstFor(difficulty) == w;
          disproved = priorDifficulties.contains(difficulty);
      }
      if (!qualifies) continue;
      if (disproved) {
        alsoEarn.add(w);
        continue;
      }
      return SmallWinDecision(show: w, alsoEarn: alsoEarn);
    }
    return SmallWinDecision(alsoEarn: alsoEarn);
  }

  /// Pure: a Game Over may show a Small Win toast only outside the tutorial
  /// and when it shows neither NEW BEST nor the Breather line (one moment
  /// per screen; the first stays pending otherwise).
  static bool canShowOnGameOver({
    required bool isTutorial,
    required bool isNewBest,
    required bool showBreather,
  }) =>
      !isTutorial && !isNewBest && !showBreather;
}
