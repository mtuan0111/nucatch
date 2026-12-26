import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty;

/// Personal Pace (idea 2026-12-25-01) — one finished Solo run's average
/// answer speed, kept on this device only.
@immutable
class PaceRun {
  /// Average milliseconds per counted (correct) answer.
  final int msPerAnswer;

  /// Average milliseconds per typed digit (Pick Right: per pick). Used for
  /// the comparison, so a run that reaches longer numbers isn't penalised.
  final int msPerDigit;

  const PaceRun({required this.msPerAnswer, required this.msPerDigit});

  Map<String, dynamic> toJson() => {
        'msPerAnswer': msPerAnswer,
        'msPerDigit': msPerDigit,
      };

  /// Null for a malformed entry (or a non-positive value, which no real run
  /// can produce and would break the median comparison).
  static PaceRun? fromJson(Object? json) {
    if (json is! Map) return null;
    final a = json['msPerAnswer'], d = json['msPerDigit'];
    if (a is! int || d is! int || a <= 0 || d <= 0) return null;
    return PaceRun(msPerAnswer: a, msPerDigit: d);
  }
}

enum PaceVerdict { faster, slower, same, needMoreRuns }

/// The result of comparing this run with the player's usual pace.
@immutable
class PaceComparison {
  final PaceVerdict verdict;

  /// Runs found at this difficulty BEFORE this one (0..[PaceHistory.kMaxRuns]).
  final int previousRuns;

  /// Seconds per answer (at this run's average digits per answer) between
  /// this run and the usual — always >= 0; 0 for [PaceVerdict.same] and
  /// [PaceVerdict.needMoreRuns].
  final double deltaSeconds;

  const PaceComparison({
    required this.verdict,
    required this.previousRuns,
    this.deltaSeconds = 0,
  });
}

/// The last [kMaxRuns] Personal Pace runs per difficulty, in
/// SharedPreferences (`pace_history_<difficulty.name>`, a JSON list of
/// `{msPerAnswer, msPerDigit}`, oldest first). Local only: never on
/// `TurnRecordedModel`, Firestore or the SQLite leaderboard.
class PaceHistory {
  PaceHistory._();

  /// Runs kept per difficulty.
  static const int kMaxRuns = 10;

  /// Previous runs needed before "your usual" is shown.
  static const int kMinRuns = 3;

  /// Correct answers a run needs to be stored or shown.
  static const int kMinAnswers = 3;

  /// Relative differences under this read "About your usual".
  static const double kSameBand = 0.05;

  static String keyFor(Difficulty d) => 'pace_history_${d.name}';

  /// The stored runs at [d], oldest first; `[]` when missing or corrupt.
  static Future<List<PaceRun>> load(Difficulty d,
      [SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    final raw = p.getString(keyFor(d));
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final e in decoded)
          if (PaceRun.fromJson(e) case final run?) run,
      ];
    } catch (_) {
      return const [];
    }
  }

  /// Appends [run] at [d], keeping only the last [kMaxRuns].
  static Future<void> append(Difficulty d, PaceRun run,
      [SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    final all = [...await load(d, p), run];
    final kept =
        all.length > kMaxRuns ? all.sublist(all.length - kMaxRuns) : all;
    await p.setString(
        keyFor(d), jsonEncode([for (final r in kept) r.toJson()]));
  }

  /// This run's pace, or null when it had fewer than [kMinAnswers] counted
  /// answers (or no digits / no time to divide).
  static PaceRun? runFrom({
    required int totalMs,
    required int answers,
    required int digits,
  }) {
    if (answers < kMinAnswers || digits <= 0 || totalMs <= 0) return null;
    return PaceRun(
      msPerAnswer: _atLeast1((totalMs / answers).round()),
      msPerDigit: _atLeast1((totalMs / digits).round()),
    );
  }

  /// Pure: [thisRun] against the median `msPerDigit` of [previous] (all of
  /// them — the store already caps it at [kMaxRuns]).
  static PaceComparison compare(
    PaceRun thisRun,
    List<PaceRun> previous, {
    required double avgDigitsPerAnswer,
  }) {
    if (previous.length < kMinRuns) {
      return PaceComparison(
        verdict: PaceVerdict.needMoreRuns,
        previousRuns: previous.length,
      );
    }
    final usual = median([for (final r in previous) r.msPerDigit]);
    if (usual <= 0) {
      return PaceComparison(
          verdict: PaceVerdict.same, previousRuns: previous.length);
    }
    final diff = thisRun.msPerDigit - usual;
    final rel = diff / usual;
    if (rel.abs() < kSameBand) {
      return PaceComparison(
          verdict: PaceVerdict.same, previousRuns: previous.length);
    }
    final delta = diff.abs() * avgDigitsPerAnswer / 1000;
    // Never "0.0 s faster": a delta that rounds to 0.0 at one decimal reads
    // as the usual.
    if ((delta * 10).round() == 0) {
      return PaceComparison(
          verdict: PaceVerdict.same, previousRuns: previous.length);
    }
    return PaceComparison(
      verdict: diff < 0 ? PaceVerdict.faster : PaceVerdict.slower,
      previousRuns: previous.length,
      deltaSeconds: delta,
    );
  }

  /// Median of [v]; an even count gives the mean of the two middle values.
  /// 0 for an empty list.
  static double median(List<num> v) {
    if (v.isEmpty) return 0;
    final s = [...v]..sort();
    final mid = s.length ~/ 2;
    if (s.length.isOdd) return s[mid].toDouble();
    return (s[mid - 1] + s[mid]) / 2;
  }
}

int _atLeast1(int v) => v < 1 ? 1 : v;
