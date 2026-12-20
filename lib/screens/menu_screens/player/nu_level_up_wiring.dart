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
///
/// Best-Run Chase precedence (`.agents/specs/best-run-chase-ui-spec.md`
/// §6): [suppressed] is true while the NEW BEST answer is open
/// (`BestChaseStep.suppressLevelUp`) — the edge is discarded, never queued,
/// so no beat, no life-chip flight and no level announcement for that one
/// answer.
int? levelUpBeatLevelForTransition({
  required TurnState? previous,
  required TurnState current,
  bool suppressed = false,
}) {
  if (suppressed) return null;
  if (current.isTutorial) return null;
  if (previous == null) return null;
  if (current.difficultyModel == null) return null;
  final wasAble = previous.difficultyModel != null && previous.isAbleToLevelUp;
  if (wasAble || !current.isAbleToLevelUp) return null;
  return current.level + 1;
}
