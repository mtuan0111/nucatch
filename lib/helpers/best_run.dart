import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty;
import 'package:nucatch/models/turn_record_model.dart';

/// Best-Run Chase (idea 2026-12-19-01, contract
/// `.agents/handoffs/best-run-chase-contract.md` §2) — the player's best
/// score at [difficulty] among [records]: the highest `point` of the records
/// tagged with exactly that [Difficulty].
///
/// Returns `null` when [records] is null/empty, holds no record at
/// [difficulty], or that best is `<= 0` (nothing to chase). Pick Right runs
/// are recorded as `Difficulty.pickRight`, so they never mix with a Regular
/// difficulty's best.
///
/// Shared by the gameplay HUD chase and Game Over's Best chip / `isNewBest`,
/// so the two always agree on the number.
int? bestForDifficulty(
  List<TurnRecordedModel>? records,
  Difficulty difficulty,
) {
  if (records == null || records.isEmpty) return null;
  int? best;
  for (final record in records) {
    if (record.difficulty != difficulty) continue;
    if (best == null || record.point > best) best = record.point;
  }
  if (best == null || best <= 0) return null;
  return best;
}

/// True exactly on the transition that takes a run strictly past [best]:
/// `previous <= best < current`. Ties never cross (settled decision 2: the
/// HUD and Game Over's `isNewBest` both use strict `>`), and a run already
/// past [best] never crosses again. `null` [best] never crosses.
bool crossedBest({
  required int? best,
  required int previous,
  required int current,
}) =>
    best != null && previous <= best && current > best;
