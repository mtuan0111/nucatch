import 'package:nucatch/helpers/tutorial_script.dart';

enum TutorialPhase { explain, acting, result }

/// State for the in-game rule tutorial (see `tutorial_cubit.dart`).
///
/// Deliberately holds no bloc references — `TurnBloc`/`PlayerNavCubit`/
/// `CombatNavCubit` only exist while inside the "Play" branch of the menu,
/// and `CombatBloc` is recreated from scratch every time combat mode is
/// entered, so this state can be provided once at the app root and survive
/// every navigation transition unmodified. Actual bloc-seeding is done by
/// small per-screen listener widgets that watch this state (see
/// `nu_gameplay_screen_wired.dart`/`nu_combat_duel_screen_wired.dart`), not
/// by the cubit itself.
///
/// The practice is split into four arcs (Regular, Pick Right, Combat, Pass &
/// Play) that each run on their own: [arc] is the one running — or, once
/// [isActive] is false, the one that just ended, so teardown listeners know
/// what to clean up — and the lesson pointer never leaves it.
class TutorialState {
  final bool isActive;

  /// The arc running now, or the one that just ended while inactive.
  final TutorialArc arc;

  /// Index into the flat `TutorialScript.lessons` list (all arcs back to
  /// back); always within [arc] — see [isFirstLesson]/[isLastLesson].
  final int lessonIndex;
  final TutorialPhase phase;

  /// Bumped every time a lesson is (re-)seeded into a real bloc, so screen
  /// listeners can distinguish "the same lesson was reseeded" from "an
  /// unrelated rebuild happened".
  final int seedToken;

  /// True when the practice was left with Previous on its first lesson —
  /// back into the main-menu tour, which is still running — rather than
  /// finished or skipped. Teardown listeners use it to reset the game
  /// without marking the whole tour as completed.
  final bool backedOutToMenuTour;

  /// True when the arc that just ended was left with Skip Tour rather than
  /// finished from its last card.
  final bool skipped;

  /// Arcs already taught (finished or skipped), mirrored from
  /// `TutorialArcProgress`.
  final Set<TutorialArc> seenArcs;

  /// False until [seenArcs] has been read from storage — no arc is started
  /// just in time before then.
  final bool arcProgressLoaded;

  const TutorialState({
    this.isActive = false,
    this.arc = TutorialArc.regular,
    this.lessonIndex = 0,
    this.phase = TutorialPhase.explain,
    this.seedToken = 0,
    this.backedOutToMenuTour = false,
    this.skipped = false,
    this.seenArcs = const {},
    this.arcProgressLoaded = false,
  });

  TutorialLessonData get lesson => TutorialScript.at(lessonIndex);

  /// First lesson of the running arc.
  bool get isFirstLesson => lessonIndex == TutorialScript.firstIndexOf(arc);

  /// Last lesson (the wrap-up) of the running arc — Next on it ends the
  /// practice.
  bool get isLastLesson => lessonIndex == TutorialScript.lastIndexOf(arc);

  /// Started the first time its mode was opened, rather than by the
  /// onboarding tour (only Regular is).
  bool get isJustInTimeArc => arc != TutorialArc.regular;

  /// 1-based position within the running arc.
  int get displayNumber => lessonIndex - TutorialScript.firstIndexOf(arc) + 1;

  /// Number of lessons in the running arc.
  int get totalLessons => TutorialScript.lengthOf(arc);

  bool hasSeen(TutorialArc arc) => seenArcs.contains(arc);

  TutorialState copyWith({
    bool? isActive,
    TutorialArc? arc,
    int? lessonIndex,
    TutorialPhase? phase,
    int? seedToken,
    bool? backedOutToMenuTour,
    bool? skipped,
    Set<TutorialArc>? seenArcs,
    bool? arcProgressLoaded,
  }) {
    return TutorialState(
      isActive: isActive ?? this.isActive,
      arc: arc ?? this.arc,
      lessonIndex: lessonIndex ?? this.lessonIndex,
      phase: phase ?? this.phase,
      seedToken: seedToken ?? this.seedToken,
      backedOutToMenuTour: backedOutToMenuTour ?? this.backedOutToMenuTour,
      skipped: skipped ?? this.skipped,
      seenArcs: seenArcs ?? this.seenArcs,
      arcProgressLoaded: arcProgressLoaded ?? this.arcProgressLoaded,
    );
  }
}
