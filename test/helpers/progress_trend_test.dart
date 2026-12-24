import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty;
import 'package:nucatch/helpers/progress_trend.dart';
import 'package:nucatch/helpers/run_history.dart';

List<RunEntry> _runs(Difficulty d, List<int> p) => [
      for (var i = 0; i < p.length; i++)
        RunEntry(
            point: p[i],
            difficulty: d,
            at: DateTime(2026, 1, 1).add(Duration(hours: i))),
    ];

void main() {
  test('too few runs: no trend, no averages', () {
    final t = computeProgressTrend(
        _runs(Difficulty.easy, [1, 2, 3]), Difficulty.easy);
    expect(t.hasTrend, isFalse);
    expect(t.delta, isNull);
    expect(t.average.every((a) => a == null), isTrue);
  });

  test('moving average and 5-vs-5 delta', () {
    final t = computeProgressTrend(
        _runs(Difficulty.easy, [10, 10, 10, 10, 10, 20, 20, 20, 20, 20]),
        Difficulty.easy);
    expect(t.hasTrend, isTrue);
    expect(t.average[3], isNull);
    expect(t.average[4], 10);
    expect(t.average.last, 20);
    expect(t.lastAverage, 20);
    expect(t.previousAverage, 10);
    expect(t.delta, 10);
  });

  test('keeps only the last 20 and filters by difficulty', () {
    final runs = [
      ..._runs(Difficulty.hard, List.generate(30, (i) => i)),
      ..._runs(Difficulty.easy, [99]),
    ];
    final t = computeProgressTrend(runs, Difficulty.hard);
    expect(t.scores.length, 20);
    expect(t.scores.last, 29);
  });

  test('most played difficulty, ties go to the harder one', () {
    expect(mostPlayedDifficulty(const []), Difficulty.easy);
    final runs = [
      ..._runs(Difficulty.easy, [1, 1]),
      ..._runs(Difficulty.hard, [1, 1]),
    ];
    expect(mostPlayedDifficulty(runs), Difficulty.hard);
  });
}
