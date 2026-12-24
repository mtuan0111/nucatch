import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_event.dart'
    show RankingPeriod;
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_state.dart';
import 'package:nucatch/design/nu_design.dart' show NuBestChase;
import 'package:nucatch/helpers/best_run.dart';
import 'package:nucatch/localization/app_localizations.dart';

/// Best-Run Chase (idea 2026-12-19-01, contract
/// `.agents/handoffs/best-run-chase-contract.md`, spec
/// `.agents/specs/best-run-chase-ui-spec.md` §6/§7/§10) — the wired-adapter
/// side, shared by the Regular and Pick Right Solo adapters.
///
/// Pure UI-side run state (no BLoC references, no `BuildContext`): the
/// adapters own one [BestChaseTracker] each, feed it every `TurnState` their
/// `BlocListener<TurnBloc>` sees plus the `TurnRecordedListBloc` snapshot,
/// and act on the returned [BestChaseStep]. Nothing here dispatches events;
/// a future crossing sound/haptic would be one `AudioBloc`/`VibrationBloc`
/// `add` in the adapter where [BestChaseStep.newBest] is handled.

/// The points the bloc will award for the correct answer whose combo climb
/// produced [state] — exactly `TurnBloc._onAddPoint`'s
/// `(pointEachTurn * comboMultiplier).round()` (the combo is bumped before
/// the award in both modes). 0 without a difficulty.
int predictedAwardFor(TurnState state) {
  final model = state.difficultyModel;
  if (model == null) return 0;
  // Sprint scores one point per answer, whatever the combo.
  if (state.isSprint) return 1;
  return (model.pointEachTurn * state.comboMultiplier).round();
}

/// What the adapter should do for one observed `TurnState`.
class BestChaseStep {
  /// A new run started (`TurnStatus.intro` edge): the tracker was reset;
  /// the adapter re-dispatches the record-list load.
  final bool newRun;

  /// Skip the Combo Word Burst bump for this combo climb (the predicted
  /// award crosses the best). The ring pulse still bumps.
  final bool suppressBurst;

  /// Discard a level-up edge seen in this pass (NEW BEST owns this answer).
  final bool suppressLevelUp;

  /// The run just went strictly past the best: bump `newBestToken` once.
  final bool newBest;

  const BestChaseStep({
    this.newRun = false,
    this.suppressBurst = false,
    this.suppressLevelUp = false,
    this.newBest = false,
  });

  static const none = BestChaseStep();
}

/// Per-run Best-Run Chase state for one Solo gameplay adapter.
///
/// - The best is a one-time snapshot ([takeSnapshot]) of the player's
///   all-time records for this difficulty, open from run start until the
///   run's first correct answer (or game over) — a later reload (Game
///   Over's) never overwrites it, and a list that arrives late leaves the
///   chase off for the whole run (the HUD never reflows mid-run).
/// - The crossing (strict `>`, [crossedBest]) fires once per run.
/// - Precedence (spec §6): on the crossing answer the Combo Word Burst is
///   suppressed by prediction at the combo climb (it is bumped before the
///   point lands), and the level-up edge is dropped while that answer is
///   "open" — set at the combo climb by prediction (covers Pick Right, whose
///   level-up edge arrives BEFORE its point emit) and re-evaluated at the
///   point rise (set iff it crossed), cleared by the next answer's climb.
class BestChaseTracker {
  int? _best;
  bool _crossed = false;
  bool _answerOpen = false;
  bool _snapshotOpen = true;
  int? _prevPoint;
  TurnStatus? _prevStatus;

  /// The snapshotted best to beat this run, or `null` (no chase).
  int? get best => _best;

  /// Whether this run already went past the best.
  bool get crossed => _crossed;

  /// Whether a record-list snapshot may still be taken this run.
  bool get isSnapshotOpen => _snapshotOpen;

  /// Resets everything for a fresh run and records [state] as the baseline
  /// (call from `initState` with the bloc's current state).
  void startRun(TurnState state) {
    _best = null;
    _crossed = false;
    _answerOpen = false;
    _snapshotOpen = true;
    _prevPoint = state.point;
    _prevStatus = state.status;
  }

  /// `listenWhen` gate for the `TurnRecordedListBloc` listener: a finished
  /// all-time load while the snapshot is still open.
  bool acceptsSnapshot(TurnRecordedListState list) =>
      _snapshotOpen &&
      !_crossed &&
      !list.isLoading &&
      list.currentPeriod == RankingPeriod.all;

  /// Takes the run's one snapshot ([best] may be `null`: chase off).
  void takeSnapshot(int? best) {
    if (!_snapshotOpen) return;
    _best = best;
    _snapshotOpen = false;
  }

  /// Feeds one `TurnState`; [comboClimbed] is the adapter's existing "the
  /// streak rose" check for this same transition.
  BestChaseStep observe(TurnState state, {required bool comboClimbed}) {
    final prevStatus = _prevStatus;
    _prevStatus = state.status;
    if (state.status == TurnStatus.intro &&
        prevStatus != null &&
        prevStatus != TurnStatus.intro) {
      startRun(state);
      return const BestChaseStep(newRun: true);
    }

    final previousPoint = _prevPoint ?? state.point;
    _prevPoint = state.point;

    if (state.status == TurnStatus.gameOver) _snapshotOpen = false;
    if (state.isTutorial) {
      _answerOpen = false;
      return BestChaseStep.none;
    }

    var suppressBurst = false;
    var newBest = false;
    if (comboClimbed) {
      // A correct answer begins: from here on the HUD must not reflow.
      _snapshotOpen = false;
      final best = _best;
      _answerOpen = !_crossed &&
          best != null &&
          state.point <= best &&
          state.point + predictedAwardFor(state) > best;
      suppressBurst = _answerOpen;
    }
    if (state.point > previousPoint) {
      _snapshotOpen = false;
      newBest = !_crossed &&
          crossedBest(
              best: _best, previous: previousPoint, current: state.point);
      if (newBest) _crossed = true;
      _answerOpen = newBest;
    }
    return BestChaseStep(
      suppressBurst: suppressBurst,
      suppressLevelUp: _answerOpen,
      newBest: newBest,
    );
  }

  /// The HUD element for [point], or `null` (hidden: tutorial, no best).
  NuBestChase? chaseFor({
    required AppLocalizations t,
    required int point,
    required bool isTutorial,
  }) {
    final best = _best;
    if (isTutorial || best == null) return null;
    final ahead = point > best;
    final progress = (point / best).clamp(0.0, 1.0);
    return NuBestChase(
      progress: progress,
      isAhead: ahead,
      label: ahead ? t.bestRunAhead(point - best) : t.bestRunLabel(best),
      semanticsLabel: ahead
          ? t.bestRunAheadSemantics(point - best)
          : t.bestRunSemantics(best, (progress * 100).floor()),
    );
  }
}
