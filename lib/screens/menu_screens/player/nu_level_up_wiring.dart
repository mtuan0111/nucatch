import 'package:nucatch/blocs/objects/turn/turn_state.dart';

/// Level-Up Moment (idea 2026-12-16-01, spec
/// `.agents/specs/level-up-moment-ui-spec.md` §1/§10) wired-adapter
/// decision, shared by the Regular and Pick Right Solo adapters.
///
/// Fires on the rising edge of [TurnState.isAbleToLevelUp]: it flips true
/// in the very emit that bumps `timesCorrect` and grants the level-up's +1
/// life (Regular: ~0 ms after the correct tap; Pick Right: after the
/// fade-out wait), and flips false again once `SetLevel` resets
/// `timesCorrect` — so it rises exactly once per level-up. The design
/// layer's `NuLevelUpBeat` owns the per-mode lead-in from that edge.
///
/// Returns the NEW level to show/announce, or `null` for "do not bump".
/// Never fires while the in-game tutorial is running, on the adapter's
/// first observed state ([previous] `null`), or without a difficulty
/// (`isAbleToLevelUp` force-unwraps it).
int? levelUpBeatLevelForTransition({
  required TurnState? previous,
  required TurnState current,
}) {
  if (current.isTutorial) return null;
  if (previous == null) return null;
  if (current.difficultyModel == null) return null;
  final wasAble = previous.difficultyModel != null && previous.isAbleToLevelUp;
  if (wasAble || !current.isAbleToLevelUp) return null;
  return current.level + 1;
}
