import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/navs/player/player_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty, PlayMode;
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/blocs/objects/turn/turn_event.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_bloc.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_event.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_state.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/best_run.dart';
import 'package:nucatch/helpers/digit_grouping.dart';
import 'package:nucatch/helpers/game_back_handler.dart';
import 'package:nucatch/helpers/helper.dart';
import 'package:nucatch/helpers/locale_format.dart';
import 'package:nucatch/helpers/pace_history.dart';
import 'package:nucatch/helpers/session_play_time.dart';
import 'package:nucatch/helpers/small_wins.dart';
import 'package:nucatch/helpers/tour_keys.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/models/turn_record_model.dart';
import 'package:nucatch/widgets/tutorial_overlay.dart';

/// Wires the Teal Glow redesign's [NuGameOverScreen] to this app's real
/// `TurnBloc` / `TurnRecordedListBloc` / `UserBloc` / `PlayerNavCubit` /
/// `MenuBloc` state — the same state and actions the production
/// `GameOverScreen` (`lib/screens/menu_screens/player/gameover_screen.dart`)
/// already reads/dispatches, just rendered through the new design.
///
/// `lib/navs/solo_nav.dart` points real traffic here
/// (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 3) — reads the ambient,
/// already-finished `TurnBloc` the surrounding `PlayerNav` provides (no
/// scoped bloc, no synthetic state). "Play Again"/"Difficulty Setting"
/// drive the real `PlayerNavCubit` the same way the old screen's buttons
/// do, so `SoloNav` actually swaps this screen back out.
///
/// The player's best score comes from the real, ambient
/// `TurnRecordedListBloc` (the one actual past games populate) — compared
/// against this turn's score to decide `isNewBest`, a "Best" chip the old
/// screen doesn't have (new in this redesign).
///
/// Lives under `lib/screens/` rather than `lib/design/` because it reads
/// real BLoCs — `lib/design/` stays a parallel system with no real app
/// state, same boundary `NuHomeScreenWired` already draws.
class NuGameOverScreenWired extends StatefulWidget {
  const NuGameOverScreenWired({super.key});

  @override
  State<NuGameOverScreenWired> createState() => _NuGameOverScreenWiredState();
}

/// Personal Pace (idea 2026-12-25-01): the Game Over chip value and note,
/// or `(null, null)` when there is nothing to show (tutorial, Combat, or a
/// run with fewer than [PaceHistory.kMinAnswers] counted answers). Seconds
/// use one decimal and the locale's decimal separator. Visible for tests
/// only; the wired screen below is its one production caller.
@visibleForTesting
(String?, String?) gameOverPaceTexts(
  BuildContext context,
  AppLocalizations t,
  TurnState turnState, {
  required bool isPickRight,
  required Difficulty difficulty,
}) {
  final comparison = turnState.paceComparison;
  if (comparison == null ||
      turnState.paceAnswers < PaceHistory.kMinAnswers ||
      turnState.isTutorial) {
    return (null, null);
  }
  final format =
      NumberFormat('0.0', Localizations.localeOf(context).toString());
  final avg =
      format.format(turnState.paceTotalMs / turnState.paceAnswers / 1000);
  final value = isPickRight ? t.pacePerPick(avg) : t.pacePerAnswer(avg);
  final note = switch (comparison.verdict) {
    PaceVerdict.faster => t.paceFaster(format.format(comparison.deltaSeconds)),
    PaceVerdict.slower => t.paceSlower(format.format(comparison.deltaSeconds)),
    PaceVerdict.same => t.paceAboutUsual,
    PaceVerdict.needMoreRuns => t.paceNeedMore(
        PaceHistory.kMinRuns - comparison.previousRuns,
        Helper.getTitleFromDifficulty(context, difficulty),
      ),
  };
  return (value, note);
}

/// Level Reached (idea 2026-12-26-10): the level the Game Over's "Score"
/// overline names, or null for plain "Score" — Sprint (no levels), any
/// tutorial Game Over ([TurnState.isTutorial] or an active practice arc,
/// mirroring the Small Wins gate), and a level that never started (<= 0).
/// Regular and Pick Right both show it. [TurnState.level] survives the
/// round's end, so it is the level the run actually ended on. Visible for
/// tests only; the wired screen below is its one production caller.
@visibleForTesting
int? gameOverLevel(TurnState turnState, {required bool tutorialActive}) {
  if (turnState.isSprint ||
      turnState.isTutorial ||
      tutorialActive ||
      turnState.level <= 0) {
    return null;
  }
  return turnState.level;
}

class _NuGameOverScreenWiredState extends State<NuGameOverScreenWired> {
  String? get _currentUserId =>
      AuthServices().currentUser?.uid ?? AuthServices().offlineUserId;

  /// Breather Nudge (idea 2026-12-25-09): whether this Game Over shows the
  /// "maybe stretch" line. Computed once in [initState] (the one place that
  /// consumes [SessionPlayTime]'s once-per-process breather), so rebuilds of
  /// this instance keep showing it and a fresh Game Over never does.
  ///
  /// Small Wins hook (idea 2026-12-25-11): this field is the one source of
  /// truth for "THIS Game Over shows the breather line". The Small Wins
  /// toast logic (planned for this same State class) must read it and, when
  /// true, skip its toast (keep the first pending for the next eligible
  /// screen). Never re-call [SessionPlayTime.consumeBreather] for that — it
  /// already returned true once and answers false forever after; and
  /// [SessionPlayTime.breatherConsumed] stays true on every later Game Over,
  /// so it cannot tell this screen from the next one.
  late final bool _showBreather;

  /// Small Wins (idea 2026-12-25-11): decided at most once per instance.
  bool _smallWinHandled = false;

  /// Set once the Game Over panel's enter animation has had time to play.
  bool _enterPlayed = false;
  Timer? _enterTimer;

  @override
  void initState() {
    super.initState();
    // Tutorial Game Overs short-circuit, so they never burn the one-shot.
    _showBreather = !context.read<TurnBloc>().state.isTutorial &&
        !context.read<TutorialCubit>().state.isActive &&
        SessionPlayTime.consumeBreather();
    context.read<TurnRecordedListBloc>().add(
          LoadDataByPeriod(period: RankingPeriod.all, userId: _currentUserId),
        );
    // Small Wins waits for the panel's enter animation (NuGameOverScreen
    // drives it with `NuMotion.enter`) — instant under reduced motion.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final motion = Theme.of(context).extension<NuMotion>()!;
      final delay = nuReduceMotion(context) ? Duration.zero : motion.enter;
      _enterTimer = Timer(delay, () {
        _enterPlayed = true;
        _maybeShowSmallWin();
      });
    });
  }

  @override
  void dispose() {
    _enterTimer?.cancel();
    super.dispose();
  }

  /// Best-Run Chase (contract §6): the best at THIS run's difficulty (Pick
  /// Right is its own `Difficulty`), or null when there is none. The reload
  /// this screen dispatches races `TurnBloc`'s own `SaveRecorded`, so the
  /// just-finished run may or may not be in the list — it is excluded by
  /// `turnId` so the comparison is always against the PREVIOUS best.
  int? _previousBest(TurnState turnState, TurnRecordedListState recorded) {
    final runDifficulty = turnState.difficultyModel?.difficulty;
    if (runDifficulty == null) return null;
    // Sprint keeps a local-only best (never on the leaderboard).
    if (runDifficulty == Difficulty.sprint) {
      final sprintBest = turnState.previousSprintBest ?? 0;
      return sprintBest > 0 ? sprintBest : null;
    }
    return bestForDifficulty(_priorRecords(turnState, recorded), runDifficulty);
  }

  /// The loaded records minus the just-finished run (by `turnId`).
  List<TurnRecordedModel> _priorRecords(
      TurnState turnState, TurnRecordedListState recorded) {
    final finishedId = turnState.recordedItem?.turnId;
    return recorded.listModel
            ?.where((r) => finishedId == null || r.turnId != finishedId)
            .toList() ??
        const [];
  }

  /// Compared strictly so it agrees with the gameplay HUD's crossing on a
  /// tie — the same value `build` passes to [NuGameOverScreen.isNewBest].
  bool _isNewBest(TurnState turnState, TurnRecordedListState recorded) {
    final previousBest = _previousBest(turnState, recorded);
    return previousBest != null && turnState.point > previousBest;
  }

  /// Runs the Small Wins decision once both the enter animation has played
  /// and the record list has finished loading (an empty or failed list is
  /// fine). Called from the enter timer and the list listener.
  void _maybeShowSmallWin() {
    if (_smallWinHandled || !_enterPlayed || !mounted) return;
    final recorded = context.read<TurnRecordedListBloc>().state;
    if (recorded.isLoading) return;
    _smallWinHandled = true;
    unawaited(_showSmallWin(recorded));
  }

  Future<void> _showSmallWin(TurnRecordedListState recorded) async {
    final turnState = context.read<TurnBloc>().state;
    final difficulty = turnState.difficultyModel?.difficulty;
    if (difficulty == null) return;
    final isTutorial =
        turnState.isTutorial || context.read<TutorialCubit>().state.isActive;
    // Skipped (tutorial, NEW BEST, breather): mark nothing, stay pending.
    if (!SmallWins.canShowOnGameOver(
      isTutorial: isTutorial,
      isNewBest: _isNewBest(turnState, recorded),
      showBreather: _showBreather,
    )) {
      return;
    }
    final prior = _priorRecords(turnState, recorded);
    final hasSprintBest = (turnState.previousSprintBest ?? 0) > 0;
    final t = AppLocalizations.of(context)!;
    try {
      final prefs = await SharedPreferences.getInstance();
      final decision = SmallWins.decide(
        difficulty: difficulty,
        bestCombo: turnState.bestCombo,
        earned: await SmallWins.loadEarned(prefs),
        priorDifficulties: {
          for (final r in prior) r.difficulty,
          if (hasSprintBest) Difficulty.sprint,
        },
        hasPriorRun: prior.isNotEmpty || hasSprintBest,
      );
      final show = decision.show;
      // A first is earned only when its toast actually shows.
      final toMark = {...decision.alsoEarn};
      if (show != null && mounted) {
        NuToast.show(
          context,
          message: _smallWinText(t, show),
          icon: Icons.emoji_events_outlined,
        );
        toMark.add(show);
      }
      await SmallWins.markEarned(toMark, prefs);
    } catch (e) {
      debugPrint('Small Wins skipped: $e');
    }
  }

  static String _smallWinText(AppLocalizations t, SmallWin w) => switch (w) {
        SmallWin.firstRun => t.smallWinFirstRun,
        SmallWin.firstMedium => t.smallWinFirstMedium,
        SmallWin.firstHard => t.smallWinFirstHard,
        SmallWin.firstExtreme => t.smallWinFirstExtreme,
        SmallWin.firstSprint => t.smallWinFirstSprint,
        SmallWin.firstCombo5 => t.smallWinFirstCombo,
      };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final turnBloc = context.read<TurnBloc>();
    final turnState = turnBloc.state;
    final playerNavCubit = context.read<PlayerNavCubit>();
    final difficulty =
        turnState.difficultyModel?.difficulty ?? Difficulty.medium;
    final username = context.watch<UserBloc>().state.model.username;

    return BlocListener<TurnRecordedListBloc, TurnRecordedListState>(
      listenWhen: (previous, current) => !current.isLoading,
      listener: (_, __) => _maybeShowSmallWin(),
      child: BlocBuilder<TurnRecordedListBloc, TurnRecordedListState>(
        builder: (context, recordedState) {
          // Best-Run Chase (contract §6): see [_previousBest] / [_isNewBest].
          final previousBest = _previousBest(turnState, recordedState);
          final isNewBest = _isNewBest(turnState, recordedState);
          // No previous best at this difficulty: no chip (today's null
          // handling). Otherwise the chip shows the best including this run,
          // so a new best reads as this score in gold.
          final best = previousBest == null
              ? null
              : math.max(previousBest, turnState.point);
          void goToMainMenu() => context.read<MenuBloc>().add(ShowMenu());

          // Pick Right's `expect` holds the correct button index ("1"), not
          // a readable answer — show the real equation instead, mirroring
          // `lib/widgets/game_over_pick_right.dart`'s own `trueEquation`.
          final isPickRight =
              turnState.difficultyModel?.isPickRightMode ?? false;
          // Readable Long Numbers: grouped for display only (up to 16
          // digits on Extreme); the screen reader gets the raw digits.
          final answer = groupDigits(isPickRight
              ? (turnState.trueEquation ?? turnState.expect ?? '')
              : (turnState.expect ?? ''));
          final (paceValue, paceNote) = gameOverPaceTexts(
            context,
            t,
            turnState,
            isPickRight: isPickRight,
            difficulty: difficulty,
          );

          // `design/HANDOFF_teal_glow.md` step 5: "Android back → Main Menu".
          // Back Means Pause (idea 2026-12-26-02): a `PopScope` here sits in
          // a nested navigator and never sees back, so the press arrives
          // through `GameBackScope` instead (ignored in any tutorial arc).
          return GameBackScope(
            onBack: () {
              if (!context.read<TutorialCubit>().state.isActive) {
                goToMainMenu();
              }
            },
            child: Stack(
              children: [
                NuGameOverScreen(
                  score: formatScore(context, turnState.point),
                  // Counts up in place — except during the in-game tutorial,
                  // whose summary spotlight must never point at a moving number.
                  scoreValue: context.read<TutorialCubit>().state.isActive
                      ? null
                      : turnState.point,
                  previousBest: previousBest,
                  bestScore: best != null ? formatScore(context, best) : null,
                  formatScore: (v) => formatScore(context, v),
                  isNewBest: isNewBest,
                  bestCombo: turnState.bestCombo,
                  paceValue: paceValue,
                  paceNote: paceNote,
                  level: gameOverLevel(
                    turnState,
                    tutorialActive:
                        context.read<TutorialCubit>().state.isActive,
                  ),
                  answer: answer,
                  playerName:
                      (username?.isNotEmpty ?? false) ? username! : t.anonymous,
                  mode: Helper.getTitleFromDifficulty(context, difficulty),
                  playedAt:
                      turnState.recordedItem?.recordedTime ?? DateTime.now(),
                  onPlayAgain: () {
                    playerNavCubit.showPlay();
                    turnBloc.add(Start());
                  },
                  onDifficultySetting: () =>
                      playerNavCubit.selectPlayMode(PlayMode.solo),
                  onMainMenu: goToMainMenu,
                  summaryKey: TourKeys.gameOverSummaryKey,
                  breatherText: _showBreather ? t.breatherNudgeLine : null,
                  breatherActionLabel:
                      _showBreather ? t.breatherTakeBreak : null,
                  onTakeBreak: _showBreather ? goToMainMenu : null,
                ),
                const TutorialOverlay(),
              ],
            ),
          );
        },
      ),
    );
  }
}
