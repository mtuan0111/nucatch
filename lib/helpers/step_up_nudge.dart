import 'package:shared_preferences/shared_preferences.dart';

import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty, DifficultyModel;
import 'package:nucatch/helpers/run_history.dart';

/// Step-Up Nudge (idea 2026-12-24-10): a pure rule over the player's last
/// runs that suggests one Difficulty card with a small chip.
///
/// All thresholds live here, in one place, so they can be tuned.
class StepNudgeRules {
  StepNudgeRules._();

  /// Runs looked at per difficulty.
  static const window = 5;

  /// Step up: this many of the [window] runs reached [upLevel] ...
  static const upRuns = 3;
  static const upLevel = 5;

  /// Step down: every one of the [window] runs stayed below [downLevel].
  static const downLevel = 2;

  /// A shown nudge goes away after this many further runs.
  static const ignoreRuns = 5;
}

enum StepNudgeKind { ready, warmUp }

class StepNudge {
  /// The difficulty card that carries the chip.
  final Difficulty target;
  final StepNudgeKind kind;
  const StepNudge(this.target, this.kind);

  @override
  bool operator ==(Object other) =>
      other is StepNudge && other.target == target && other.kind == kind;

  @override
  int get hashCode => Object.hash(target, kind);
}

const _ladder = [
  Difficulty.easy,
  Difficulty.medium,
  Difficulty.hard,
  Difficulty.extreme,
];

/// Points that mean "reached [level]" at [difficulty]. Records hold points,
/// not the level: a level lasts `numberTurnEachLevel` correct answers worth
/// `pointEachTurn` each, so finishing `level - 1` levels is the floor.
/// Combo multipliers only push points higher, which is fine for a "ready"
/// signal.
int pointsToReachLevel(Difficulty difficulty, int level) {
  final model = DifficultyModel.getModel(difficulty);
  return model.pointEachTurn * model.numberTurnEachLevel * (level - 1);
}

/// The suggestion for [runs] (oldest first), or null. Looks at the regular
/// difficulty the player played most recently — Pick Right is its own track
/// and never suggests or is suggested.
StepNudge? computeStepNudge(List<RunEntry> runs) {
  RunEntry? latest;
  for (final r in runs.reversed) {
    if (_ladder.contains(r.difficulty)) {
      latest = r;
      break;
    }
  }
  if (latest == null) return null;
  final d = latest.difficulty;
  final recent = RunHistory.lastAt(runs, d, StepNudgeRules.window);
  if (recent.length < StepNudgeRules.window) return null;

  final i = _ladder.indexOf(d);
  final up = pointsToReachLevel(d, StepNudgeRules.upLevel);
  final reached = recent.where((r) => r.point >= up).length;
  if (reached >= StepNudgeRules.upRuns && i < _ladder.length - 1) {
    return StepNudge(_ladder[i + 1], StepNudgeKind.ready);
  }
  final down = pointsToReachLevel(d, StepNudgeRules.downLevel);
  if (recent.every((r) => r.point < down) && i > 0) {
    return StepNudge(_ladder[i - 1], StepNudgeKind.warmUp);
  }
  return null;
}

/// Whether a nudge first shown at run count [shownAtCount] is still shown at
/// [currentCount] runs (it fades after [StepNudgeRules.ignoreRuns] more).
bool nudgeStillShown({required int shownAtCount, required int currentCount}) =>
    currentCount - shownAtCount < StepNudgeRules.ignoreRuns;

const _markerKey = 'step_nudge_marker';

/// The nudge to show on the Difficulty screen right now, or null. Keeps a
/// small marker (`target:kind:runCountWhenFirstShown`) so a nudge the player
/// keeps ignoring fades after [StepNudgeRules.ignoreRuns] more runs, and
/// clears the marker when the rule stops firing so it can fire afresh later.
Future<StepNudge?> loadStepNudge(
    [SharedPreferences? prefs, List<RunEntry>? runs]) async {
  final p = prefs ?? await SharedPreferences.getInstance();
  final all = runs ?? await RunHistory.load(p);
  final nudge = computeStepNudge(all);
  if (nudge == null) {
    await p.remove(_markerKey);
    return null;
  }
  final parts = (p.getString(_markerKey) ?? '').split(':');
  final sameAsMarker = parts.length == 3 &&
      parts[0] == nudge.target.name &&
      parts[1] == nudge.kind.name &&
      int.tryParse(parts[2]) != null;
  final shownAt = sameAsMarker ? int.parse(parts[2]) : all.length;
  if (!sameAsMarker) {
    await p.setString(
        _markerKey, '${nudge.target.name}:${nudge.kind.name}:${all.length}');
  }
  return nudgeStillShown(shownAtCount: shownAt, currentCount: all.length)
      ? nudge
      : null;
}
