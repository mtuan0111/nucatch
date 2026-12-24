import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty;
import 'package:nucatch/helpers/run_history.dart';
import 'package:nucatch/helpers/step_up_nudge.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<RunEntry> _runs(Difficulty d, List<int> points) => [
      for (var i = 0; i < points.length; i++)
        RunEntry(
          point: points[i],
          difficulty: d,
          at: DateTime(2026, 12, 1).add(Duration(hours: i)),
        ),
    ];

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('level thresholds follow the difficulty model', () {
    // Medium: 2 points x 3 turns per level; level 5 = 4 finished levels.
    expect(pointsToReachLevel(Difficulty.medium, 5), 24);
    expect(pointsToReachLevel(Difficulty.medium, 2), 6);
    expect(pointsToReachLevel(Difficulty.easy, 5), 12);
  });

  test('step up needs 5 runs and 3 that reached level 5', () {
    expect(computeStepNudge(_runs(Difficulty.medium, [30, 30, 30, 2])), isNull);
    expect(
      computeStepNudge(_runs(Difficulty.medium, [30, 30, 30, 2, 2])),
      const StepNudge(Difficulty.hard, StepNudgeKind.ready),
    );
    expect(computeStepNudge(_runs(Difficulty.medium, [30, 30, 10, 10, 10])),
        isNull);
  });

  test('step down is gentle: five runs all below level 2', () {
    expect(
      computeStepNudge(_runs(Difficulty.hard, [4, 4, 8, 0, 4])),
      const StepNudge(Difficulty.medium, StepNudgeKind.warmUp),
    );
    expect(computeStepNudge(_runs(Difficulty.hard, [4, 4, 40, 0, 4])), isNull);
    // Nothing easier than Easy; nothing harder than Extreme.
    expect(computeStepNudge(_runs(Difficulty.easy, [0, 1, 0, 1, 0])), isNull);
    expect(computeStepNudge(_runs(Difficulty.extreme, [999, 999, 999, 9, 9])),
        isNull);
  });

  test('judges the most recent regular difficulty; Pick Right is ignored', () {
    final runs = [
      ..._runs(Difficulty.medium, [30, 30, 30, 30, 30]),
      ..._runs(Difficulty.pickRight, [1]),
    ];
    expect(
      computeStepNudge(runs),
      const StepNudge(Difficulty.hard, StepNudgeKind.ready),
    );
    expect(computeStepNudge(_runs(Difficulty.pickRight, [50, 50, 50, 50, 50])),
        isNull);
  });

  test('playing the suggested difficulty clears it', () {
    final runs = [
      ..._runs(Difficulty.medium, [30, 30, 30, 30, 30]),
      ..._runs(Difficulty.hard, [8]),
    ];
    expect(computeStepNudge(runs), isNull);
  });

  test('a nudge fades after 5 more runs and re-fires when the rule changes',
      () async {
    final prefs = await SharedPreferences.getInstance();
    var runs = _runs(Difficulty.medium, [30, 30, 30, 30, 30]);
    expect((await loadStepNudge(prefs, runs))?.target, Difficulty.hard);
    runs = [
      ...runs,
      ..._runs(Difficulty.medium, [30, 30, 30, 30])
    ];
    expect(await loadStepNudge(prefs, runs), isNotNull); // 4 more runs
    runs = [
      ...runs,
      ..._runs(Difficulty.medium, [30])
    ];
    expect(await loadStepNudge(prefs, runs), isNull); // 5 more: faded
    // Rule stops firing -> marker cleared -> fires afresh later.
    final low = _runs(Difficulty.easy, [0, 0, 0, 0, 0]);
    expect(await loadStepNudge(prefs, [...runs, ...low]), isNull);
    final again = [
      ...runs,
      ..._runs(Difficulty.medium, [30, 30, 30, 30, 30])
    ];
    expect((await loadStepNudge(prefs, again))?.target, Difficulty.hard);
  });

  test('run history round-trips, caps and skips malformed entries', () async {
    final prefs = await SharedPreferences.getInstance();
    for (var i = 0; i < RunHistory.cap + 5; i++) {
      await RunHistory.add(
        RunEntry(
            point: i, difficulty: Difficulty.easy, at: DateTime(2026, 1, 1)),
        prefs,
      );
    }
    final loaded = await RunHistory.load(prefs);
    expect(loaded.length, RunHistory.cap);
    expect(loaded.first.point, 5);
    expect(loaded.last.point, RunHistory.cap + 4);
    await prefs.setString(
        RunHistory.storageKey, '[{"p":1},3,{"p":2,"d":99,"t":1}]');
    expect(await RunHistory.load(prefs), isEmpty);
    await prefs.setString(RunHistory.storageKey, 'not json');
    expect(await RunHistory.load(prefs), isEmpty);
  });
}
