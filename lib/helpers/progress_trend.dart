import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty;
import 'package:nucatch/helpers/run_history.dart';

/// "Your Progress" (idea 2026-12-24-08): the trend of the player's own runs
/// at one difficulty, from [RunHistory].
class ProgressTrend {
  /// The last [maxRuns] scores at the difficulty, oldest first.
  final List<int> scores;

  /// Moving average over [movingWindow] runs, aligned with [scores]; null
  /// where fewer than that many runs exist yet.
  final List<double?> average;

  /// Average of the last [compareWindow] runs, and of the [compareWindow]
  /// before them (null when there are fewer than two full windows).
  final double? lastAverage;
  final double? previousAverage;

  const ProgressTrend({
    required this.scores,
    required this.average,
    this.lastAverage,
    this.previousAverage,
  });

  static const maxRuns = 20;
  static const movingWindow = 5;
  static const compareWindow = 5;

  /// Runs needed before the card draws a line at all.
  static const minRuns = 5;

  bool get hasTrend => scores.length >= minRuns;

  /// Rounded change of the last-5 average against the 5 before; null without
  /// two full windows.
  int? get delta => (lastAverage == null || previousAverage == null)
      ? null
      : (lastAverage! - previousAverage!).round();
}

ProgressTrend computeProgressTrend(
  List<RunEntry> runs,
  Difficulty difficulty,
) {
  final all = RunHistory.lastAt(runs, difficulty, ProgressTrend.maxRuns);
  final scores = [for (final r in all) r.point];
  final average = <double?>[
    for (var i = 0; i < scores.length; i++)
      i + 1 < ProgressTrend.movingWindow
          ? null
          : scores
                  .sublist(i + 1 - ProgressTrend.movingWindow, i + 1)
                  .reduce((a, b) => a + b) /
              ProgressTrend.movingWindow,
  ];
  double mean(List<int> xs) => xs.reduce((a, b) => a + b) / xs.length;
  const w = ProgressTrend.compareWindow;
  return ProgressTrend(
    scores: scores,
    average: average,
    lastAverage:
        scores.length >= w ? mean(scores.sublist(scores.length - w)) : null,
    previousAverage: scores.length >= 2 * w
        ? mean(scores.sublist(scores.length - 2 * w, scores.length - w))
        : null,
  );
}

/// The difficulty chip to open on: the one with the most runs (ties: the
/// harder one).
Difficulty mostPlayedDifficulty(List<RunEntry> runs) {
  final counts = <Difficulty, int>{};
  for (final r in runs) {
    counts[r.difficulty] = (counts[r.difficulty] ?? 0) + 1;
  }
  var best = Difficulty.easy;
  var bestCount = -1;
  for (final d in Difficulty.values) {
    final c = counts[d] ?? 0;
    if (c >= bestCount && c > 0) {
      best = d;
      bestCount = c;
    }
  }
  return best;
}
