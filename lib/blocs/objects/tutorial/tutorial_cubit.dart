import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_arc_progress.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_state.dart';
import 'package:nucatch/helpers/tutorial_script.dart';

/// Drives the in-game rule tutorial's lesson pointer.
///
/// Holds no bloc references at all — see `TutorialState`'s doc comment for
/// why. Public methods are the "events"; screens that host a lesson call
/// these directly in response to real bloc state changes they observe
/// (e.g. "the real turn timer just expired" -> `onActionResolved()`).
///
/// The practice runs one arc at a time ([startArc]): Regular from the
/// onboarding tour, Pick Right / Combat / Pass & Play the first time their
/// mode is opened. Next on an arc's last lesson ends the practice; it never
/// runs on into the next arc. Finished or skipped arcs are recorded in
/// [TutorialArcProgress] (when one is given — without one, no arc counts as
/// loaded, so nothing ever starts just in time).
class TutorialCubit extends Cubit<TutorialState> {
  TutorialCubit({TutorialArcProgress? progress})
      : _progress = progress,
        super(const TutorialState()) {
    if (progress != null) _loadArcProgress(progress);
  }

  final TutorialArcProgress? _progress;

  Future<void> _loadArcProgress(TutorialArcProgress progress) async {
    try {
      final seen = await progress.load();
      if (isClosed) return;
      emit(state.copyWith(
        seenArcs: {...state.seenArcs, ...seen},
        arcProgressLoaded: true,
      ));
    } catch (_) {
      // Storage unavailable: stay unloaded, so no arc starts just in time.
    }
  }

  /// Starts the Regular arc — the onboarding tour's practice.
  void start() => startArc(TutorialArc.regular);

  /// Starts [arc] on its first lesson. Callers decide whether it should run
  /// (see `shouldStartJustInTimeArc`); the host screens and navs react to
  /// the state change and set the game up / navigate themselves.
  void startArc(TutorialArc arc) {
    emit(state.copyWith(
      isActive: true,
      arc: arc,
      lessonIndex: TutorialScript.firstIndexOf(arc),
      phase: TutorialPhase.explain,
      seedToken: state.seedToken + 1,
      backedOutToMenuTour: false,
      skipped: false,
    ));
  }

  /// Leaves the Regular practice from its first lesson with Previous, back
  /// into the main-menu tour (which the caller points at its last step).
  /// Like [finish] it ends the practice, but flagged so teardown listeners
  /// reset the game without completing the tour, and the arc isn't marked
  /// seen; the menu tour's Next calls [start] again.
  void backToMenuTour() {
    if (!state.isActive) return;
    emit(_ended(backedOutToMenuTour: true));
  }

  /// Ends the running arc from its last card (Play / Done) and marks it
  /// seen. Does not touch any bloc or navigate anywhere — the nav hosting
  /// the arc (`solo_nav.dart` / `combat_nav.dart`) observes `isActive` flip
  /// to false and does its own teardown (real bloc reset + navigation, and
  /// `TourCompleted` while the onboarding tour is still running).
  void finish() {
    if (!state.isActive) return;
    _markSeen(state.arc);
    emit(_ended());
  }

  /// Ends the running arc with Skip Tour. Marks it seen too — skipping one
  /// arc never costs the player the others.
  void skip() {
    if (!state.isActive) return;
    _markSeen(state.arc);
    emit(_ended(skipped: true));
  }

  /// Settings > Restart tour: every arc is taught again.
  void resetArcProgress() {
    emit(state.copyWith(seenArcs: const {}));
    unawaited(_progress?.clear());
  }

  void _markSeen(TutorialArc arc) {
    unawaited(_progress?.markSeen(arc));
  }

  TutorialState _ended({
    bool backedOutToMenuTour = false,
    bool skipped = false,
  }) {
    final arc = state.arc;
    return TutorialState(
      arc: arc,
      lessonIndex: TutorialScript.firstIndexOf(arc),
      seedToken: state.seedToken,
      backedOutToMenuTour: backedOutToMenuTour,
      skipped: skipped,
      seenArcs: backedOutToMenuTour ? state.seenArcs : {...state.seenArcs, arc},
      arcProgressLoaded: state.arcProgressLoaded,
    );
  }

  void next() {
    if (!state.isActive) return;
    if (state.isLastLesson) {
      finish();
      return;
    }
    final nextIndex = state.lessonIndex + 1;
    final reseed = _setsUpGame(TutorialScript.lessons[nextIndex]);
    emit(state.copyWith(
      lessonIndex: nextIndex,
      phase: TutorialPhase.explain,
      seedToken: reseed ? state.seedToken + 1 : state.seedToken,
    ));
  }

  /// No-op on the arc's first lesson — the widget hosting it either routes
  /// back to the main-menu walkthrough instead (Regular, matching how the
  /// main-menu tour's own Previous button behaves) or hides Previous (an
  /// arc started just in time has nothing before it).
  ///
  /// Lands on the nearest earlier lesson that sets the game up itself (has
  /// a `turnSeed`/`combatSeed`). A lesson without one continues from the
  /// state the lesson before it left behind — Type It Back needs the number
  /// Memorize It just flashed, Opponent's Turn needs your turn to have just
  /// passed, a wrap-up needs the game that just ended — so stepping back
  /// into it directly would leave the game showing the data of the lesson
  /// the player came from (a different number, a different question).
  void previous() {
    if (!state.isActive || state.isFirstLesson) return;
    emit(state.copyWith(
      lessonIndex: previousSeededIndex(state.lessonIndex),
      phase: TutorialPhase.explain,
      seedToken: state.seedToken + 1,
    ));
  }

  /// The lesson [previous] goes back to from [lessonIndex]; see there.
  /// Never leaves [lessonIndex]'s own arc: at worst it's the arc's first
  /// lesson (which always sets the game up).
  static int previousSeededIndex(int lessonIndex) {
    final first =
        TutorialScript.firstIndexOf(TutorialScript.at(lessonIndex).arc);
    var target = lessonIndex - 1;
    while (target > first && !_setsUpGame(TutorialScript.lessons[target])) {
      target--;
    }
    return math.max(target, first);
  }

  static bool _setsUpGame(TutorialLessonData lesson) =>
      lesson.turnSeed != null || lesson.combatSeed != null;

  /// Called by a screen listener the instant it observes the real bloc
  /// leave its "waiting for input" state (e.g. the player just tapped the
  /// spotlighted key).
  void onActionStarted() {
    if (!state.isActive || state.phase != TutorialPhase.explain) return;
    emit(state.copyWith(phase: TutorialPhase.acting));
  }

  /// Called by a screen listener once it observes the real consequence has
  /// fully landed (a correct/incorrect answer settled, a timeout's
  /// aftermath finished, a combat turn resolved, ...).
  ///
  /// Accepts calls from either `explain` or `acting` — in practice, most
  /// lessons' consequences resolve quickly enough (a single digit tap, a
  /// ~1.5s seeded timeout) that screens call this directly from `explain`
  /// without ever calling `onActionStarted()` first; the tooltip staying
  /// visible throughout is actually desirable here; the player should be
  /// able to read the explanation *while* watching the timer/consequence
  /// play out, not have it vanish mid-lesson.
  void onActionResolved() {
    if (!state.isActive || state.phase == TutorialPhase.result) return;
    if (state.lesson.hasResultBeat) {
      emit(state.copyWith(phase: TutorialPhase.result));
    } else {
      next();
    }
  }
}
